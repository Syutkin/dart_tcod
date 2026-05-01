import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'entity_factories.dart' as entity_factories;
import 'engine.dart';
import 'game_map.dart';
import 'tile_types.dart' as tile_types;

final maxItemsByFloor = <({int floorMinimum, int value})>[
  (floorMinimum: 1, value: 1),
  (floorMinimum: 4, value: 2),
];

final maxMonstersByFloor = <({int floorMinimum, int value})>[
  (floorMinimum: 1, value: 2),
  (floorMinimum: 4, value: 3),
  (floorMinimum: 6, value: 5),
];

final itemChances = <int, List<({Entity entity, int weight})>>{
  0: [(entity: entity_factories.healthPotion, weight: 35)],
  2: [(entity: entity_factories.confusionScroll, weight: 10)],
  4: [
    (entity: entity_factories.lightningScroll, weight: 25),
    (entity: entity_factories.sword, weight: 5),
  ],
  6: [
    (entity: entity_factories.fireballScroll, weight: 25),
    (entity: entity_factories.chainMail, weight: 15),
  ],
};

final enemyChances = <int, List<({Entity entity, int weight})>>{
  0: [(entity: entity_factories.orc, weight: 80)],
  3: [(entity: entity_factories.troll, weight: 15)],
  5: [(entity: entity_factories.troll, weight: 30)],
  7: [(entity: entity_factories.troll, weight: 60)],
};

int getMaxValueForFloor(
  List<({int floorMinimum, int value})> maxValueByFloor,
  int floor,
) {
  var currentValue = 0;

  for (final (:floorMinimum, :value) in maxValueByFloor) {
    if (floorMinimum > floor) {
      break;
    }
    currentValue = value;
  }

  return currentValue;
}

List<Entity> getEntitiesAtRandom(
  Map<int, List<({Entity entity, int weight})>> weightedChancesByFloor,
  int numberOfEntities,
  int floor,
  TcodRandom rng,
) {
  final entityWeightedChances = <Entity, int>{};

  for (final MapEntry(key: floorMinimum, value: values)
      in weightedChancesByFloor.entries) {
    if (floorMinimum > floor) {
      break;
    }
    for (final (:entity, :weight) in values) {
      entityWeightedChances[entity] = weight;
    }
  }

  final entities = entityWeightedChances.keys.toList();
  final weights = entityWeightedChances.values.toList();
  final totalWeight = weights.fold(0, (sum, weight) => sum + weight);
  if (totalWeight <= 0) {
    return const [];
  }

  return [
    for (var i = 0; i < numberOfEntities; i++)
      _chooseWeightedEntity(entities, weights, totalWeight, rng),
  ];
}

Entity _chooseWeightedEntity(
  List<Entity> entities,
  List<int> weights,
  int totalWeight,
  TcodRandom rng,
) {
  var roll = rng.nextInt(1, totalWeight);
  for (var i = 0; i < entities.length; i++) {
    roll -= weights[i];
    if (roll <= 0) {
      return entities[i];
    }
  }
  return entities.last;
}

final class RectangularRoom {
  RectangularRoom(this.x1, this.y1, int width, int height)
    : x2 = x1 + width,
      y2 = y1 + height;

  final int x1;
  final int y1;
  final int x2;
  final int y2;

  ({int x, int y}) get center {
    return (x: (x1 + x2) ~/ 2, y: (y1 + y2) ~/ 2);
  }

  /// Return the inner area of this room, matching the tutorial's slice bounds.
  Iterable<({int x, int y})> get inner sync* {
    for (var x = x1 + 1; x < x2; x++) {
      for (var y = y1 + 1; y < y2; y++) {
        yield (x: x, y: y);
      }
    }
  }

  /// Return true if this room overlaps with another RectangularRoom.
  bool intersects(RectangularRoom other) {
    return x1 <= other.x2 && x2 >= other.x1 && y1 <= other.y2 && y2 >= other.y1;
  }
}

