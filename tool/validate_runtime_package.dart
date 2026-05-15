import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart';

Future<void> main(List<String> arguments) async {
  try {
    final options = _Options.parse(arguments);
    await _validateRuntimePackage(options);
  } on Object catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}

Future<void> _validateRuntimePackage(_Options options) async {
  final root = options.root.absolute;
  final target = options.target;
  final packageRoot = Directory.fromUri(
    root.uri.resolve(target.vendoredPackage.packageRootRelativePath),
  );
  final libraryFile = File.fromUri(
    root.uri.resolve(target.vendoredPackage.bundledLibraryPath),
  );

  _requireDirectory(packageRoot, 'runtime package root');
  _requireFile(libraryFile, 'packaged libtcod runtime');

  if (target.aliases.isNotEmpty) {
    await _validateAliases(
      libraryDirectory: libraryFile.parent,
      aliases: target.aliases,
    );
  }

  await _validateBundledRuntimeDependencies(
    target: target,
    libraryDirectory: libraryFile.parent,
  );
  _validateRuntimeNotices(packageRoot);

  if (target.isHostCompatible) {
    _validateHostRuntimeDependencies(target, libraryFile.absolute);
    _validateHostLoad(libraryFile.absolute);
  } else {
    stdout.writeln(
      'Skipping native load check for ${target.optionName}; '
      'current host is ${Platform.operatingSystem} ${Abi.current()}.',
    );
  }

  stdout.writeln(
    'Validated ${target.optionName} runtime package: ${packageRoot.path}',
  );
}

void _validateRuntimeNotices(Directory packageRoot) {
  final licensesDirectory = Directory.fromUri(
    packageRoot.uri.resolve('licenses/'),
  );
  _requireDirectory(licensesDirectory, 'runtime licenses');

  for (final fileName in _requiredRuntimeNoticeFiles) {
    _requireFile(
      File.fromUri(licensesDirectory.uri.resolve(fileName)),
      'runtime notice $fileName',
    );
  }
}

Future<void> _validateAliases({
  required Directory libraryDirectory,
  required Map<String, String> aliases,
}) async {
  for (final alias in aliases.entries) {
    final link = Link.fromUri(libraryDirectory.uri.resolve(alias.key));
    if (!await link.exists()) {
      throw StateError('Missing runtime library alias symlink: ${link.path}');
    }
    final target = await link.target();
    if (target != alias.value) {
      throw StateError(
        'Runtime library alias ${link.path} points to "$target"; '
        'expected "${alias.value}".',
      );
    }
  }
}

Future<void> _validateBundledRuntimeDependencies({
  required _RuntimePackageTarget target,
  required Directory libraryDirectory,
}) async {
  final fileNames = <String>{};
  await for (final entity in libraryDirectory.list(followLinks: false)) {
    if (entity is File || entity is Link) {
      fileNames.add(entity.uri.pathSegments.last);
    }
  }

  for (final requiredPattern in target.requiredRuntimeDependencyPatterns) {
    if (!fileNames.any(
      (fileName) =>
          RegExp(requiredPattern, caseSensitive: false).hasMatch(fileName),
    )) {
      throw StateError(
        'Missing bundled runtime dependency matching $requiredPattern in '
        '${libraryDirectory.path}.',
      );
    }
  }
}

void _validateHostRuntimeDependencies(
  _RuntimePackageTarget target,
  File libraryFile,
) {
  final output = switch (target) {
    _RuntimePackageTarget.linuxX64 => _runTool('readelf', <String>[
      '-d',
      libraryFile.path,
    ]),
    _RuntimePackageTarget.macosX64 || _RuntimePackageTarget.macosArm64 =>
      '${_runTool('otool', <String>['-L', libraryFile.path])}\n'
          '${_runTool('otool', <String>['-l', libraryFile.path])}',
    _RuntimePackageTarget.windowsX64 => _runTool('dumpbin', <String>[
      '/dependents',
      libraryFile.path,
    ]),
  };

  if (!target.hostDependencyOutputHasExternalSdl(output)) {
    throw StateError(
      'Packaged libtcod does not declare a dynamic SDL3 dependency for '
      '${target.optionName}.',
    );
  }
  if (!target.hostDependencyOutputHasRelocatableRpath(output)) {
    throw StateError(
      'Packaged libtcod does not include the expected relocatable runtime path '
      'for ${target.optionName}.',
    );
  }
}

