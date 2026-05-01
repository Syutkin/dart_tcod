import 'dart:convert';
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/consumable.dart';
import 'components/equippable.dart';
import 'engine.dart';
import 'entity.dart';
import 'entity_factories.dart' as entity_factories;
import 'game_map.dart';
import 'message_log.dart';
import 'render_order.dart';
import 'tile_types.dart' as tile_types;

const String saveGamePath = 'savegame.sav';
const int saveGameVersion = 4;

void saveGame(Engine engine) {
  const encoder = JsonEncoder.withIndent('  ');
  File(saveGamePath).writeAsStringSync(encoder.convert(_engineToJson(engine)));
}

Engine loadGame(TcodRandom rng) {
  final decoded = jsonDecode(File(saveGamePath).readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Save data must be a JSON object.');
  }
  if (decoded['version'] != saveGameVersion) {
    throw FormatException('Unsupported save version: ${decoded['version']}.');
  }
  return _engineFromJson(decoded, rng);
}

void deleteSaveGame() {
  final file = File(saveGamePath);
  if (file.existsSync()) {
    file.deleteSync();
  }
}

Map<String, Object?> _engineToJson(Engine engine) {
  final gameMap = engine.gameMap;
  return {
    'version': saveGameVersion,
    'player': _actorToJson(engine.player, type: 'player'),
    'gameWorld': _gameWorldToJson(engine.gameWorld),
    'map': {
      'width': gameMap.width,
      'height': gameMap.height,
      'downstairsLocation': {
        'x': gameMap.downstairsLocation.x,
        'y': gameMap.downstairsLocation.y,
      },
      'tiles': List.generate(
        gameMap.width,
        (x) =>
            List.generate(gameMap.height, (y) => _tileId(gameMap.tiles[x][y])),
      ),
      'explored': List.generate(
        gameMap.width,
        (x) => List.generate(gameMap.height, (y) => gameMap.explored[x][y]),
      ),
      'entities': [
        for (final entity in gameMap.entities)
          if (!identical(entity, engine.player)) _entityToJson(entity),
      ],
    },
    'messageLog': [
      for (final message in engine.messageLog.messages) _messageToJson(message),
    ],
    'mouseLocation': {'x': engine.mouseLocation.x, 'y': engine.mouseLocation.y},
  };
}

Engine _engineFromJson(Map<String, Object?> json, TcodRandom rng) {
  final player = _actorFromJson(_asMap(json['player']));
  final engine = Engine(player: player, rng: rng);
  engine.gameWorld = _gameWorldFromJson(_asMap(json['gameWorld']), engine);

  final mapJson = _asMap(json['map']);
  final width = mapJson['width'] as int;
  final height = mapJson['height'] as int;
  final gameMap = GameMap(engine, width, height);
  engine.gameMap = gameMap;
  final downstairsLocation = _asMap(mapJson['downstairsLocation']);
  gameMap.downstairsLocation = (
    x: downstairsLocation['x'] as int,
    y: downstairsLocation['y'] as int,
  );

  final tiles = mapJson['tiles'] as List<Object?>;
  final explored = mapJson['explored'] as List<Object?>;
  for (var x = 0; x < width; x++) {
    final tileColumn = tiles[x] as List<Object?>;
    final exploredColumn = explored[x] as List<Object?>;
    for (var y = 0; y < height; y++) {
      gameMap.setTile(x, y, _tileFromId(tileColumn[y] as String));
      gameMap.explored[x][y] = exploredColumn[y] as bool;
    }
  }

  player.place(player.x, player.y, gameMap: gameMap);
  _restoreInventory(player, _asMap(json['player']));

  for (final entityJson in mapJson['entities'] as List<Object?>) {
    final entity = _entityFromJson(_asMap(entityJson));
    entity.place(entity.x, entity.y, gameMap: gameMap);
    if (entity is Actor) {
      _restoreInventory(entity, _asMap(entityJson));
    }
  }

  for (final messageJson in json['messageLog'] as List<Object?>) {
    engine.messageLog.messages.add(_messageFromJson(_asMap(messageJson)));
  }

  final mouseLocation = _asMap(json['mouseLocation']);
  engine.mouseLocation = (
    x: mouseLocation['x'] as int,
    y: mouseLocation['y'] as int,
  );
  engine.updateFov();
  return engine;
}

Map<String, Object?> _entityToJson(Entity entity) {
  return switch (entity) {
    Actor actor => _actorToJson(actor, type: _actorType(actor)),
    Item item => _itemToJson(item),
    LightEmitter emitter => _lightEmitterToJson(emitter),
    _ => throw StateError(
      'Can not serialize entity type ${entity.runtimeType}.',
    ),
  };
}

Entity _entityFromJson(Map<String, Object?> json) {
  return switch (json['kind']) {
    'actor' => _actorFromJson(json),
    'item' => _itemFromJson(json),
    'lightEmitter' => _lightEmitterFromJson(json),
    final kind => throw FormatException('Unknown entity kind: $kind.'),
  };
}

