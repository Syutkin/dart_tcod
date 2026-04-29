import 'dart:io';

Future<void> main() async {
  final process = await Process.start(
    Platform.resolvedExecutable,
    const <String>['test', '--concurrency=1', 'smoke_test'],
    workingDirectory: Directory.current.path,
    environment: <String, String>{
      ...Platform.environment,
      'DART_TCOD_NATIVE_SMOKE': '1',
    },
    mode: ProcessStartMode.inheritStdio,
  );

  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    throw ProcessException(
      Platform.resolvedExecutable,
      const <String>['test', 'smoke_test'],
      'Smoke tests failed.',
      exitCode,
    );
  }
}