String _runTool(String executable, List<String> arguments) {
  final result = Process.runSync(executable, arguments);
  final output = '${result.stdout}\n${result.stderr}';
  if (result.exitCode != 0) {
    throw StateError(
      'Failed to run $executable ${arguments.join(' ')}:\n$output',
    );
  }
  return output;
}

void _validateHostLoad(File libraryFile) {
  final expectedPath = libraryFile.path;
  final library = TcodLibrary.load(libraryPath: expectedPath);
  final sourceDescription = debugTcodLibrarySourceDescriptionForTest(library);
  final expectedSourceDescription = 'explicit path: $expectedPath';
  if (sourceDescription != expectedSourceDescription) {
    throw StateError(
      'Loaded runtime source "$sourceDescription"; '
      'expected "$expectedSourceDescription".',
    );
  }
  stdout.writeln('Loaded packaged runtime: $expectedPath');
}

void _requireDirectory(Directory directory, String name) {
  if (!directory.existsSync()) {
    throw StateError('Missing $name directory: ${directory.path}');
  }
}

void _requireFile(File file, String name) {
  if (!file.existsSync()) {
    throw StateError('Missing $name file: ${file.path}');
  }
}

const _requiredRuntimeNoticeFiles = <String>[
  'libtcod-LICENSE.txt',
  'SDL3-LICENSE.txt',
  'SDL3-copyright.txt',
  'zlib-copyright.txt',
  'utf8proc-copyright.txt',
  'lodepng-copyright.txt',
  'stb-copyright.txt',
];

final class _Options {
  const _Options({required this.target, required this.root});

  factory _Options.parse(List<String> arguments) {
    _RuntimePackageTarget? target;
    var root = Directory.current.absolute;

    for (var i = 0; i < arguments.length; i++) {
      final argument = arguments[i];
      switch (argument) {
        case '--help' || '-h':
          _printUsage();
          exit(0);
        case '--target':
          target = _RuntimePackageTarget.parse(
            _nextValue(arguments, ++i, argument),
          );
        case '--root':
          root = Directory(_nextValue(arguments, ++i, argument)).absolute;
        default:
          throw ArgumentError('Unknown argument: $argument');
      }
    }

    if (target == null) {
      throw ArgumentError('Missing required --target option.');
    }
    return _Options(target: target, root: root);
  }

  final _RuntimePackageTarget target;
  final Directory root;
}

enum _RuntimePackageTarget {
  linuxX64(
    optionName: 'linux-x64',
    vendoredPackage: VendoredPackage.linuxX64,
    aliases: <String, String>{
      'libtcod.so.2': vendoredUnixLibraryName,
      'libtcod.so': 'libtcod.so.2',
    },
    requiredRuntimeDependencyPatterns: <String>[
      r'^libSDL3\.so(\..*)?$',
      r'^libz\.so(\..*)?$',
      r'^libutf8proc\.so(\..*)?$',
    ],
  ),
  macosX64(
    optionName: 'macos-x64',
    vendoredPackage: VendoredPackage.macosX64,
    aliases: <String, String>{
      'libtcod.2.dylib': vendoredMacosLibraryName,
      'libtcod.dylib': 'libtcod.2.dylib',
    },
    requiredRuntimeDependencyPatterns: <String>[
      r'^libSDL3(\..*)?\.dylib$',
      r'^libz(\..*)?\.dylib$',
      r'^libutf8proc(\..*)?\.dylib$',
    ],
  ),
  macosArm64(
    optionName: 'macos-arm64',
    vendoredPackage: VendoredPackage.macosArm64,
    aliases: <String, String>{
      'libtcod.2.dylib': vendoredMacosLibraryName,
      'libtcod.dylib': 'libtcod.2.dylib',
    },
    requiredRuntimeDependencyPatterns: <String>[
      r'^libSDL3(\..*)?\.dylib$',
      r'^libz(\..*)?\.dylib$',
      r'^libutf8proc(\..*)?\.dylib$',
    ],
  ),
  windowsX64(
    optionName: 'windows-x64',
    vendoredPackage: VendoredPackage.windowsX64,
    aliases: <String, String>{},
    requiredRuntimeDependencyPatterns: <String>[
      r'^sdl3\.dll$',
      r'^(?!sdl3\.dll$)(?!libtcod\.dll$).+\.dll$',
    ],
  );

