import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

const int tilesetColumns = 16;
const int tilesetRows = 16;
const int consoleColumns = 80;
const int consoleRows = 50;
const Duration framePause = Duration(seconds: 2);
const String tilesetRelativePath =
    '../../libtcod/data/fonts/terminal8x8_gs_ro.png';

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? console;

  try {
    final tilesetPath = Platform.script
        .resolve(tilesetRelativePath)
        .toFilePath(windows: Platform.isWindows);
    if (!File(tilesetPath).existsSync()) {
      stderr.writeln('Could not find the tileset PNG.');
      stderr.writeln('Expected repo-local file: $tilesetPath');
      exitCode = 1;
      return;
    }

    tileset = TcodTileset.loadTilesheet(
      path: tilesetPath,
      columns: tilesetColumns,
      rows: tilesetRows,
      charmap: TcodTilesetCharmap.cp437,
    );
    context = TcodContext.create(
      options: TcodContextOptions(
        columns: consoleColumns,
        rows: consoleRows,
        windowTitle: 'dart_tcod',
      ),
      tileset: tileset,
    );
    console = TcodConsole.create(
      width: consoleColumns,
      height: consoleRows,
    );

    _drawFrame(console);
    context.present(console);
    sleep(framePause);
  } on TcodLoadException catch (error) {
    stderr.writeln('Failed to load libtcod.');
    stderr.writeln(error);
    stderr.writeln(
      'Set DART_TCOD_LIB_PATH, place the native library in the current working directory, or use extracted vendored packages under tcod/.',
    );
    exitCode = 1;
  } on TcodException catch (error) {
    stderr.writeln('Failed to render the frame.');
    stderr.writeln(error);
    exitCode = 1;
  } finally {
    console?.dispose();
    context?.dispose();
    tileset?.dispose();
  }
}

void _drawFrame(TcodConsole console) {
  const background = TcodColor(r: 0, g: 0, b: 0);
  const titleForeground = TcodColor(r: 200, g: 220, b: 255);
  const accentForeground = TcodColor(r: 255, g: 210, b: 64);
  const accentBackground = TcodColor(r: 32, g: 56, b: 96);
  final centerX = console.width ~/ 2;
  final centerY = console.height ~/ 2;

  console.clear();

  const title = 'Rogue';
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
