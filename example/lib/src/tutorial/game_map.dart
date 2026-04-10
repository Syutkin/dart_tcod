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

  List<List<TcodConsoleTile>> get darkTiles {
    return List.generate(
      width,
      // Part 2 renders the whole map with each tile's "dark" appearance.
      // Visible/light tiles are introduced later once FOV is added.
      (x) => List.generate(height, (y) => tiles[x][y].dark),
    );
  }

  void render(TcodConsole console) {
    // This mirrors `console.tiles_rgb[...] = self.tiles["dark"]` from the
    // original tutorial: the full map rectangle is filled from the dark layer.
    console.tilesRgb.fillRect(0, 0, width, height, darkTiles);
  }
}
