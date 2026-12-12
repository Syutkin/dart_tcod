import 'dart:io';

Future<void> main() async {
  final clang = await Process.run('clang', const ['-print-resource-dir']);
  if (clang.exitCode != 0) {
    stderr.write(clang.stderr);
    exit(clang.exitCode);
  }
  final resourceDirectory = (clang.stdout as String).trim();
  final includeDirectory = Directory(resourceDirectory).uri.resolve('include/');
  if (!File.fromUri(includeDirectory.resolve('stddef.h')).existsSync()) {
    throw StateError('Clang standard headers not found in $includeDirectory.');
  }

  final result = await Process.start(Platform.resolvedExecutable, [
    'run',
    'ffigen',
    '--config',
    'tool/ffigen.yaml',
    '--compiler-opts',
    '-I "${includeDirectory.toFilePath()}"',
  ]);

  await stdout.addStream(result.stdout);
  await stderr.addStream(result.stderr);

  final exitCode = await result.exitCode;
  if (exitCode != 0) {
    exit(exitCode);
  }
}
