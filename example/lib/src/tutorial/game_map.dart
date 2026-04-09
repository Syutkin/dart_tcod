import 'package:dart_tcod/dart_tcod.dart';

import 'tile_types.dart' as tile_types;

final class GameMap {
  GameMap(this.width, this.height)
    : tiles = List.generate(
        width,
        (_) => List.generate(height, (_) => tile_types.floor),
      ) {
    for (var x = 30; x < 33; x++) {
      tiles[x][22] = tile_types.wall;
    }
  }

  final int width;
  final int height;
  final List<List<tile_types.Tile>> tiles;

  bool inBounds(int x, int y) {
    return 0 <= x && x < width && 0 <= y && y < height;
  }

  void render(TcodConsole console) {
    // The original tutorial uses Console.tiles_rgb for this bulk draw step.
    // dart_tcod does not expose that API yet, so each tile is rendered directly.
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final tile = tiles[x][y].dark;
        console.putCharEx(
          x,
          y,
          tile.char.codeUnitAt(0),
          tile.foreground,
          tile.background,
        );
      }
    }
  }
}
