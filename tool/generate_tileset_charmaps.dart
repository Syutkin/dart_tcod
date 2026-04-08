import 'dart:io';

const _inputPath = 'libtcod/src/libtcod/tileset.h';
const _outputPath = 'lib/src/tileset/src/tcod_tileset_charmap.dart';

Future<void> main() async {
  final inputFile = File(_inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Missing upstream tileset header: $_inputPath');
    exitCode = 1;
    return;
  }

  final headerText = await inputFile.readAsString();
  final tcod = _extractCharmap(
    headerText,
    macroName: 'TCOD_CHARMAP_TCOD_',
    nextMarker: '// clang-format on',
  );
  final cp437 = _extractCharmap(
    headerText,
    macroName: 'TCOD_CHARMAP_CP437_',
    nextMarker: '#define TCOD_CHARMAP_TCOD_',
  );

  _requireLength('TCOD_CHARMAP_TCOD', tcod, 256);
  _requireLength('TCOD_CHARMAP_CP437', cp437, 256);

  final outputFile = File(_outputPath);
  await outputFile.writeAsString(_buildOutput(tcod: tcod, cp437: cp437));
}

List<String> _extractCharmap(
  String headerText, {
  required String macroName,
  required String nextMarker,
}) {
  final beginMarker = '#define $macroName {\\';
  final start = headerText.indexOf(beginMarker);
  if (start < 0) {
    throw StateError('Could not find $macroName in $_inputPath.');
  }

  final end = headerText.indexOf(nextMarker, start + beginMarker.length);
  if (end < 0) {
    throw StateError(
      'Could not find end marker for $macroName in $_inputPath.',
    );
  }

  final rawBlock = headerText.substring(start + beginMarker.length, end);
  return rawBlock
      .replaceAll('\\\n', '\n')
      .replaceAll('\\', '')
      .replaceAll('\n', ' ')
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty && part != '}')
      .toList(growable: false);
}

void _requireLength(String name, List<String> values, int expectedLength) {
  if (values.length != expectedLength) {
    throw StateError(
      '$name expected $expectedLength values, got ${values.length}.',
    );
  }
}

String _buildOutput({required List<String> tcod, required List<String> cp437}) {
  final buffer = StringBuffer()
    ..writeln('// Generated file. Do not edit by hand.')
    ..writeln('// Source: $_inputPath')
    ..writeln('// Run: dart run tool/generate_tileset_charmaps.dart')
    ..writeln()
    ..writeln('/// Predefined libtcod-compatible character maps for')
    ..writeln('/// tilesheet loading.')
    ..writeln('final class TcodTilesetCharmap {')
    ..writeln('  TcodTilesetCharmap._();')
    ..writeln()
    ..writeln('  static const List<int> tcod = <int>[');
  _writeValues(buffer, tcod);
  buffer
    ..writeln('  ];')
    ..writeln()
    ..writeln('  static const List<int> cp437 = <int>[');
  _writeValues(buffer, cp437);
  buffer
    ..writeln('  ];')
    ..writeln('}');
  return buffer.toString();
}

void _writeValues(StringBuffer buffer, List<String> values) {
  for (var index = 0; index < values.length; index += 8) {
    final chunk = values.skip(index).take(8).join(', ');
    buffer.writeln('    $chunk,');
  }
}
