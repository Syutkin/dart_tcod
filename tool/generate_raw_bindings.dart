import 'dart:io';

Future<void> main() async {
  final result = await Process.start(Platform.resolvedExecutable, const [
    'run',
    'ffigen',
    '--config',
    'tool/ffigen.yaml',
  ]);

  await stdout.addStream(result.stdout);
  await stderr.addStream(result.stderr);

  final exitCode = await result.exitCode;
  if (exitCode != 0) {
    exit(exitCode);
  }
}
