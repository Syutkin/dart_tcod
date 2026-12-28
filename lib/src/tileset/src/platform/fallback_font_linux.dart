import 'dart:io';

String? resolve(
  String? family, {
  ProcessResult Function(String, List<String>) run = Process.runSync,
}) {
  final name = family ?? 'monospace';
  // Escape Fontconfig pattern separators. Pass the pattern as one argument,
  // even when a family starts with a dash or contains shell metacharacters.
  final escaped = name.replaceAllMapped(
    RegExp(r'[\\,:\-]'),
    (m) => '\\${m[0]}',
  );
  final ProcessResult result;
  try {
    result = run('fc-match', [r'--format=%{family}\n%{file}', '--', escaped]);
  } on ProcessException {
    return null;
  }
  if (result.exitCode != 0) return null;
  final output = (result.stdout as String).trimRight();
  final separator = output.indexOf('\n');
  if (separator < 0 || separator == output.length - 1) return null;
  // Fontconfig can substitute an unrelated face for an unknown family.
  if (family != null) {
    final names = output.substring(0, separator).toLowerCase().split(',');
    if (!names.contains(family.toLowerCase())) return null;
  }
  return output.substring(separator + 1);
}
