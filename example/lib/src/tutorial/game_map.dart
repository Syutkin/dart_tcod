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
       light = List.generate(width, (_) => List.filled(height, _noLight)),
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
  final List<List<TcodColor>> light;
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

  Iterable<LightEmitter> get lightEmitters sync* {
    for (final entity in entities) {
      if (entity is LightEmitter) {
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

  void computeFov(
    int originX,
    int originY, {
    int radius = 8,
    Iterable<LightSource> lights = const [],
  }) {
    final fovMap = TcodMap.create(width: width, height: height);
    try {
      final red = List.generate(width, (_) => List.filled(height, 0.0));
      final green = List.generate(width, (_) => List.filled(height, 0.0));
      final blue = List.generate(width, (_) => List.filled(height, 0.0));

      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          light[x][y] = _noLight;
          final tile = tiles[x][y];
          fovMap.setProperties(
            x,
            y,
            transparent: tile.transparent,
            walkable: tile.walkable,
          );
        }
      }

      fovMap.computeFov(originX, originY, maxRadius: radius);
      final visibleFov = List.generate(
        width,
        (x) => List.generate(height, (y) => fovMap.isInFov(x, y)),
      );

      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          visible[x][y] = false;
        }
      }

      for (final source in lights) {
        // Ignore lights hidden from the player, otherwise a torch behind a
        // wall can make the far side of that wall visible.
        // TODO: Improve this so lights do not abruptly disappear when the
        // source leaves the player's FOV.
        if (!visibleFov[source.x][source.y]) {
          continue;
        }

        fovMap.computeFov(source.x, source.y, maxRadius: source.radius);

        for (var x = 0; x < width; x++) {
          for (var y = 0; y < height; y++) {
            if (!fovMap.isInFov(x, y)) {
              continue;
            }

            final amount =
                _lightIntensity(
                  originX: source.x,
                  originY: source.y,
                  x: x,
                  y: y,
                  radius: source.radius,
                ) *
                source.intensity;
            red[x][y] += source.color.r / 255 * amount;
            green[x][y] += source.color.g / 255 * amount;
            blue[x][y] += source.color.b / 255 * amount;
          }
        }
      }

      for (var x = 0; x < width; x++) {
        for (var y = 0; y < height; y++) {
          final tileLight = TcodColor(
            r: (red[x][y] * 255).round().clamp(0, 255),
            g: (green[x][y] * 255).round().clamp(0, 255),
            b: (blue[x][y] * 255).round().clamp(0, 255),
          );
          light[x][y] = tileLight;

          final isVisible = visibleFov[x][y] && _isLit(tileLight);
          visible[x][y] = isVisible;
          if (isVisible) {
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
          return _applyLight(tiles[x][y].tile, _visibleLightAt(x, y));
        }
        if (explored[x][y]) {
          return _applyLight(tiles[x][y].tile, _memoryLight);
        }
        return tile_types.shroud;
      }),
    );
  }

  void render(TcodConsole console) {
    // Visible tiles are shaded by light intensity, explored tiles use a dim
    // memory layer, and unexplored tiles are hidden by the shroud.
    console.tilesRgb.fillRect(0, 0, width, height, renderedTiles);
    final entitiesSortedForRendering = entities.toList()
      ..sort((a, b) => a.renderOrder.index.compareTo(b.renderOrder.index));

    for (final entity in entitiesSortedForRendering) {
      if (visible[entity.x][entity.y]) {
        console.print(
          entity.x,
          entity.y,
          entity.char,
          foreground: _multiplyColor(
            entity.color,
            _visibleLightAt(entity.x, entity.y),
          ),
        );
      }
    }
  }

  TcodColor _visibleLightAt(int x, int y) {
    return _maxColor(light[x][y], _visibleAmbientLight);
  }
}

final class LightSource {
  const LightSource({
    required this.x,
    required this.y,
    required this.radius,
    required this.intensity,
    required this.color,
  });

  final int x;
  final int y;
  final int radius;
  final double intensity;
  final TcodColor color;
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

const _noLight = TcodColor(r: 0, g: 0, b: 0);
const _memoryLight = TcodColor(r: 36, g: 36, b: 36);
const _visibleAmbientLight = TcodColor(r: 72, g: 72, b: 72);

TcodConsoleTile _applyLight(TcodConsoleTile tile, TcodColor light) {
  return tile.copyWith(
    foreground: _multiplyColor(tile.foreground, light),
    background: _multiplyColor(tile.background, light),
  );
}

TcodColor _multiplyColor(TcodColor color, TcodColor light) {
  return TcodColor(
    r: (color.r * light.r / 255).round().clamp(0, 255),
    g: (color.g * light.g / 255).round().clamp(0, 255),
    b: (color.b * light.b / 255).round().clamp(0, 255),
  );
}

bool _isLit(TcodColor light) {
  return light.r > 0 || light.g > 0 || light.b > 0;
}

TcodColor _maxColor(TcodColor a, TcodColor b) {
  return TcodColor(
    r: math.max(a.r, b.r),
    g: math.max(a.g, b.g),
    b: math.max(a.b, b.b),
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
    engine.gameMap = procgen.generateDungeonRandom(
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
