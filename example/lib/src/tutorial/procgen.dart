import 'package:dart_tcod/dart_tcod.dart';

import 'entity_factories.dart' as entity_factories;
import 'engine.dart';
import 'game_map.dart';
import 'tile_types.dart' as tile_types;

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
  int maximumMonsters,
  int maximumItems,
  TcodRandom rng,
) {
  final numberOfMonsters = rng.nextInt(0, maximumMonsters);
  final numberOfItems = rng.nextInt(0, maximumItems);

  for (var i = 0; i < numberOfMonsters; i++) {
    final x = rng.nextInt(room.x1 + 1, room.x2 - 1);
    final y = rng.nextInt(room.y1 + 1, room.y2 - 1);

    if (dungeon.entities.any((entity) => entity.x == x && entity.y == y)) {
      continue;
    }

    if (rng.nextDouble(0, 1) < 0.8) {
      entity_factories.orc.spawn(dungeon, x, y);
    } else {
      entity_factories.troll.spawn(dungeon, x, y);
    }
  }

  for (var i = 0; i < numberOfItems; i++) {
    final x = rng.nextInt(room.x1 + 1, room.x2 - 1);
    final y = rng.nextInt(room.y1 + 1, room.y2 - 1);

    if (dungeon.entities.any((entity) => entity.x == x && entity.y == y)) {
      continue;
    }

    final itemChance = rng.nextDouble(0, 1);
    if (itemChance < 0.7) {
      entity_factories.healthPotion.spawn(dungeon, x, y);
    } else if (itemChance < 0.8) {
      entity_factories.fireballScroll.spawn(dungeon, x, y);
    } else if (itemChance < 0.9) {
      entity_factories.confusionScroll.spawn(dungeon, x, y);
    } else {
      entity_factories.lightningScroll.spawn(dungeon, x, y);
    }
  }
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
  required int maxMonstersPerRoom,
  required int maxItemsPerRoom,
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

    placeEntities(newRoom, dungeon, maxMonstersPerRoom, maxItemsPerRoom, rng);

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
