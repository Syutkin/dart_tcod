import 'dart:math' as math;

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
       light = List.generate(width, (_) => List.filled(height, 0)),
       downstairsLocation = (x: 0, y: 0) {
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
  final List<List<double>> light;
  ({int x, int y}) downstairsLocation;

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
  }

  void computeFov(int originX, int originY, {int radius = 8}) {
    final fovMap = TcodMap.create(width: width, height: height);
    try {
      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          light[x][y] = 0;
          final tile = tiles[x][y];
          fovMap.setProperties(
            x,
            y,
            transparent: tile.transparent,
            walkable: tile.walkable,
          );
        }
      }

      final visibleFov = fovMap.computeVisibleFov(
        originX,
        originY,
        maxRadius: radius,
      );

      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          final isVisible = visibleFov[x][y];
          visible[x][y] = isVisible;
          if (isVisible) {
            light[x][y] = _lightIntensity(
              originX: originX,
              originY: originY,
              x: x,
              y: y,
              radius: radius,
            );
            explored[x][y] = true;
          }
        }
      }
    } finally {
      fovMap.dispose();
    }
  }

  List<List<TcodConsoleTile>> get renderedTiles {
    return List.generate(
      width,
      (x) => List.generate(height, (y) {
        if (visible[x][y]) {
          return _lerpTile(tiles[x][y].dark, tiles[x][y].light, light[x][y]);
        }
        if (explored[x][y]) {
          return tiles[x][y].dark;
        }
        return tile_types.shroud;
      }),
    );
  }

  void render(TcodConsole console) {
    // Visible tiles are blended by light intensity, explored tiles use the
    // dark layer, and unexplored tiles are hidden by the shroud.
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
}

double _lightIntensity({
  required int originX,
  required int originY,
  required int x,
  required int y,
  required int radius,
}) {
  if (x == originX && y == originY) {
    return 1;
  }
  if (radius <= 0) {
    return 0;
  }

  final dx = x - originX;
  final dy = y - originY;
  final distance = math.sqrt(dx * dx + dy * dy);
  return (1 - distance / radius).clamp(0, 1).toDouble();
}

TcodConsoleTile _lerpTile(
  TcodConsoleTile dark,
  TcodConsoleTile light,
  double amount,
) {
  return light.copyWith(
    foreground: _lerpColor(dark.foreground, light.foreground, amount),
    background: _lerpColor(dark.background, light.background, amount),
  );
}

TcodColor _lerpColor(TcodColor dark, TcodColor light, double amount) {
  final clamped = amount.clamp(0, 1);
  return TcodColor(
    r: (dark.r + (light.r - dark.r) * clamped).round(),
    g: (dark.g + (light.g - dark.g) * clamped).round(),
    b: (dark.b + (light.b - dark.b) * clamped).round(),
  );
}

final class GameWorld {
  GameWorld({
    required this.engine,
    required this.mapWidth,
    required this.mapHeight,
    required this.maxRooms,
    required this.roomMinSize,
    required this.roomMaxSize,
    this.currentFloor = 0,
  });

  final Engine engine;
  final int mapWidth;
  final int mapHeight;
  final int maxRooms;
  final int roomMinSize;
  final int roomMaxSize;
  int currentFloor;

  void generateFloor() {
    currentFloor += 1;
    engine.gameMap = procgen.generateDungeon(
      maxRooms: maxRooms,
      roomMinSize: roomMinSize,
      roomMaxSize: roomMaxSize,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      engine: engine,
      rng: engine.rng,
    );
  }
}
