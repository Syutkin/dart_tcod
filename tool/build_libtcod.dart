import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';

Future<void> main(List<String> arguments) async {
  final workspace = Directory.current.absolute;
  final options = _Options.parse(arguments, workspace: workspace);

  _requireDirectory(workspace.uri.resolve('libtcod/').toFilePath(), 'libtcod');
  _requireDirectory(
    workspace.uri.resolve('libtcod/vcpkg/').toFilePath(),
    'libtcod/vcpkg',
  );
  final vcpkgToolchain = File.fromUri(
    workspace.uri.resolve('libtcod/vcpkg/scripts/buildsystems/vcpkg.cmake'),
  );
  _requireFile(vcpkgToolchain.path, 'vcpkg toolchain');

  final sourceDirectory = await _prepareSource(workspace: workspace);
  await _applyPatches(workspace: workspace, sourceDirectory: sourceDirectory);
  await _resetBuildDirectoryIfSourceChanged(
    buildDirectory: options.buildDirectory,
    sourceDirectory: sourceDirectory,
  );

  await _run(
    executable: 'cmake',
    arguments: <String>[
      '-S',
      sourceDirectory.path,
      '-B',
      options.buildDirectory.path,
      '-G',
      'Ninja',
      '-DCMAKE_BUILD_TYPE=Release',
      '-DBUILD_SHARED_LIBS=ON',
      '-DLIBTCOD_SAMPLES=OFF',
      '-DLIBTCOD_TESTS=OFF',
      '-DLIBTCOD_INSTALL=OFF',
      '-DLIBTCOD_VCPKG=ON',
      '-DCMAKE_TOOLCHAIN_FILE=${vcpkgToolchain.path}',
      '-DVCPKG_TARGET_TRIPLET=${options.target.vcpkgTriplet}',
      '-DCMAKE_SKIP_RPATH=OFF',
      '-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON',
      ...options.target.cmakeRpathArguments,
      '-DLIBTCOD_SDL3=ON',
      '-DLIBTCOD_ZLIB=ON',
      '-DLIBTCOD_LODEPNG=ON',
      '-DLIBTCOD_UTF8PROC=ON',
      '-DLIBTCOD_STB=ON',
      ...options.extraCmakeArguments,
    ],
    workingDirectory: workspace.path,
  );

  await _run(
    executable: 'cmake',
    arguments: <String>[
      '--build',
      options.buildDirectory.path,
      '--target',
      'libtcod',
    ],
    workingDirectory: workspace.path,
  );

  final libtcod = _findBuiltLibrary(
    options.buildDirectory,
    options.target.libraryFileName,
  );

  _requireFile(libtcod.path, 'built libtcod');

  if (options.copyTo case final Directory copyTo) {
    await _copyRuntimeLibraries(
      destination: copyTo,
      libtcod: libtcod,
      workspace: workspace,
      options: options,
    );
  }

  stdout.writeln('Built libtcod: ${libtcod.path}');
  stdout.writeln('Run with:');
  stdout.writeln('  DART_TCOD_LIB_PATH=${libtcod.path} dart run <entrypoint>');
}

final class _Options {
  const _Options({
    required this.buildDirectory,
    required this.copyTo,
    required this.target,
    required this.extraCmakeArguments,
  });

  factory _Options.parse(
    List<String> arguments, {
    required Directory workspace,
  }) {
    var target = _RuntimeTarget.host();
    var buildDirectory = Directory.fromUri(
      workspace.uri.resolve('.dart_tool/libtcod-build/'),
    );
    Directory? copyTo;
    final extraCmakeArguments = <String>[];

    for (var i = 0; i < arguments.length; i++) {
      final argument = arguments[i];
      switch (argument) {
        case '--help' || '-h':
          _printUsage();
          exit(0);
        case '--build-dir':
          buildDirectory = Directory(_nextValue(arguments, ++i, argument));
        case '--copy-to':
          copyTo = Directory(_nextValue(arguments, ++i, argument));
        case '--target':
          target = _RuntimeTarget.parse(_nextValue(arguments, ++i, argument));
        case '--':
          extraCmakeArguments.addAll(arguments.skip(i + 1));
          i = arguments.length;
        default:
          if (argument.startsWith('-D')) {
            extraCmakeArguments.add(argument);
          } else {
            throw ArgumentError('Unknown argument: $argument');
          }
      }
    }

    copyTo ??= Directory.fromUri(
      workspace.uri.resolve(target.defaultCopyDirectory),
    );

    return _Options(
      buildDirectory: buildDirectory.absolute,
      copyTo: copyTo.absolute,
      target: target,
      extraCmakeArguments: extraCmakeArguments,
    );
  }

