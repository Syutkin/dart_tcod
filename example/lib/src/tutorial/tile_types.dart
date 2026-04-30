import 'package:dart_tcod/dart_tcod.dart';

import '../../../common/extensions/char_extensions.dart';

final class Tile {
  const Tile({
    required this.walkable,
    required this.transparent,
    required this.dark,
    required this.light,
  });

  final bool walkable;
  final bool transparent;
  final TcodConsoleTile dark;
  final TcodConsoleTile light;
}

Tile newTile({
  required bool walkable,
  required bool transparent,
  required TcodConsoleTile dark,
  required TcodConsoleTile light,
}) {
  return Tile(
    walkable: walkable,
    transparent: transparent,
    dark: dark,
    light: light,
  );
}

const _white = TcodColor(r: 255, g: 255, b: 255);

// Shroud represents unexplored, unseen tiles.
final shroud = TcodConsoleTile(
  codePoint: ' '.codePoint,
  foreground: _white,
  background: const TcodColor(r: 0, g: 0, b: 0),
);

final floor = newTile(
  walkable: true,
  transparent: true,
  dark: TcodConsoleTile(
    codePoint: ' '.codePoint,
    foreground: _white,
    background: TcodColor(r: 50, g: 50, b: 150),
  ),
  light: TcodConsoleTile(
    codePoint: ' '.codePoint,
    foreground: _white,
    background: TcodColor(r: 200, g: 180, b: 50),
  ),
);

final wall = newTile(
  walkable: false,
  transparent: false,
  dark: TcodConsoleTile(
    codePoint: ' '.codePoint,
    foreground: _white,
    background: TcodColor(r: 0, g: 0, b: 100),
  ),
  light: TcodConsoleTile(
    codePoint: ' '.codePoint,
    foreground: _white,
    background: TcodColor(r: 130, g: 110, b: 50),
  ),
);

final downStairs = newTile(
  walkable: true,
  transparent: true,
  dark: TcodConsoleTile(
    codePoint: '>'.codePoint,
    foreground: TcodColor(r: 0, g: 0, b: 100),
    background: TcodColor(r: 50, g: 50, b: 150),
  ),
  light: TcodConsoleTile(
    codePoint: '>'.codePoint,
    foreground: _white,
    background: TcodColor(r: 200, g: 180, b: 50),
  ),
);