Map<String, Object?> _actorToJson(Actor actor, {required String type}) {
  return {
    'kind': 'actor',
    'type': type,
    ..._entityStateToJson(actor),
    'fighter': {
      'hp': actor.fighter.hp,
      'maxHp': actor.fighter.maxHp,
      'baseDefense': actor.fighter.baseDefense,
      'basePower': actor.fighter.basePower,
    },
    'level': {
      'currentLevel': actor.level.currentLevel,
      'currentXp': actor.level.currentXp,
      'levelUpBase': actor.level.levelUpBase,
      'levelUpFactor': actor.level.levelUpFactor,
      'xpGiven': actor.level.xpGiven,
    },
    'ai': _aiToJson(actor.ai),
    'inventory': [for (final item in actor.inventory.items) _itemToJson(item)],
    'equipment': _equipmentToJson(actor),
  };
}

Actor _actorFromJson(Map<String, Object?> json) {
  final actor = switch (json['type']) {
    'player' => entity_factories.player.copy(),
    'orc' => entity_factories.orc.copy(),
    'troll' => entity_factories.troll.copy(),
    final type => throw FormatException('Unknown actor type: $type.'),
  };
  _applyEntityState(actor, json);

  final fighterJson = _asMap(json['fighter']);
  actor.fighter.maxHp = fighterJson['maxHp'] as int;
  actor.fighter.baseDefense = fighterJson['baseDefense'] as int;
  actor.fighter.basePower = fighterJson['basePower'] as int;
  final levelJson = _asMap(json['level']);
  actor.level.currentLevel = levelJson['currentLevel'] as int;
  actor.level.currentXp = levelJson['currentXp'] as int;
  actor.level.levelUpBase = levelJson['levelUpBase'] as int;
  actor.level.levelUpFactor = levelJson['levelUpFactor'] as int;
  actor.level.xpGiven = levelJson['xpGiven'] as int;
  actor.ai = _aiFromJson(actor, json['ai']);
  actor.fighter.hp = fighterJson['hp'] as int;
  return actor;
}

Map<String, Object?> _itemToJson(Item item) {
  return {'kind': 'item', 'type': _itemType(item), ..._entityStateToJson(item)};
}

Item _itemFromJson(Map<String, Object?> json) {
  final item = switch (json['type']) {
    'healthPotion' => entity_factories.healthPotion.copy(),
    'lightningScroll' => entity_factories.lightningScroll.copy(),
    'confusionScroll' => entity_factories.confusionScroll.copy(),
    'fireballScroll' => entity_factories.fireballScroll.copy(),
    'dagger' => entity_factories.dagger.copy(),
    'sword' => entity_factories.sword.copy(),
    'leatherArmor' => entity_factories.leatherArmor.copy(),
    'chainMail' => entity_factories.chainMail.copy(),
    final type => throw FormatException('Unknown item type: $type.'),
  };
  _applyEntityState(item, json);
  return item;
}

Map<String, Object?> _lightEmitterToJson(LightEmitter emitter) {
  return {
    'kind': 'lightEmitter',
    'type': _lightEmitterType(emitter),
    ..._entityStateToJson(emitter),
    'radius': emitter.radius,
    'intensity': emitter.intensity,
    'lightColor': _colorToJson(emitter.lightColor),
  };
}

LightEmitter _lightEmitterFromJson(Map<String, Object?> json) {
  final emitter = switch (json['type']) {
    'torch' || 'magicTorch' => LightEmitter(
      radius: json['radius'] as int,
      intensity: (json['intensity'] as num).toDouble(),
      lightColor: _colorFromJson(_asMap(json['lightColor'])),
    ),
    final type => throw FormatException('Unknown light emitter type: $type.'),
  };
  _applyEntityState(emitter, json);
  return emitter;
}

String _lightEmitterType(LightEmitter emitter) {
  return emitter.name == entity_factories.magicTorch.name
      ? 'magicTorch'
      : 'torch';
}

void _restoreInventory(Actor actor, Map<String, Object?> json) {
  actor.inventory.items.clear();
  for (final itemJson in json['inventory'] as List<Object?>) {
    final item = _itemFromJson(_asMap(itemJson));
    item.parent = actor.inventory;
    actor.inventory.items.add(item);
  }

  final equipmentJson = _asMap(json['equipment']);
  actor.equipment.weapon = _inventoryItemAt(actor, equipmentJson['weapon']);
  actor.equipment.armor = _inventoryItemAt(actor, equipmentJson['armor']);
}

Map<String, Object?> _entityStateToJson(Entity entity) {
  return {
    'x': entity.x,
    'y': entity.y,
    'char': entity.char,
    'color': _colorToJson(entity.color),
    'name': entity.name,
    'blocksMovement': entity.blocksMovement,
    'renderOrder': entity.renderOrder.name,
  };
}

void _applyEntityState(Entity entity, Map<String, Object?> json) {
  entity
    ..x = json['x'] as int
    ..y = json['y'] as int
    ..char = json['char'] as String
    ..color = _colorFromJson(_asMap(json['color']))
    ..name = json['name'] as String
    ..blocksMovement = json['blocksMovement'] as bool
    ..renderOrder = RenderOrder.values.byName(json['renderOrder'] as String);
}

