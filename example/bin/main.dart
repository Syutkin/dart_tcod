import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

const int tilesetColumns = 16;
const int tilesetRows = 16;
const int consoleColumns = 80;
const int consoleRows = 50;
const int statusRow = 3;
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
    console = TcodConsole.create(width: consoleColumns, height: consoleRows);

    var playerX = console.width ~/ 2;
    var playerY = console.height ~/ 2;
    var isRunning = true;

    while (isRunning) {
      _drawFrame(console, playerX: playerX, playerY: playerY);
      context.present(console);

      final event = context.waitForEvent();
      switch (event) {
        case TcodQuitEvent():
          isRunning = false;
        case TcodKeyboardEvent(isDown: true, scancodeValue: final scancode):
          if (scancode == TcodScancode.escape) {
            isRunning = false;
            break;
          }

          final nextPosition = _movePlayer(
            console,
            playerX: playerX,
            playerY: playerY,
            scancode: scancode,
          );
          playerX = nextPosition.$1;
          playerY = nextPosition.$2;
        default:
          break;
      }
    }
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

void _drawFrame(
  TcodConsole console, {
  required int playerX,
  required int playerY,
}) {
  const background = TcodColor(r: 0, g: 0, b: 0);
  const titleForeground = TcodColor(r: 200, g: 220, b: 255);
  const accentForeground = TcodColor(r: 255, g: 210, b: 64);
  const accentBackground = TcodColor(r: 32, g: 56, b: 96);
  const instructionForeground = TcodColor(r: 170, g: 184, b: 208);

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

  const instructions = 'Move with arrows or WASD. Escape quits.';
  for (var index = 0; index < instructions.length; index++) {
    console.putCharEx(
      1 + index,
      2,
      instructions.codeUnitAt(index),
      instructionForeground,
      background,
    );
  }

  console.putCharEx(
    playerX,
    playerY,
    '@'.codeUnitAt(0),
    accentForeground,
    accentBackground,
  );
}

(int, int) _movePlayer(
  TcodConsole console, {
  required int playerX,
  required int playerY,
  required TcodScancode? scancode,
}) {
  final minX = 0;
  final maxX = console.width - 1;
  final minY = statusRow + 2;
  final maxY = console.height - 1;

  var nextX = playerX;
  var nextY = playerY;

  switch (scancode) {
    case TcodScancode.left:
    case TcodScancode.a:
      nextX--;
    case TcodScancode.right:
    case TcodScancode.d:
      nextX++;
    case TcodScancode.up:
    case TcodScancode.w:
      nextY--;
    case TcodScancode.down:
    case TcodScancode.s:
      nextY++;
    case _:
      break;
  }

  return (nextX.clamp(minX, maxX), nextY.clamp(minY, maxY));
}