void placeEntities(
  RectangularRoom room,
  GameMap dungeon,
  int floorNumber,
  TcodRandom rng,
) {
  final numberOfMonsters = rng.nextInt(
    0,
    getMaxValueForFloor(maxMonstersByFloor, floorNumber),
  );
  final numberOfItems = rng.nextInt(
    0,
    getMaxValueForFloor(maxItemsByFloor, floorNumber),
  );
  final monsters = getEntitiesAtRandom(
    enemyChances,
    numberOfMonsters,
    floorNumber,
    rng,
  );
  final items = getEntitiesAtRandom(
    itemChances,
    numberOfItems,
    floorNumber,
    rng,
  );

  for (final entity in [...monsters, ...items]) {
    final x = rng.nextInt(room.x1 + 1, room.x2 - 1);
    final y = rng.nextInt(room.y1 + 1, room.y2 - 1);

    if (dungeon.entities.any((entity) => entity.x == x && entity.y == y)) {
      continue;
    }

    entity.spawn(dungeon, x, y);
  }
}

void placeLightEmitters(RectangularRoom room, GameMap dungeon, TcodRandom rng) {
  if (rng.nextInt(1, 100) > 35) {
    return;
  }

  final x = rng.nextInt(room.x1 + 1, room.x2 - 1);
  final y = rng.nextInt(room.y1 + 1, room.y2 - 1);

  if (dungeon.entities.any((entity) => entity.x == x && entity.y == y)) {
    return;
  }

  entity_factories.createMagicTorch(rng).spawn(dungeon, x, y);
}

/// Return an L-shaped tunnel between these two points.
Iterable<({int x, int y})> tunnelBetween(
  ({int x, int y}) start,
  ({int x, int y}) end,
  TcodRandom rng,
) sync* {
  final corner = rng.nextInt(0, 1) == 0
      // Move horizontally, then vertically.
      ? (x: end.x, y: start.y)
      // Move vertically, then horizontally.
      : (x: start.x, y: end.y);

  // Dart's sync* mirrors the Python tutorial's yield-based generator.
  yield* TcodLine.bresenham(start, corner);
  yield* TcodLine.bresenham(corner, end);
}

/// Generate a new dungeon map.
GameMap generateDungeon({
  required int maxRooms,
  required int roomMinSize,
  required int roomMaxSize,
  required int mapWidth,
  required int mapHeight,
  required Engine engine,
  required TcodRandom rng,
}) {
  final player = engine.player;
  final dungeon = GameMap(engine, mapWidth, mapHeight, entities: [player]);
  final rooms = <RectangularRoom>[];
  var centerOfLastRoom = (x: 0, y: 0);

  for (var r = 0; r < maxRooms; r++) {
    final roomWidth = rng.nextInt(roomMinSize, roomMaxSize);
    final roomHeight = rng.nextInt(roomMinSize, roomMaxSize);
    final x = rng.nextInt(0, dungeon.width - roomWidth - 1);
    final y = rng.nextInt(0, dungeon.height - roomHeight - 1);

    // RectangularRoom makes rectangles easier to work with.
    final newRoom = RectangularRoom(x, y, roomWidth, roomHeight);

    // Run through the other rooms and see if they intersect with this one.
    if (rooms.any(newRoom.intersects)) {
      continue;
    }

    // Dig out this room's inner area.
    for (final point in newRoom.inner) {
      dungeon.setTile(point.x, point.y, tile_types.floor);
    }

    if (rooms.isEmpty) {
      // The first room is where the player starts.
      final center = newRoom.center;
      player.place(center.x, center.y, gameMap: dungeon);
    } else {
      // Dig out a tunnel between this room and the previous one.
      for (final point in tunnelBetween(
        rooms.last.center,
        newRoom.center,
        rng,
      )) {
        dungeon.setTile(point.x, point.y, tile_types.floor);
      }
    }
    centerOfLastRoom = newRoom.center;

    placeEntities(newRoom, dungeon, engine.gameWorld.currentFloor, rng);
    placeLightEmitters(newRoom, dungeon, rng);

    // Finally, append the new room to the list.
    rooms.add(newRoom);
  }

  dungeon.setTile(
    centerOfLastRoom.x,
    centerOfLastRoom.y,
    tile_types.downStairs,
  );
  dungeon.downstairsLocation = centerOfLastRoom;

  return dungeon;
}