Map<String, Object?> _aiToJson(BaseAI? ai) {
  return switch (ai) {
    null => {'type': null},
    HostileEnemy() => {'type': 'hostile'},
    ConfusedEnemy() => {
      'type': 'confused',
      'turnsRemaining': ai.turnsRemaining,
      'previousAi': _aiToJson(ai.previousAi),
    },
    _ => throw StateError('Can not serialize AI type ${ai.runtimeType}.'),
  };
}

BaseAI? _aiFromJson(Actor actor, Object? json) {
  final aiJson = _asMap(json);
  return switch (aiJson['type']) {
    null => null,
    'hostile' => HostileEnemy(actor),
    'confused' => ConfusedEnemy(
      actor,
      previousAi: _aiFromJson(actor, aiJson['previousAi'])!,
      turnsRemaining: aiJson['turnsRemaining'] as int,
    ),
    final type => throw FormatException('Unknown AI type: $type.'),
  };
}

Map<String, Object?> _messageToJson(Message message) {
  return {
    'plainText': message.plainText,
    'foreground': _colorToJson(message.foreground),
    'count': message.count,
  };
}

Message _messageFromJson(Map<String, Object?> json) {
  return Message(
    json['plainText'] as String,
    _colorFromJson(_asMap(json['foreground'])),
  )..count = json['count'] as int;
}

Map<String, Object?> _colorToJson(TcodColor color) {
  return {'r': color.r, 'g': color.g, 'b': color.b};
}

TcodColor _colorFromJson(Map<String, Object?> json) {
  return TcodColor(
    r: json['r'] as int,
    g: json['g'] as int,
    b: json['b'] as int,
  );
}

String _tileId(tile_types.Tile tile) {
  if (identical(tile, tile_types.downStairs)) {
    return 'downStairs';
  }
  return identical(tile, tile_types.floor) ? 'floor' : 'wall';
}

tile_types.Tile _tileFromId(String id) {
  return switch (id) {
    'floor' => tile_types.floor,
    'wall' => tile_types.wall,
    'downStairs' => tile_types.downStairs,
    _ => throw FormatException('Unknown tile id: $id.'),
  };
}

Map<String, Object?> _gameWorldToJson(GameWorld gameWorld) {
  return {
    'currentFloor': gameWorld.currentFloor,
    'mapWidth': gameWorld.mapWidth,
    'mapHeight': gameWorld.mapHeight,
    'maxRooms': gameWorld.maxRooms,
    'roomMinSize': gameWorld.roomMinSize,
    'roomMaxSize': gameWorld.roomMaxSize,
  };
}

GameWorld _gameWorldFromJson(Map<String, Object?> json, Engine engine) {
  return GameWorld(
    engine: engine,
    currentFloor: json['currentFloor'] as int,
    mapWidth: json['mapWidth'] as int,
    mapHeight: json['mapHeight'] as int,
    maxRooms: json['maxRooms'] as int,
    roomMinSize: json['roomMinSize'] as int,
    roomMaxSize: json['roomMaxSize'] as int,
  );
}

String _actorType(Actor actor) {
  final lowerName = actor.name.toLowerCase();
  if (lowerName.contains('orc')) {
    return 'orc';
  }
  if (lowerName.contains('troll')) {
    return 'troll';
  }
  throw StateError('Unknown actor factory for ${actor.name}.');
}

String _itemType(Item item) {
  return switch (item.consumable) {
    HealingConsumable() => 'healthPotion',
    LightningDamageConsumable() => 'lightningScroll',
    ConfusionConsumable() => 'confusionScroll',
    FireballDamageConsumable() => 'fireballScroll',
    null => switch (item.equippable) {
      Dagger() => 'dagger',
      Sword() => 'sword',
      LeatherArmor() => 'leatherArmor',
      ChainMail() => 'chainMail',
      _ => throw StateError('Unknown item factory for ${item.name}.'),
    },
    _ => throw StateError('Unknown item factory for ${item.name}.'),
  };
}

Map<String, Object?> _equipmentToJson(Actor actor) {
  return {
    'weapon': _inventoryIndexOf(actor, actor.equipment.weapon),
    'armor': _inventoryIndexOf(actor, actor.equipment.armor),
  };
}

int? _inventoryIndexOf(Actor actor, Item? item) {
  if (item == null) {
    return null;
  }
  final index = actor.inventory.items.indexOf(item);
  if (index == -1) {
    return null;
  }
  return index;
}

Item? _inventoryItemAt(Actor actor, Object? index) {
  if (index == null) {
    return null;
  }
  return actor.inventory.items[index as int];
}

Map<String, Object?> _asMap(Object? value) {
  if (value is Map<String, Object?>) {
    return value;
  }
  if (value is Map) {
    return value.cast<String, Object?>();
  }
  throw FormatException('Expected JSON object, got ${value.runtimeType}.');
}
