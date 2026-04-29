import 'package:dart_tcod/dart_tcod.dart';

import 'engine.dart';
import 'entity.dart';
import 'procgen.dart' as procgen;
import 'tile_types.dart' as tile_types;

final class GameMap implements EntityParent {
  GameMap(
    this.engine,
    this.width,
    this.height, {
    Iterable<Entity> entities = const [],
  }) : tiles = List.generate(
         width,
         (_) => List.generate(height, (_) => tile_types.wall),
       ),
       entities = <Entity>{},
       visible = List.generate(width, (_) => List.filled(height, false)),
       explored = List.generate(width, (_) => List.filled(height, false)),
       downstairsLocation = (x: 0, y: 0),
       _fovMap = TcodMap.create(width: width, height: height) {
    _fovMap.clear(transparent: false, walkable: false);
    for (final entity in entities) {
      entity.place(entity.x, entity.y, gameMap: this);
    }
  }

  final Engine engine;
  final int width;
  final int height;
  final List<List<tile_types.Tile>> tiles;
  final Set<Entity> entities;
  final List<List<bool>> visible;
  final List<List<bool>> explored;
  ({int x, int y}) downstairsLocation;
  final TcodMap _fovMap;

  @override
  GameMap get gameMap => this;

  Iterable<Actor> get actors sync* {
    for (final entity in entities) {
      if (entity is Actor && entity.isAlive) {
        yield entity;
      }
    }
  }

  Iterable<Item> get items sync* {
    for (final entity in entities) {
      if (entity is Item) {
        yield entity;
      }
    }
  }

  bool inBounds(int x, int y) {
    return 0 <= x && x < width && 0 <= y && y < height;
  }

  Entity? getBlockingEntityAtLocation(int locationX, int locationY) {
    for (final entity in entities) {
      if (entity.blocksMovement &&
          entity.x == locationX &&
          entity.y == locationY) {
        return entity;
      }
    }

    return null;
  }

  Actor? getActorAtLocation(int x, int y) {
    for (final actor in actors) {
      if (actor.x == x && actor.y == y) {
        return actor;
      }
    }

    return null;
  }

  void setTile(int x, int y, tile_types.Tile tile) {
    tiles[x][y] = tile;
    _fovMap.setProperties(
      x,
      y,
      transparent: tile.transparent,
      walkable: tile.walkable,
    );
  }

  void computeFov(int originX, int originY, {int radius = 8}) {
    _fovMap.computeFov(originX, originY, maxRadius: radius);

    for (var x = 0; x < width; x++) {
      for (var y = 0; y < height; y++) {
        final isVisible = _fovMap.isInFov(x, y);
        visible[x][y] = isVisible;
        if (isVisible) {
          explored[x][y] = true;
        }
      }
    }
  }

  List<List<TcodConsoleTile>> get renderedTiles {
    return List.generate(
      width,
      (x) => List.generate(height, (y) {
        if (visible[x][y]) {
          return tiles[x][y].light;
        }
        if (explored[x][y]) {
          return tiles[x][y].dark;
        }
        return tile_types.shroud;
      }),
    );
  }

  void render(TcodConsole console) {
    // Visible tiles use the light layer, explored tiles use the dark layer,
    // and unexplored tiles are hidden by the shroud.
    console.tilesRgb.fillRect(0, 0, width, height, renderedTiles);
    final entitiesSortedForRendering = entities.toList()
      ..sort((a, b) => a.renderOrder.index.compareTo(b.renderOrder.index));

    for (final entity in entitiesSortedForRendering) {
      if (visible[entity.x][entity.y]) {
        console.print(
          entity.x,
          entity.y,
          entity.char,
          foreground: entity.color,
        );
      }
    }
  }

  void dispose() {
    _fovMap.dispose();
  }
}

final class GameWorld {
  GameWorld({
    required this.engine,
    required this.mapWidth,
    required this.mapHeight,
    required this.maxRooms,
    required this.roomMinSize,
    required this.roomMaxSize,
    required this.maxMonstersPerRoom,
    required this.maxItemsPerRoom,
    this.currentFloor = 0,
  });

  final Engine engine;
  final int mapWidth;
  final int mapHeight;
  final int maxRooms;
  final int roomMinSize;
  final int roomMaxSize;
  final int maxMonstersPerRoom;
  final int maxItemsPerRoom;
  int currentFloor;

  void generateFloor() {
    if (currentFloor > 0) {
      engine.gameMap.dispose();
    }

    currentFloor += 1;
    engine.gameMap = procgen.generateDungeon(
      maxRooms: maxRooms,
      roomMinSize: roomMinSize,
      roomMaxSize: roomMaxSize,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      maxMonstersPerRoom: maxMonstersPerRoom,
      maxItemsPerRoom: maxItemsPerRoom,
      engine: engine,
      rng: engine.rng,
    );
  }
}