  final Directory buildDirectory;
  final Directory? copyTo;
  final _RuntimeTarget target;
  final List<String> extraCmakeArguments;
}

enum _RuntimeTarget {
  linuxX64(
    optionName: 'linux-x64',
    directoryName: 'libtcod-$vendoredLibtcodVersion-x64-linux',
    libraryDirectory: 'lib',
    libraryFileName: 'libtcod.so.$vendoredLibtcodVersion',
    aliases: <String, String>{
      'libtcod.so.2': 'libtcod.so.$vendoredLibtcodVersion',
      'libtcod.so': 'libtcod.so.2',
    },
    vcpkgTriplet: 'x64-linux-dynamic',
    runtimeDependencyDirectory: 'lib',
    runtimeDependencyPatterns: <String>[
      r'^libSDL3\.so(\..*)?$',
      r'^libz\.so(\..*)?$',
      r'^libutf8proc\.so(\..*)?$',
    ],
    cmakeInstallRpath: r'$ORIGIN',
  ),
  macosX64(
    optionName: 'macos-x64',
    directoryName: 'libtcod-$vendoredLibtcodVersion-x64-osx',
    libraryDirectory: 'lib',
    libraryFileName: 'libtcod.$vendoredLibtcodVersion.dylib',
    aliases: <String, String>{
      'libtcod.2.dylib': 'libtcod.$vendoredLibtcodVersion.dylib',
      'libtcod.dylib': 'libtcod.2.dylib',
    },
    vcpkgTriplet: 'x64-osx-dynamic',
    runtimeDependencyDirectory: 'lib',
    runtimeDependencyPatterns: <String>[
      r'^libSDL3(\..*)?\.dylib$',
      r'^libz(\..*)?\.dylib$',
      r'^libutf8proc(\..*)?\.dylib$',
    ],
    cmakeInstallRpath: '@loader_path',
  ),
  macosArm64(
    optionName: 'macos-arm64',
    directoryName: 'libtcod-$vendoredLibtcodVersion-arm64-osx',
    libraryDirectory: 'lib',
    libraryFileName: 'libtcod.$vendoredLibtcodVersion.dylib',
    aliases: <String, String>{
      'libtcod.2.dylib': 'libtcod.$vendoredLibtcodVersion.dylib',
      'libtcod.dylib': 'libtcod.2.dylib',
    },
    vcpkgTriplet: 'arm64-osx-dynamic',
    runtimeDependencyDirectory: 'lib',
    runtimeDependencyPatterns: <String>[
      r'^libSDL3(\..*)?\.dylib$',
      r'^libz(\..*)?\.dylib$',
      r'^libutf8proc(\..*)?\.dylib$',
    ],
    cmakeInstallRpath: '@loader_path',
  ),
  windowsX64(
    optionName: 'windows-x64',
    directoryName: 'libtcod-$vendoredLibtcodVersion-x64-windows',
    libraryDirectory: 'bin',
    libraryFileName: 'libtcod.dll',
    aliases: <String, String>{},
    vcpkgTriplet: 'x64-windows',
    runtimeDependencyDirectory: 'bin',
    runtimeDependencyPatterns: <String>[r'^(?!libtcod\.dll$).+\.dll$'],
  );

  const _RuntimeTarget({
    required this.optionName,
    required this.directoryName,
    required this.libraryDirectory,
    required this.libraryFileName,
    required this.aliases,
    required this.vcpkgTriplet,
    required this.runtimeDependencyDirectory,
    required this.runtimeDependencyPatterns,
    this.cmakeInstallRpath,
  });

  final String optionName;
  final String directoryName;
  final String libraryDirectory;
  final String libraryFileName;
  final Map<String, String> aliases;
  final String vcpkgTriplet;
  final String runtimeDependencyDirectory;
  final List<String> runtimeDependencyPatterns;
  final String? cmakeInstallRpath;

  String get defaultCopyDirectory => 'tcod/$directoryName/$libraryDirectory/';

  bool get isWindows => this == _RuntimeTarget.windowsX64;

  List<String> get cmakeRpathArguments {
    final installRpath = cmakeInstallRpath;
    if (installRpath == null) {
      return const <String>[];
    }
    return <String>['-DCMAKE_INSTALL_RPATH=$installRpath'];
  }

