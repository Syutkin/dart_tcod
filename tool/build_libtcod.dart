import 'dart:io';

Future<void> main(List<String> arguments) async {
  final workspace = Directory.current.absolute;
  final options = _Options.parse(arguments, workspace: workspace);

  _requireDirectory(workspace.uri.resolve('libtcod/').toFilePath(), 'libtcod');
  _requireDirectory(
    workspace.uri.resolve('libtcod/vcpkg/').toFilePath(),
    'libtcod/vcpkg',
  );

  await _run(
    executable: 'cmake',
    arguments: <String>[
      '-S',
      'libtcod',
      '-B',
      options.buildDirectory.path,
      '-G',
      'Ninja',
      '-DBUILD_SHARED_LIBS=ON',
      '-DLIBTCOD_SAMPLES=OFF',
      '-DLIBTCOD_TESTS=OFF',
      '-DLIBTCOD_INSTALL=OFF',
      '-DLIBTCOD_VCPKG=ON',
      '-DCMAKE_SKIP_RPATH=ON',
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

  final libtcod = File.fromUri(
    options.buildDirectory.uri.resolve(_libraryFileName('libtcod')),
  );

  _requireFile(libtcod.path, 'built libtcod');

  if (options.copyTo case final Directory copyTo) {
    await _copyRuntimeLibraries(destination: copyTo, libtcod: libtcod);
  }

  stdout.writeln('Built libtcod: ${libtcod.path}');
  stdout.writeln('Run with:');
  stdout.writeln('  DART_TCOD_LIB_PATH=${libtcod.path} dart run <entrypoint>');
}

final class _Options {
  const _Options({
    required this.buildDirectory,
    required this.copyTo,
    required this.extraCmakeArguments,
  });

  factory _Options.parse(
    List<String> arguments, {
    required Directory workspace,
  }) {
    var buildDirectory = Directory.fromUri(
      workspace.uri.resolve('.dart_tool/libtcod-build/'),
    );
    Directory? copyTo = Directory.fromUri(
      workspace.uri.resolve('tcod/libtcod-2.2.2-x64-linux/lib/'),
    );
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

    return _Options(
      buildDirectory: buildDirectory.absolute,
      copyTo: copyTo?.absolute,
      extraCmakeArguments: extraCmakeArguments,
    );
  }

  final Directory buildDirectory;
  final Directory? copyTo;
  final List<String> extraCmakeArguments;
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
    mode: ProcessStartMode.inheritStdio,
  );
  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    throw ProcessException(executable, arguments, 'Process failed', exitCode);
  }
}

Future<void> _copyRuntimeLibraries({
  required Directory destination,
  required File libtcod,
}) async {
  await destination.create(recursive: true);

  final copiedLibtcod = await libtcod.copy(
    destination.uri.resolve(_libraryFileName('libtcod')).toFilePath(),
  );

  await _replaceSymlink(
    destination.uri.resolve('libtcod.so.2').toFilePath(),
    copiedLibtcod.uri.pathSegments.last,
  );
  await _replaceSymlink(
    destination.uri.resolve('libtcod.so').toFilePath(),
    'libtcod.so.2',
  );

  stdout.writeln('Copied libtcod to: ${destination.path}');
}

Future<void> _replaceSymlink(String path, String target) async {
  final existingFile = File(path);
  final existingLink = Link(path);
  if (await existingFile.exists()) {
    await existingFile.delete();
  }
  if (await existingLink.exists()) {
    await existingLink.delete();
  }
  await existingLink.create(target);
}

String _libraryFileName(String name) {
  if (Platform.isLinux) {
    return '$name.so.2.2.2';
  }
  throw UnsupportedError(
    'Local libtcod build script currently supports Linux only.',
  );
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
    'Usage: dart run tool/build_libtcod.dart [options] [-- extra-cmake-args]',
  );
  stdout.writeln('');
  stdout.writeln('Options:');
  stdout.writeln('  --build-dir <path>  CMake build directory.');
  stdout.writeln('                      Default: .dart_tool/libtcod-build');
  stdout.writeln('  --copy-to <path>    Copy libtcod to this directory.');
  stdout.writeln(
    '                      Default: tcod/libtcod-2.2.2-x64-linux/lib',
  );
  stdout.writeln('  -D<name>=<value>    Extra CMake cache definition.');
  stdout.writeln('  -h, --help          Show this help.');
}
