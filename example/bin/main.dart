import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod_example/src/tutorial/actions.dart';
import 'package:dart_tcod_example/src/tutorial/exceptions.dart';
import 'package:dart_tcod_example/src/tutorial/input_handlers.dart';
import 'package:dart_tcod_example/src/tutorial/savegame.dart';

const int tilesetColumns = 32;
const int tilesetRows = 8;
const int screenWidth = 80;
const int screenHeight = 50;
const String tilesetRelativePath = '../data/dejavu10x10_gs_tc.png';
const String menuBackgroundRelativePath = '../data/menu_background.png';

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? rootConsole;
  TcodRandom? rng;
  TcodImage? menuBackground;
  BaseEventHandler? handler;

  try {
    final tilesetPath = Platform.script
        .resolve(tilesetRelativePath)
        .toFilePath(windows: Platform.isWindows);
    final menuBackgroundPath = Platform.script
        .resolve(menuBackgroundRelativePath)
        .toFilePath(windows: Platform.isWindows);
    if (!File(tilesetPath).existsSync()) {
      stderr.writeln('Could not find the tileset PNG.');
      stderr.writeln('Expected repo-local file: $tilesetPath');
      exitCode = 1;
      return;
    }
    if (!File(menuBackgroundPath).existsSync()) {
      stderr.writeln('Could not find the menu background PNG.');
      stderr.writeln('Expected repo-local file: $menuBackgroundPath');
      exitCode = 1;
      return;
    }

    tileset = TcodTileset.loadTilesheet(
      path: tilesetPath,
      columns: tilesetColumns,
      rows: tilesetRows,
      charmap: TcodTilesetCharmap.tcod,
    );
    context = TcodContext.create(
      options: TcodContextOptions(
        columns: screenWidth,
        rows: screenHeight,
        windowTitle: 'Yet Another Roguelike Tutorial',
        resizable: true,
      ),
      tileset: tileset,
    );
    rootConsole = TcodConsole.create(width: screenWidth, height: screenHeight);
    rng = TcodRandom.create();
    menuBackground = TcodImage.load(menuBackgroundPath);
    handler = MainMenu(backgroundImage: menuBackground, rng: rng);

    while (true) {
      rootConsole.clear();
      handler!.onRender(rootConsole);
      context.present(rootConsole);

      final event = context.waitForEvent();
      if (event == null) {
        continue;
      }
      if (_toggleFullscreen(context, event)) {
        continue;
      }
      try {
        handler = handler.handleEvent(event);
      } on QuitWithoutSaving {
        rethrow;
      } on ExitGame {
        rethrow;
      } catch (error, stackTrace) {
        stderr.writeln(error);
        stderr.writeln(stackTrace);
        _saveLiveGame(handler);
        rethrow;
      }
    }
  } on QuitWithoutSaving {
    deleteSaveGame();
  } on ExitGame {
    _saveLiveGame(handler);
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
  } catch (error, stackTrace) {
    stderr.writeln(error);
    stderr.writeln(stackTrace);
    _saveLiveGame(handler);
    exitCode = 1;
  } finally {
    menuBackground?.dispose();
    rootConsole?.dispose();
    context?.dispose();
    tileset?.dispose();
    rng?.dispose();
  }
}

bool _toggleFullscreen(TcodContext context, TcodContextEvent event) {
  if (event is! TcodKeyboardEvent || !event.isDown || !event.hasAlt) {
    return false;
  }
  if (event.scancodeValue != TcodScancode.returnKey &&
      event.scancodeValue != TcodScancode.keypadEnter) {
    return false;
  }

  context.setFullscreen(!context.isFullscreen);
  return true;
}

void _saveLiveGame(BaseEventHandler? handler) {
  if (handler is EventHandler && handler.engine.player.isAlive) {
    saveGame(handler.engine);
  }
}
