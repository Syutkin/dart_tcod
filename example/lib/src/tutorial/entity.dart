import 'dart:math' as math;

import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/consumable.dart';
import 'components/equipment.dart';
import 'components/equippable.dart';
import 'components/fighter.dart';
import 'components/inventory.dart';
import 'components/level.dart';
import 'game_map.dart';
import 'render_order.dart';

abstract interface class EntityParent {
  GameMap get gameMap;
}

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
  EntityParent? _parent;

  EntityParent get parent {
    final parent = _parent;
    if (parent == null) {
      throw StateError('Entity "$name" does not have a parent.');
    }
    return parent;
  }

  set parent(EntityParent parent) {
    _parent = parent;
  }

  GameMap get gameMap {
    return parent.gameMap;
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

    final oldParent = _parent;
    if (oldParent is GameMap) {
      oldParent.entities.remove(this);
    }
    parent = gameMap;
    gameMap.entities.add(this);
  }

  void move({required int dx, required int dy}) {
    x += dx;
    y += dy;
  }

  double distance(int x, int y) {
    return math.sqrt(math.pow(this.x - x, 2) + math.pow(this.y - y, 2));
  }
}

final class Actor extends Entity {
  Actor({
    required this.aiFactory,
    required this.equipment,
    required this.fighter,
    required this.inventory,
    required this.level,
    super.gameMap,
    super.x,
    super.y,
    super.char = '?',
    super.color = const TcodColor(r: 255, g: 255, b: 255),
    super.name = '<Unnamed>',
    super.blocksMovement = true,
    super.renderOrder = RenderOrder.actor,
  }) {
    ai = aiFactory(this);
    equipment.parent = this;
    fighter.parent = this;
    inventory.parent = this;
    level.parent = this;
  }

  final BaseAI Function(Actor entity) aiFactory;
  BaseAI? ai;
  final Equipment equipment;
  final Fighter fighter;
  final Inventory inventory;
  final Level level;

  bool get isAlive => ai != null;

  @override
  Actor copy() {
    return Actor(
      aiFactory: aiFactory,
      equipment: equipment.copy(),
      fighter: fighter.copy(),
      inventory: inventory.copy(),
      level: level.copy(),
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

final class Item extends Entity {
  Item({
    this.consumable,
    this.equippable,
    super.gameMap,
    super.x,
    super.y,
    super.char = '?',
    super.color = const TcodColor(r: 255, g: 255, b: 255),
    super.name = '<Unnamed>',
    super.blocksMovement = false,
    super.renderOrder = RenderOrder.item,
  }) {
    consumable?.parent = this;
    equippable?.parent = this;
  }

  final Consumable? consumable;
  final Equippable? equippable;

  @override
  Item copy() {
    return Item(
      consumable: consumable?.copy(),
      equippable: equippable?.copy(),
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

final class LightEmitter extends Entity {
  LightEmitter({
    required this.radius,
    required this.intensity,
    required this.lightColor,
    super.gameMap,
    super.x,
    super.y,
    super.char = '*',
    super.color = const TcodColor(r: 255, g: 191, b: 63),
    super.name = '<Unnamed>',
    super.blocksMovement = false,
    super.renderOrder = RenderOrder.item,
  });

  final int radius;
  final double intensity;
  final TcodColor lightColor;

  LightSource get lightSource {
    return LightSource(
      x: x,
      y: y,
      radius: radius,
      intensity: intensity,
      color: lightColor,
    );
  }

  @override
  LightEmitter copy() {
    return LightEmitter(
      radius: radius,
      intensity: intensity,
      lightColor: lightColor,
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
