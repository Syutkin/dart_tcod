import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod_example/src/tutorial/actions.dart';
import 'package:dart_tcod_example/src/tutorial/engine.dart';
import 'package:dart_tcod_example/src/tutorial/entity.dart';
import 'package:dart_tcod_example/src/tutorial/game_map.dart';
import 'package:dart_tcod_example/src/tutorial/input_handlers.dart';

const int tilesetColumns = 16;
const int tilesetRows = 16;
const int screenWidth = 80;
const int screenHeight = 50;
const int mapWidth = 80;
const int mapHeight = 45;
const String tilesetRelativePath =
    '../../libtcod/data/fonts/terminal8x8_gs_ro.png';

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? rootConsole;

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
        columns: screenWidth,
        rows: screenHeight,
        windowTitle: 'Yet Another Roguelike Tutorial',
      ),
      tileset: tileset,
    );
    rootConsole = TcodConsole.create(width: screenWidth, height: screenHeight);

    const eventHandler = EventHandler();
    final player = Entity(
      x: screenWidth ~/ 2,
      y: screenHeight ~/ 2,
      char: '@',
      color: const TcodColor(r: 255, g: 255, b: 255),
    );
    final npc = Entity(
      x: (screenWidth ~/ 2) - 5,
      y: screenHeight ~/ 2,
      char: '@',
      color: const TcodColor(r: 255, g: 255, b: 0),
    );
    final entities = <Entity>{npc, player};
    final gameMap = GameMap(mapWidth, mapHeight);
    final engine = Engine(
      entities: entities,
      eventHandler: eventHandler,
      gameMap: gameMap,
      player: player,
    );

    while (true) {
      engine.render(rootConsole, context);
      final event = context.waitForEvent();
      if (event == null) {
        continue;
      }
      engine.handleEvents([event]);
    }
  } on ExitGame {
    // Exit cleanly when the tutorial's escape action requests shutdown.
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
    rootConsole?.dispose();
    context?.dispose();
    tileset?.dispose();
  }
}