  bool shouldCopyRuntimeDependency(String fileName) {
    return runtimeDependencyPatterns.any(
      (pattern) => RegExp(pattern, caseSensitive: false).hasMatch(fileName),
    );
  }

  static _RuntimeTarget host() {
    if (Platform.isLinux && Abi.current() == Abi.linuxX64) {
      return _RuntimeTarget.linuxX64;
    }
    if (Platform.isMacOS && Abi.current() == Abi.macosX64) {
      return _RuntimeTarget.macosX64;
    }
    if (Platform.isMacOS && Abi.current() == Abi.macosArm64) {
      return _RuntimeTarget.macosArm64;
    }
    if (Platform.isWindows && Abi.current() == Abi.windowsX64) {
      return _RuntimeTarget.windowsX64;
    }
    throw UnsupportedError(
      'Unsupported host platform/architecture: ${Platform.operatingSystem} ${Abi.current()}. '
      'Pass --target to select a supported runtime layout explicitly.',
    );
  }

  static _RuntimeTarget parse(String value) {
    for (final target in _RuntimeTarget.values) {
      if (target.optionName == value) {
        return target;
      }
    }
    throw ArgumentError(
      'Unknown target: $value. Supported targets: '
      '${_RuntimeTarget.values.map((target) => target.optionName).join(', ')}',
    );
  }
}

String _nextValue(List<String> arguments, int index, String option) {
  if (index >= arguments.length) {
    throw ArgumentError('Missing value for $option.');
  }
  return arguments[index];
}

Future<void> _run({
  required String executable,
  required List<String> arguments,
  required String workingDirectory,
}) async {
  stdout.writeln('\$ $executable ${arguments.join(' ')}');
  final process = await Process.start(
    executable,
    arguments,
    workingDirectory: workingDirectory,
    environment: _buildEnvironment(),
    mode: ProcessStartMode.inheritStdio,
  );
  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    throw ProcessException(executable, arguments, 'Process failed', exitCode);
  }
}

Future<Directory> _prepareSource({required Directory workspace}) async {
  final sourceDirectory = Directory.fromUri(workspace.uri.resolve('libtcod/'));
  final preparedDirectory = Directory.fromUri(
    workspace.uri.resolve('.dart_tool/libtcod-src-patched/'),
  );
  final archive = File.fromUri(
    workspace.uri.resolve('.dart_tool/libtcod-src-patched.tar'),
  );

  if (await preparedDirectory.exists()) {
    await preparedDirectory.delete(recursive: true);
  }
  await preparedDirectory.create(recursive: true);
  if (await archive.exists()) {
    await archive.delete();
  }

  await _run(
    executable: 'git',
    arguments: <String>[
      'archive',
      '--format=tar',
      '--output',
      archive.path,
      'HEAD',
    ],
    workingDirectory: sourceDirectory.path,
  );
  await _run(
    executable: 'tar',
    arguments: <String>['-xf', archive.path, '-C', preparedDirectory.path],
    workingDirectory: workspace.path,
  );
  await archive.delete();
  stdout.writeln('Prepared libtcod source: ${preparedDirectory.path}');
  return preparedDirectory;
}

Future<void> _resetBuildDirectoryIfSourceChanged({
  required Directory buildDirectory,
  required Directory sourceDirectory,
}) async {
  final cache = File.fromUri(buildDirectory.uri.resolve('CMakeCache.txt'));
  if (!await cache.exists()) {
    return;
  }

  final sourcePrefix = 'CMAKE_HOME_DIRECTORY:INTERNAL=';
  final sourceLine = await cache
      .openRead()
      .transform(systemEncoding.decoder)
      .transform(const LineSplitter())
      .firstWhere((line) => line.startsWith(sourcePrefix), orElse: () => '');
  if (sourceLine.isEmpty) {
    return;
  }

  final cachedSource = Directory(
    sourceLine.substring(sourcePrefix.length),
  ).absolute.path;
  if (cachedSource == sourceDirectory.absolute.path) {
    return;
  }

  await buildDirectory.delete(recursive: true);
  stdout.writeln('Removed stale CMake build directory: ${buildDirectory.path}');
}

Future<void> _applyPatches({
  required Directory workspace,
  required Directory sourceDirectory,
}) async {
  final patchesDirectory = Directory.fromUri(
    workspace.uri.resolve('tool/patch/'),
  );
  if (!await patchesDirectory.exists()) {
    return;
  }

  final patches =
      await patchesDirectory
            .list()
            .where((entity) => entity is File && entity.path.endsWith('.patch'))
            .cast<File>()
            .toList()
        ..sort((left, right) => left.path.compareTo(right.path));

  for (final patch in patches) {
    await _applyPatch(
      workspace: workspace,
      sourceDirectory: sourceDirectory,
      patch: patch,
    );
  }
}

