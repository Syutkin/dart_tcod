import 'dart:math' as math;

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

void placeEntitiesInTiles(
  List<({int x, int y})> candidates,
  GameMap dungeon,
  int floorNumber,
  TcodRandom rng,
) {
  if (candidates.isEmpty) {
    return;
  }

  final numberOfMonsters = rng.nextInt(
    0,
    getMaxValueForFloor(maxMonstersByFloor, floorNumber),
  );
  final numberOfItems = rng.nextInt(
    0,
    getMaxValueForFloor(maxItemsByFloor, floorNumber),
  );
  final entities = [
    ...getEntitiesAtRandom(enemyChances, numberOfMonsters, floorNumber, rng),
    ...getEntitiesAtRandom(itemChances, numberOfItems, floorNumber, rng),
  ];

  for (final entity in entities) {
    final point = candidates[rng.nextInt(0, candidates.length - 1)];
    if (dungeon.entities.any(
      (entity) => entity.x == point.x && entity.y == point.y,
    )) {
      continue;
    }

    entity.spawn(dungeon, point.x, point.y);
  }
}

void placeLightEmitterInTiles(
  List<({int x, int y})> candidates,
  GameMap dungeon,
  TcodRandom rng,
) {
  if (candidates.isEmpty || rng.nextInt(1, 100) > 35) {
    return;
  }

  final point = candidates[rng.nextInt(0, candidates.length - 1)];
  if (dungeon.entities.any(
    (entity) => entity.x == point.x && entity.y == point.y,
  )) {
    return;
  }

  entity_factories.createMagicTorch(rng).spawn(dungeon, point.x, point.y);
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

/// Generate a new dungeon map using one of the available generators.
///
/// Each generated floor has an even chance to use the tutorial's original
/// rectangular-room generator, the BSP generator, the noise cave generator, or
/// the heightmap cave generator.
GameMap generateDungeonRandom({
  required int maxRooms,
  required int roomMinSize,
  required int roomMaxSize,
  required int mapWidth,
  required int mapHeight,
  required Engine engine,
  required TcodRandom rng,
}) {
  final generator = switch (rng.nextInt(0, 3)) {
    0 => generateDungeon,
    1 => generateDungeonBsp,
    2 => generateDungeonNoise,
    _ => generateDungeonHeightmap,
  };
  return generator(
    maxRooms: maxRooms,
    roomMinSize: roomMinSize,
    roomMaxSize: roomMaxSize,
    mapWidth: mapWidth,
    mapHeight: mapHeight,
    engine: engine,
    rng: rng,
  );
}

/// Generate a new dungeon map using libtcod BSP subdivision.
GameMap generateDungeonBsp({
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
  final bsp = TcodBsp.create(x: 0, y: 0, width: mapWidth, height: mapHeight);

  try {
    bsp.splitRecursive(
      depth: _bspDepthForRoomTarget(maxRooms),
      minWidth: roomMinSize + 2,
      minHeight: roomMinSize + 2,
      maxHorizontalRatio: 1.5,
      maxVerticalRatio: 1.5,
      random: rng,
    );

    for (final leaf in bsp.preOrder().where((node) => node.isLeaf)) {
      if (rooms.length >= maxRooms) {
        break;
      }

      final newRoom = _roomInBspLeaf(
        leaf,
        roomMinSize: roomMinSize,
        roomMaxSize: roomMaxSize,
        rng: rng,
      );
      if (newRoom == null) {
        continue;
      }

      for (final point in newRoom.inner) {
        dungeon.setTile(point.x, point.y, tile_types.floor);
      }

      if (rooms.isEmpty) {
        final center = newRoom.center;
        player.place(center.x, center.y, gameMap: dungeon);
      } else {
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

      rooms.add(newRoom);
    }
  } finally {
    bsp.dispose();
  }

  if (rooms.isEmpty) {
    throw StateError('BSP dungeon generation did not produce any rooms.');
  }

  dungeon.setTile(
    centerOfLastRoom.x,
    centerOfLastRoom.y,
    tile_types.downStairs,
  );
  dungeon.downstairsLocation = centerOfLastRoom;

  return dungeon;
}

/// Generate a new dungeon map as a large connected noise cave.
GameMap generateDungeonNoise({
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
  final noise = TcodNoise.create(
    dimensions: 2,
    random: rng,
    implementation: TcodNoiseImplementation.fbm,
    octaves: 4,
  );

  try {
    final floorMask = _generateNoiseCaveMask(
      noise,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
    );
    final connectedFloor = _connectCaveRegions(
      floorMask,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      rng: rng,
    );
    _populateCaveDungeon(
      dungeon,
      connectedFloor,
      maxRooms: maxRooms,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      engine: engine,
      rng: rng,
    );
  } finally {
    noise.dispose();
  }

  return dungeon;
}

/// Generate a new dungeon map from a native libtcod heightmap.
GameMap generateDungeonHeightmap({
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
  final heightmap = TcodHeightmap.create(width: mapWidth, height: mapHeight);
  final noise = TcodNoise.create(
    dimensions: 2,
    random: rng,
    implementation: TcodNoiseImplementation.fbm,
    octaves: 4,
  );

  try {
    final floorMask = _generateHeightmapCaveMask(
      heightmap,
      noise,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      rng: rng,
    );
    final connectedFloor = _connectCaveRegions(
      floorMask,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      rng: rng,
    );
    _populateCaveDungeon(
      dungeon,
      connectedFloor,
      maxRooms: maxRooms,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      engine: engine,
      rng: rng,
    );
  } finally {
    noise.dispose();
    heightmap.dispose();
  }

  return dungeon;
}

int _bspDepthForRoomTarget(int maxRooms) {
  var depth = 0;
  var leaves = 1;
  while (leaves < maxRooms) {
    depth += 1;
    leaves *= 2;
  }
  return depth;
}

RectangularRoom? _roomInBspLeaf(
  TcodBsp leaf, {
  required int roomMinSize,
  required int roomMaxSize,
  required TcodRandom rng,
}) {
  final maxRoomWidth = math.min(roomMaxSize, leaf.width - 2);
  final maxRoomHeight = math.min(roomMaxSize, leaf.height - 2);
  if (maxRoomWidth < roomMinSize || maxRoomHeight < roomMinSize) {
    return null;
  }

  final roomWidth = rng.nextInt(roomMinSize, maxRoomWidth);
  final roomHeight = rng.nextInt(roomMinSize, maxRoomHeight);
  final minX = leaf.x + 1;
  final minY = leaf.y + 1;
  final maxX = leaf.x + leaf.width - roomWidth - 1;
  final maxY = leaf.y + leaf.height - roomHeight - 1;
  if (maxX < minX || maxY < minY) {
    return null;
  }

  return RectangularRoom(
    rng.nextInt(minX, maxX),
    rng.nextInt(minY, maxY),
    roomWidth,
    roomHeight,
  );
}

List<List<bool>> _generateNoiseCaveMask(
  TcodNoise noise, {
  required int mapWidth,
  required int mapHeight,
}) {
  const scale = 0.075;
  const threshold = -0.18;
  final noiseValues = noise.sampleGrid2D(
    width: mapWidth,
    height: mapHeight,
    stepX: scale,
    stepY: scale,
  );
  return List.generate(
    mapWidth,
    (x) => List.generate(mapHeight, (y) {
      if (!_isInterior(x, y, mapWidth, mapHeight)) {
        return false;
      }
      final distanceToCenter = _normalizedDistanceToCenter(
        x,
        y,
        mapWidth: mapWidth,
        mapHeight: mapHeight,
      );
      final centerBias = (1 - distanceToCenter).clamp(0.0, 1.0) * 0.18;
      final value = noiseValues[x][y];
      return value + centerBias > threshold;
    }),
  );
}

List<List<bool>> _generateHeightmapCaveMask(
  TcodHeightmap heightmap,
  TcodNoise noise, {
  required int mapWidth,
  required int mapHeight,
  required TcodRandom rng,
}) {
  final smallerDimension = math.min(mapWidth, mapHeight);
  final hillCount = math.max(4, math.min(8, mapWidth * mapHeight ~/ 700));

  heightmap.clear();
  heightmap.midPointDisplacement(random: rng, roughness: 0.65);
  heightmap.addFbm(
    noise,
    mulX: 0.09,
    mulY: 0.09,
    octaves: 4,
    delta: 0.1,
    scale: 0.55,
  );
  heightmap.addHill(
    x: mapWidth / 2,
    y: mapHeight / 2,
    radius: smallerDimension * 0.35,
    height: 1.2,
  );

  for (var i = 0; i < hillCount; i += 1) {
    heightmap.addHill(
      x: rng.nextInt(2, mapWidth - 3).toDouble(),
      y: rng.nextInt(2, mapHeight - 3).toDouble(),
      radius: rng
          .nextInt(
            math.max(3, smallerDimension ~/ 9),
            math.max(4, smallerDimension ~/ 4),
          )
          .toDouble(),
      height: rng.nextDouble(0.25, 0.7),
    );
  }

  heightmap.rainErosion(
    dropCount: math.max(60, mapWidth * mapHeight ~/ 7),
    erosionCoefficient: 0.04,
    sedimentationCoefficient: 0.03,
    random: rng,
  );
  heightmap.normalize();

  const threshold = 0.52;
  return List.generate(
    mapWidth,
    (x) => List.generate(mapHeight, (y) {
      if (!_isInterior(x, y, mapWidth, mapHeight)) {
        return false;
      }
      final distanceToCenter = _normalizedDistanceToCenter(
        x,
        y,
        mapWidth: mapWidth,
        mapHeight: mapHeight,
      );
      final centerBias = (1 - distanceToCenter).clamp(0.0, 1.0) * 0.12;
      final edgePenalty = distanceToCenter * 0.18;
      return heightmap.getValue(x, y) + centerBias - edgePenalty > threshold;
    }),
  );
}

List<({int x, int y})> _connectCaveRegions(
  List<List<bool>> floorMask, {
  required int mapWidth,
  required int mapHeight,
  required TcodRandom rng,
}) {
  final regions = _connectedCaveRegions(floorMask)
    ..sort((a, b) => b.length.compareTo(a.length));
  if (regions.isEmpty) {
    _carveFallbackCave(floorMask);
    regions.add(_connectedCaveRegions(floorMask).single);
  }

  final connectedFloor = <({int x, int y})>[...regions.first];
  final floorLookup = <({int x, int y})>{...regions.first};

  for (final region in regions.skip(1)) {
    final (:start, :end) = _closestConnection(connectedFloor, region);
    for (final point in tunnelBetween(start, end, rng)) {
      if (!_isInterior(point.x, point.y, mapWidth, mapHeight)) {
        continue;
      }
      floorMask[point.x][point.y] = true;
      if (floorLookup.add(point)) {
        connectedFloor.add(point);
      }
    }

    for (final point in region) {
      if (floorLookup.add(point)) {
        connectedFloor.add(point);
      }
    }
  }

  return connectedFloor;
}

void _populateCaveDungeon(
  GameMap dungeon,
  List<({int x, int y})> connectedFloor, {
  required int maxRooms,
  required int mapWidth,
  required int mapHeight,
  required Engine engine,
  required TcodRandom rng,
}) {
  for (final point in connectedFloor) {
    dungeon.setTile(point.x, point.y, tile_types.floor);
  }

  final start = _pointClosestToCenter(
    connectedFloor,
    mapWidth: mapWidth,
    mapHeight: mapHeight,
  );
  final stairs = _farthestPointFrom(connectedFloor, start);
  engine.player.place(start.x, start.y, gameMap: dungeon);

  dungeon.setTile(stairs.x, stairs.y, tile_types.downStairs);
  dungeon.downstairsLocation = stairs;

  final placementCandidates = connectedFloor
      .where((point) => point != start && point != stairs)
      .toList(growable: false);
  final placementPasses = math.max(
    1,
    math.min(maxRooms, connectedFloor.length ~/ 35),
  );
  for (var i = 0; i < placementPasses; i += 1) {
    placeEntitiesInTiles(
      placementCandidates,
      dungeon,
      engine.gameWorld.currentFloor,
      rng,
    );
    placeLightEmitterInTiles(placementCandidates, dungeon, rng);
  }
}

List<List<({int x, int y})>> _connectedCaveRegions(List<List<bool>> floorMask) {
  final width = floorMask.length;
  final height = floorMask.first.length;
  final visited = List.generate(width, (_) => List.filled(height, false));
  final regions = <List<({int x, int y})>>[];

  for (var x = 1; x < width - 1; x += 1) {
    for (var y = 1; y < height - 1; y += 1) {
      if (!floorMask[x][y] || visited[x][y]) {
        continue;
      }
      regions.add(_floodFillRegion(floorMask, visited, (x: x, y: y)));
    }
  }

  return regions;
}

List<({int x, int y})> _floodFillRegion(
  List<List<bool>> floorMask,
  List<List<bool>> visited,
  ({int x, int y}) start,
) {
  final region = <({int x, int y})>[];
  final queue = <({int x, int y})>[start];
  visited[start.x][start.y] = true;

  for (var index = 0; index < queue.length; index += 1) {
    final point = queue[index];
    region.add(point);

    for (final neighbor in _cardinalNeighbors(point)) {
      if (!_isInterior(
        neighbor.x,
        neighbor.y,
        floorMask.length,
        floorMask.first.length,
      )) {
        continue;
      }
      if (!floorMask[neighbor.x][neighbor.y] ||
          visited[neighbor.x][neighbor.y]) {
        continue;
      }
      visited[neighbor.x][neighbor.y] = true;
      queue.add(neighbor);
    }
  }

  return region;
}

Iterable<({int x, int y})> _cardinalNeighbors(({int x, int y}) point) sync* {
  yield (x: point.x - 1, y: point.y);
  yield (x: point.x + 1, y: point.y);
  yield (x: point.x, y: point.y - 1);
  yield (x: point.x, y: point.y + 1);
}

({({int x, int y}) start, ({int x, int y}) end}) _closestConnection(
  List<({int x, int y})> connected,
  List<({int x, int y})> region,
) {
  var bestStart = connected.first;
  var bestEnd = region.first;
  var bestDistance = _distanceSquared(bestStart, bestEnd);

  for (final start in connected) {
    for (final end in region) {
      final distance = _distanceSquared(start, end);
      if (distance < bestDistance) {
        bestStart = start;
        bestEnd = end;
        bestDistance = distance;
      }
    }
  }

  return (start: bestStart, end: bestEnd);
}

({int x, int y}) _pointClosestToCenter(
  List<({int x, int y})> points, {
  required int mapWidth,
  required int mapHeight,
}) {
  final center = (x: mapWidth ~/ 2, y: mapHeight ~/ 2);
  return points.reduce((best, point) {
    return _distanceSquared(point, center) < _distanceSquared(best, center)
        ? point
        : best;
  });
}

({int x, int y}) _farthestPointFrom(
  List<({int x, int y})> points,
  ({int x, int y}) origin,
) {
  return points.reduce((best, point) {
    return _distanceSquared(point, origin) > _distanceSquared(best, origin)
        ? point
        : best;
  });
}

int _distanceSquared(({int x, int y}) a, ({int x, int y}) b) {
  final dx = a.x - b.x;
  final dy = a.y - b.y;
  return dx * dx + dy * dy;
}

double _normalizedDistanceToCenter(
  int x,
  int y, {
  required int mapWidth,
  required int mapHeight,
}) {
  final dx = (x - mapWidth / 2) / (mapWidth / 2);
  final dy = (y - mapHeight / 2) / (mapHeight / 2);
  return math.sqrt(dx * dx + dy * dy).clamp(0.0, 1.0);
}

bool _isInterior(int x, int y, int width, int height) {
  return x > 0 && y > 0 && x < width - 1 && y < height - 1;
}

void _carveFallbackCave(List<List<bool>> floorMask) {
  final width = floorMask.length;
  final height = floorMask.first.length;
  final centerX = width ~/ 2;
  final centerY = height ~/ 2;
  final radiusX = math.max(2, width ~/ 5);
  final radiusY = math.max(2, height ~/ 5);

  for (var x = 1; x < width - 1; x += 1) {
    for (var y = 1; y < height - 1; y += 1) {
      final dx = (x - centerX) / radiusX;
      final dy = (y - centerY) / radiusY;
      floorMask[x][y] = dx * dx + dy * dy <= 1;
    }
  }
}