  const _RuntimePackageTarget({
    required this.optionName,
    required this.vendoredPackage,
    required this.aliases,
    this.requiredRuntimeDependencyPatterns = const <String>[],
  });

  final String optionName;
  final VendoredPackage vendoredPackage;
  final Map<String, String> aliases;
  final List<String> requiredRuntimeDependencyPatterns;

  bool get isHostCompatible => switch (this) {
    _RuntimePackageTarget.linuxX64 =>
      Platform.isLinux && Abi.current() == Abi.linuxX64,
    _RuntimePackageTarget.macosX64 =>
      Platform.isMacOS && Abi.current() == Abi.macosX64,
    _RuntimePackageTarget.macosArm64 =>
      Platform.isMacOS && Abi.current() == Abi.macosArm64,
    _RuntimePackageTarget.windowsX64 =>
      Platform.isWindows && Abi.current() == Abi.windowsX64,
  };

  static _RuntimePackageTarget parse(String value) {
    for (final target in _RuntimePackageTarget.values) {
      if (target.optionName == value) {
        return target;
      }
    }
    throw ArgumentError(
      'Unknown target: $value. Supported targets: '
      '${_RuntimePackageTarget.values.map((target) => target.optionName).join(', ')}',
    );
  }

  bool hostDependencyOutputHasExternalSdl(String output) {
    final lowerCaseOutput = output.toLowerCase();
    return switch (this) {
      _RuntimePackageTarget.linuxX64 => lowerCaseOutput.contains(
        'shared library: [libsdl3.so.0]',
      ),
      _RuntimePackageTarget.macosX64 ||
      _RuntimePackageTarget.macosArm64 => lowerCaseOutput.contains('libsdl3'),
      _RuntimePackageTarget.windowsX64 => lowerCaseOutput.contains('sdl3.dll'),
    };
  }

  bool hostDependencyOutputHasRelocatableRpath(String output) {
    return switch (this) {
      _RuntimePackageTarget.linuxX64 =>
        output.contains('RUNPATH') && output.contains(r'$ORIGIN'),
      _RuntimePackageTarget.macosX64 ||
      _RuntimePackageTarget.macosArm64 => output.contains('@loader_path'),
      _RuntimePackageTarget.windowsX64 => true,
    };
  }
}

String _nextValue(List<String> arguments, int index, String option) {
  if (index >= arguments.length) {
    throw ArgumentError('Missing value for $option.');
  }
  return arguments[index];
}

void _printUsage() {
  stdout.writeln('Validate a produced bundled libtcod runtime package.');
  stdout.writeln('');
  stdout.writeln(
    'Usage: dart run tool/validate_runtime_package.dart --target <target> [--root <repo>]',
  );
  stdout.writeln('');
  stdout.writeln('Options:');
  stdout.writeln('  --target <target>  Runtime package target to validate.');
  stdout.writeln(
    '                     Values: ${_RuntimePackageTarget.values.map((target) => target.optionName).join(', ')}',
  );
  stdout.writeln(
    '  --root <repo>      Repository root. Default: current directory.',
  );
  stdout.writeln('  -h, --help         Show this help.');
}
