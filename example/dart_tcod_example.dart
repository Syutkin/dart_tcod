import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/example_support/example_support.dart';

void main(List<String> args) {
  final libraryPath = args.isEmpty ? null : args.first;
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? console;

  try {
    final library = TcodLibrary.load(libraryPath: libraryPath);
    final tilesetPath = resolveExampleTilesetPath(Platform.script);
    if (!File(tilesetPath).existsSync()) {
      stderr.writeln('Could not find the example tileset PNG.');
      stderr.writeln('Expected repo-local file: $tilesetPath');
      exitCode = 1;
      return;
    }

    tileset = TcodTileset.loadPng(
      library,
      path: tilesetPath,
      columns: exampleConsoleColumns,
      rows: exampleConsoleRows,
      charmap: buildExampleCharmap(),
    );
    context = TcodContext.create(
      library,
      options: const TcodContextOptions(
        columns: exampleConsoleColumns,
        rows: exampleConsoleRows,
        windowTitle: 'dart_tcod P5-15',
      ),
      tileset: tileset,
    );
    console = TcodConsole.create(
      library,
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
      'Pass a library path as the first argument, set DART_TCOD_LIB_PATH, or use extracted vendored packages under tcod/.',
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
    7,
    7,
    '@'.codeUnitAt(0),
    accentForeground,
    accentBackground,
  );
  console.setChar(8, 7, '*'.codeUnitAt(0));
  console.setForeground(8, 7, const TcodColor(r: 120, g: 255, b: 160));
  console.setBackground(8, 7, const TcodColor(r: 16, g: 32, b: 16));
}
