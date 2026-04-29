import 'package:dart_tcod/dart_tcod.dart';

import 'game_map.dart';

final class Entity {
  Entity({
    GameMap? gameMap,
    this.x = 0,
    this.y = 0,
    this.char = '?',
    this.color = const TcodColor(r: 255, g: 255, b: 255),
    this.name = '<Unnamed>',
    this.blocksMovement = false,
  }) {
    if (gameMap != null) {
      place(x, y, gameMap: gameMap);
    }
  }

  int x;
  int y;
  final String char;
  final TcodColor color;
  final String name;
  final bool blocksMovement;
  GameMap? _gameMap;

  GameMap get gameMap {
    final gameMap = _gameMap;
    if (gameMap == null) {
      throw StateError('Entity "$name" is not placed on a game map.');
    }
    return gameMap;
  }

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
    final clone = copy()..place(x, y, gameMap: gameMap);
    return clone;
  }

  void place(int x, int y, {GameMap? gameMap}) {
    this.x = x;
    this.y = y;

    if (gameMap == null) {
      return;
    }

    _gameMap?.entities.remove(this);
    _gameMap = gameMap;
    gameMap.entities.add(this);
  }

  void move({required int dx, required int dy}) {
    x += dx;
    y += dy;
  }
}
