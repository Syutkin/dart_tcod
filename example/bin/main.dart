import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod_example/src/tutorial/actions.dart';
import 'package:dart_tcod_example/src/tutorial/color.dart' as color;
import 'package:dart_tcod_example/src/tutorial/engine.dart';
import 'package:dart_tcod_example/src/tutorial/entity_factories.dart'
    as entity_factories;
import 'package:dart_tcod_example/src/tutorial/game_map.dart';
import 'package:dart_tcod_example/src/tutorial/procgen.dart';

const int tilesetColumns = 16;
const int tilesetRows = 16;
const int screenWidth = 80;
const int screenHeight = 50;
const int mapWidth = 80;
const int mapHeight = 43;
const int roomMaxSize = 10;
const int roomMinSize = 6;
const int maxRooms = 30;
const int maxMonstersPerRoom = 2;
const int maxItemsPerRoom = 2;
const String tilesetRelativePath =
    '../../libtcod/data/fonts/terminal8x8_gs_ro.png';

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? rootConsole;
  TcodRandom? rng;
  GameMap? gameMap;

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
    rng = TcodRandom.create();

    final player = entity_factories.player.copy();
    final engine = Engine(player: player, rng: rng);
    gameMap = generateDungeon(
      maxRooms: maxRooms,
      roomMinSize: roomMinSize,
      roomMaxSize: roomMaxSize,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      maxMonstersPerRoom: maxMonstersPerRoom,
      maxItemsPerRoom: maxItemsPerRoom,
      engine: engine,
      rng: rng,
    );
    engine.gameMap = gameMap;
    engine.updateFov();
    engine.messageLog.addMessage(
      'Hello and welcome, adventurer, to yet another dungeon!',
      foreground: color.welcomeText,
    );

    while (true) {
      rootConsole.clear();
      engine.eventHandler.onRender(rootConsole);
      context.present(rootConsole);

      final event = context.waitForEvent();
      if (event == null) {
        continue;
      }
      try {
        engine.eventHandler.handleEvent(event);
      } on ExitGame {
        rethrow;
      } catch (error, stackTrace) {
        stderr.writeln(error);
        stderr.writeln(stackTrace);
        engine.messageLog.addMessage(
          '$error\n$stackTrace',
          foreground: color.error,
        );
      }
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
    gameMap?.dispose();
    rootConsole?.dispose();
    context?.dispose();
    tileset?.dispose();
    rng?.dispose();
  }
}
