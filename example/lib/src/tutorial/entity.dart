import 'package:dart_tcod/dart_tcod.dart';

import 'game_map.dart';

final class Entity {
  Entity({
    this.x = 0,
    this.y = 0,
    this.char = '?',
    this.color = const TcodColor(r: 255, g: 255, b: 255),
    this.name = '<Unnamed>',
    this.blocksMovement = false,
  });

  int x;
  int y;
  final String char;
  final TcodColor color;
  final String name;
  final bool blocksMovement;

  Entity copy() {
    return Entity(
      x: x,
      y: y,
      char: char,
      color: color,
      name: name,
      blocksMovement: blocksMovement,
    );
  }

  Entity spawn(GameMap gameMap, int x, int y) {
    final clone = copy()
      ..x = x
      ..y = y;
    gameMap.entities.add(clone);
    return clone;
  }

  void move({required int dx, required int dy}) {
    x += dx;
    y += dy;
  }
}