Future<void> _applyPatch({
  required Directory workspace,
  required Directory sourceDirectory,
  required File patch,
}) async {
  final patchPath = patch.absolute.path;
  final patchName = patch.uri.pathSegments.last;
  final patchDirectory = _relativeDirectoryPath(
    base: workspace,
    directory: sourceDirectory,
  );

  if (await _check(
    executable: 'git',
    arguments: <String>[
      'apply',
      '--check',
      '--directory=$patchDirectory',
      patchPath,
    ],
    workingDirectory: workspace.path,
  )) {
    await _run(
      executable: 'git',
      arguments: <String>['apply', '--directory=$patchDirectory', patchPath],
      workingDirectory: workspace.path,
    );
    stdout.writeln('Applied patch: $patchName');
    return;
  }

  if (await _check(
    executable: 'git',
    arguments: <String>[
      'apply',
      '--reverse',
      '--check',
      '--directory=$patchDirectory',
      patchPath,
    ],
    workingDirectory: workspace.path,
  )) {
    stdout.writeln('Patch already applied: $patchName');
    return;
  }

  throw StateError('Patch can not be applied cleanly: $patchPath');
}

String _relativeDirectoryPath({
  required Directory base,
  required Directory directory,
}) {
  final basePath = _withTrailingSeparator(base.absolute.path);
  final directoryPath = directory.absolute.path;
  if (!directoryPath.startsWith(basePath)) {
    throw StateError(
      'Directory must be under ${base.absolute.path}: $directoryPath',
    );
  }
  return directoryPath
      .substring(basePath.length)
      .replaceAll(Platform.pathSeparator, '/');
}

String _withTrailingSeparator(String path) {
  if (path.endsWith(Platform.pathSeparator)) {
    return path;
  }
  return '$path${Platform.pathSeparator}';
}

Future<bool> _check({
  required String executable,
  required List<String> arguments,
  required String workingDirectory,
}) async {
  final process = await Process.start(
    executable,
    arguments,
    workingDirectory: workingDirectory,
    environment: _buildEnvironment(),
  );
  await process.stdout.drain<void>();
  await process.stderr.drain<void>();
  return await process.exitCode == 0;
}

Map<String, String> _buildEnvironment() {
  final environment = Map<String, String>.of(Platform.environment);
  if (Platform.isWindows) {
    return environment;
  }

  const flag = '-Wno-error=override-init';
  final cflags = environment['CFLAGS'];
  if (cflags == null || cflags.trim().isEmpty) {
    environment['CFLAGS'] = flag;
  } else if (!cflags.split(RegExp(r'\s+')).contains(flag)) {
    environment['CFLAGS'] = '$cflags $flag';
  }
  return environment;
}

Future<void> _copyRuntimeLibraries({
  required Directory destination,
  required File libtcod,
  required Directory workspace,
  required _Options options,
}) async {
  await destination.create(recursive: true);

  final copiedLibtcod = await libtcod.copy(
    destination.uri.resolve(options.target.libraryFileName).toFilePath(),
  );

  for (final alias in options.target.aliases.entries) {
    await _replaceSymlink(
      destination.uri.resolve(alias.key).toFilePath(),
      alias.value,
    );
  }

  await _copyRuntimeDependencyLibraries(
    destination: destination,
    options: options,
  );
  await _copyRuntimeLicenseFiles(
    packageRoot: destination.parent,
    workspace: workspace,
    options: options,
  );

  stdout.writeln('Copied libtcod to: ${destination.path}');
  stdout.writeln('Runtime library: ${copiedLibtcod.path}');
}

Future<void> _replaceSymlink(String path, String target) async {
  await _deleteExistingPath(path);
  await Link(path).create(target);
}

File _findBuiltLibrary(Directory buildDirectory, String libraryFileName) {
  final candidateDirectories = <Directory>[
    buildDirectory,
    Directory.fromUri(buildDirectory.uri.resolve('bin/')),
    Directory.fromUri(buildDirectory.uri.resolve('lib/')),
  ];
  for (final directory in candidateDirectories) {
    final candidate = File.fromUri(directory.uri.resolve(libraryFileName));
    if (candidate.existsSync()) {
      return candidate;
    }
  }
  return File.fromUri(buildDirectory.uri.resolve(libraryFileName));
}

