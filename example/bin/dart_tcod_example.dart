import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

const int exampleTilesetColumns = 16;
const int exampleTilesetRows = 16;
const int exampleConsoleColumns = 80;
const int exampleConsoleRows = 50;
const Duration exampleFramePause = Duration(seconds: 2);
const String exampleTilesetRelativePath =
    '../../libtcod/data/fonts/terminal8x8_gs_ro.png';

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? console;

  try {
    final tilesetPath = Platform.script
        .resolve(exampleTilesetRelativePath)
        .toFilePath(windows: Platform.isWindows);
    if (!File(tilesetPath).existsSync()) {
      stderr.writeln('Could not find the example tileset PNG.');
      stderr.writeln('Expected repo-local file: $tilesetPath');
      exitCode = 1;
      return;
    }

    tileset = TcodTileset.loadTilesheet(
      path: tilesetPath,
      columns: exampleTilesetColumns,
      rows: exampleTilesetRows,
      charmap: TcodTilesetCharmap.cp437,
    );
    context = TcodContext.create(
      options: const TcodContextOptions(
        columns: exampleConsoleColumns,
        rows: exampleConsoleRows,
        windowTitle: 'dart_tcod example',
      ),
      tileset: tileset,
    );
    console = TcodConsole.create(
      width: exampleConsoleColumns,
      height: exampleConsoleRows,
    );

    _drawExampleFrame(console);
    context.present(console);
    sleep(exampleFramePause);
  } on TcodLoadException catch (error) {
    stderr.writeln('Failed to load libtcod.');
    stderr.writeln(error);
    stderr.writeln(
      'Set DART_TCOD_LIB_PATH, place the native library in the current working directory, or use extracted vendored packages under tcod/.',
    );
    exitCode = 1;
  } on TcodException catch (error) {
    stderr.writeln('Failed to render the example frame.');
    stderr.writeln(error);
    exitCode = 1;
  } finally {
    console?.dispose();
    context?.dispose();
    tileset?.dispose();
  }
}

void _drawExampleFrame(TcodConsole console) {
  const background = TcodColor(r: 0, g: 0, b: 0);
  const titleForeground = TcodColor(r: 200, g: 220, b: 255);
  const accentForeground = TcodColor(r: 255, g: 210, b: 64);
  const accentBackground = TcodColor(r: 32, g: 56, b: 96);
  final centerX = console.width ~/ 2;
  final centerY = console.height ~/ 2;

  console.clear();

  const title = 'P5-15';
  for (var index = 0; index < title.length; index++) {
    console.putCharEx(
      1 + index,
      1,
      title.codeUnitAt(index),
      titleForeground,
      background,
    );
  }

  console.putCharEx(
    centerX,
    centerY,
    '@'.codeUnitAt(0),
    accentForeground,
    accentBackground,
  );
}
