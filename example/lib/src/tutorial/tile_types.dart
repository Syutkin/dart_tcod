import 'package:dart_tcod/dart_tcod.dart';

import '../../../common/extensions/char_extensions.dart';

final class Tile {
  const Tile({
    required this.walkable,
    required this.transparent,
    required this.dark,
  });

  final bool walkable;
  final bool transparent;
  final TcodConsoleTile dark;
}

Tile newTile({
  required bool walkable,
  required bool transparent,
  required TcodConsoleTile dark,
}) {
  return Tile(walkable: walkable, transparent: transparent, dark: dark);
}

const _white = TcodColor(r: 255, g: 255, b: 255);

final floor = newTile(
  walkable: true,
  transparent: true,
  dark: TcodConsoleTile(
    codePoint: ' '.codePoint,
    foreground: _white,
    background: TcodColor(r: 50, g: 50, b: 150),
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
);
