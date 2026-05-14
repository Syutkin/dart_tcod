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

  if (target == _RuntimePackageTarget.windowsX64) {
    await _validateWindowsDlls(libraryFile.parent);
  }

  if (target.isHostCompatible) {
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

Future<void> _validateWindowsDlls(Directory binDirectory) async {
  final dllNames = <String>{};
  await for (final entity in binDirectory.list()) {
    if (entity is File && entity.path.toLowerCase().endsWith('.dll')) {
      dllNames.add(entity.uri.pathSegments.last.toLowerCase());
    }
  }

  if (!dllNames.contains('libtcod.dll')) {
    throw StateError('Missing Windows runtime DLL: libtcod.dll');
  }
  if (!dllNames.contains('sdl3.dll')) {
    throw StateError('Missing Windows runtime DLL: SDL3.dll');
  }
  final additionalRuntimeDlls = dllNames.where(
    (name) => name != 'libtcod.dll' && name != 'sdl3.dll',
  );
  if (additionalRuntimeDlls.isEmpty) {
    throw StateError(
      'Expected at least one additional Windows runtime DLL copied from vcpkg.',
    );
  }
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
  ),
  macosX64(
    optionName: 'macos-x64',
    vendoredPackage: VendoredPackage.macosX64,
    aliases: <String, String>{
      'libtcod.2.dylib': vendoredMacosLibraryName,
      'libtcod.dylib': 'libtcod.2.dylib',
    },
  ),
  macosArm64(
    optionName: 'macos-arm64',
    vendoredPackage: VendoredPackage.macosArm64,
    aliases: <String, String>{
      'libtcod.2.dylib': vendoredMacosLibraryName,
      'libtcod.dylib': 'libtcod.2.dylib',
    },
  ),
  windowsX64(
    optionName: 'windows-x64',
    vendoredPackage: VendoredPackage.windowsX64,
    aliases: <String, String>{},
  );

  const _RuntimePackageTarget({
    required this.optionName,
    required this.vendoredPackage,
    required this.aliases,
  });

  final String optionName;
  final VendoredPackage vendoredPackage;
  final Map<String, String> aliases;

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
