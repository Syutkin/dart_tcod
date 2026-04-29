import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/fighter.dart';
import 'game_map.dart';
import 'render_order.dart';

base class Entity {
  Entity({
    GameMap? gameMap,
    this.x = 0,
    this.y = 0,
    this.char = '?',
    this.color = const TcodColor(r: 255, g: 255, b: 255),
    this.name = '<Unnamed>',
    this.blocksMovement = false,
    this.renderOrder = RenderOrder.corpse,
  }) {
    if (gameMap != null) {
      place(x, y, gameMap: gameMap);
    }
  }

  int x;
  int y;
  String char;
  TcodColor color;
  String name;
  bool blocksMovement;
  RenderOrder renderOrder;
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
      renderOrder: renderOrder,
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

final class Actor extends Entity {
  Actor({
    required this.ai,
    required this.fighter,
    super.gameMap,
    super.x,
    super.y,
    super.char = '?',
    super.color = const TcodColor(r: 255, g: 255, b: 255),
    super.name = '<Unnamed>',
    super.blocksMovement = true,
    super.renderOrder = RenderOrder.actor,
  }) {
    ai?.entity = this;
    fighter.entity = this;
  }

  BaseAI? ai;
  final Fighter fighter;

  bool get isAlive => ai != null;

  @override
  Actor copy() {
    return Actor(
      ai: ai?.copy(),
      fighter: fighter.copy(),
      x: x,
      y: y,
      char: char,
      color: color,
      name: name,
      blocksMovement: blocksMovement,
      renderOrder: renderOrder,
    );
  }
}
