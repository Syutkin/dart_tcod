import 'dart:io';

Future<void> main() async {
  final workspace = Directory.current.path;

  await _run(
    executable: 'dart',
    arguments: ['test', '--coverage=coverage'],
    workingDirectory: workspace,
  );

  await _run(
    executable: 'dart',
    arguments: [
      'run',
      'coverage:format_coverage',
      '--package=.',
      '--base-directory=.',
      '--report-on=lib',
      '--ignore-files=**/*.g.dart',
      '--lcov',
      '--in=coverage',
      '--out=coverage/lcov.info',
    ],
    workingDirectory: workspace,
  );
}

Future<void> _run({
  required String executable,
  required List<String> arguments,
  required String workingDirectory,
}) async {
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