Future<void> _copyRuntimeDependencyLibraries({
  required Directory destination,
  required _Options options,
}) async {
  final sourceDirectory = Directory.fromUri(
    options.buildDirectory.uri.resolve(
      'vcpkg_installed/${options.target.vcpkgTriplet}/${options.target.runtimeDependencyDirectory}/',
    ),
  );
  if (!await sourceDirectory.exists()) {
    return;
  }

  await for (final entity in sourceDirectory.list(followLinks: false)) {
    final fileName = entity.uri.pathSegments.last;
    if (!options.target.shouldCopyRuntimeDependency(fileName)) {
      continue;
    }
    final destinationPath = destination.uri.resolve(fileName).toFilePath();
    if (entity is Link) {
      await _replaceSymlink(destinationPath, await entity.target());
    } else if (entity is File) {
      await _deleteExistingPath(destinationPath);
      await entity.copy(destinationPath);
    }
  }
}

Future<void> _copyRuntimeLicenseFiles({
  required Directory packageRoot,
  required Directory workspace,
  required _Options options,
}) async {
  final destination = Directory.fromUri(packageRoot.uri.resolve('licenses/'));
  await destination.create(recursive: true);

  final vcpkgShare = Directory.fromUri(
    options.buildDirectory.uri.resolve(
      'vcpkg_installed/${options.target.vcpkgTriplet}/share/',
    ),
  );

  final licenseFiles = <({String source, String destination})>[
    (
      source: workspace.uri.resolve('libtcod/LICENSE.txt').toFilePath(),
      destination: 'libtcod-LICENSE.txt',
    ),
    (
      source: workspace.uri.resolve('SDL/LICENSE.txt').toFilePath(),
      destination: 'SDL3-LICENSE.txt',
    ),
    (
      source: vcpkgShare.uri.resolve('sdl3/copyright').toFilePath(),
      destination: 'SDL3-copyright.txt',
    ),
    (
      source: vcpkgShare.uri.resolve('zlib/copyright').toFilePath(),
      destination: 'zlib-copyright.txt',
    ),
    (
      source: vcpkgShare.uri.resolve('utf8proc/copyright').toFilePath(),
      destination: 'utf8proc-copyright.txt',
    ),
    (
      source: vcpkgShare.uri.resolve('lodepng/copyright').toFilePath(),
      destination: 'lodepng-copyright.txt',
    ),
    (
      source: vcpkgShare.uri.resolve('stb/copyright').toFilePath(),
      destination: 'stb-copyright.txt',
    ),
  ];

  for (final licenseFile in licenseFiles) {
    final source = File(licenseFile.source);
    _requireFile(source.path, 'runtime notice ${licenseFile.destination}');
    final destinationPath = destination.uri
        .resolve(licenseFile.destination)
        .toFilePath();
    await _deleteExistingPath(destinationPath);
    await source.copy(destinationPath);
  }
}

Future<void> _deleteExistingPath(String path) async {
  final existingLink = Link(path);
  if (await existingLink.exists()) {
    await existingLink.delete();
    return;
  }
  final existingFile = File(path);
  if (await existingFile.exists()) {
    await existingFile.delete();
  }
}

void _requireDirectory(String path, String name) {
  if (!Directory(path).existsSync()) {
    throw StateError('Missing $name directory: $path');
  }
}

void _requireFile(String path, String name) {
  if (!File(path).existsSync()) {
    throw StateError('Missing $name file: $path');
  }
}

void _printUsage() {
  stdout.writeln('Build the local libtcod shared library.');
  stdout.writeln('');
  stdout.writeln(
    'Usage: dart tool/build_libtcod.dart [options] [-- extra-cmake-args]',
  );
  stdout.writeln('');
  stdout.writeln('Options:');
  stdout.writeln('  --build-dir <path>  CMake build directory.');
  stdout.writeln('                      Default: .dart_tool/libtcod-build');
  stdout.writeln('  --copy-to <path>    Copy runtime files to this directory.');
  stdout.writeln(
    '                      Default: tcod/<target-package>/<lib-or-bin>',
  );
  stdout.writeln(
    '  --target <target>   Runtime layout target. Default: current host.',
  );
  stdout.writeln(
    '                      Values: ${_RuntimeTarget.values.map((target) => target.optionName).join(', ')}',
  );
  stdout.writeln('  -D<name>=<value>    Extra CMake cache definition.');
  stdout.writeln('  -h, --help          Show this help.');
}
