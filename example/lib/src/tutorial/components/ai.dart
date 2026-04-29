import 'dart:math' as math;

import 'package:dart_tcod/dart_tcod.dart';

import '../actions.dart';
import 'base_component.dart';

abstract base class BaseAI extends BaseComponent {
  void perform();

  List<({int x, int y})> getPathTo(int destinationX, int destinationY) {
    final gameMap = entity.gameMap;
    final pathMap = TcodMap.create(
      width: gameMap.width,
      height: gameMap.height,
    );
    TcodPath? path;

    try {
      pathMap.clear(transparent: false, walkable: false);
      for (var x = 0; x < gameMap.width; x++) {
        for (var y = 0; y < gameMap.height; y++) {
          pathMap.setProperties(
            x,
            y,
            transparent: gameMap.tiles[x][y].transparent,
            walkable: gameMap.tiles[x][y].walkable,
          );
        }
      }

      for (final other in gameMap.entities) {
        if (!other.blocksMovement || identical(other, entity)) {
          continue;
        }
        if (other.x == destinationX && other.y == destinationY) {
          continue;
        }
        pathMap.setProperties(
          other.x,
          other.y,
          transparent: gameMap.tiles[other.x][other.y].transparent,
          walkable: false,
        );
      }

      path = TcodPath.createFromMap(pathMap, diagonalCost: 1.5);
      if (!path.compute(entity.x, entity.y, destinationX, destinationY)) {
        return const [];
      }

      final points = <({int x, int y})>[];
      while (!path.isEmpty) {
        final point = path.walk();
        if (point == null) {
          break;
        }
        points.add(point);
      }

      return points;
    } finally {
      path?.dispose();
      pathMap.dispose();
    }
  }

  BaseAI copy();
}

final class HostileEnemy extends BaseAI {
  @override
  void perform() {
    final target = engine.player;
    final dx = target.x - entity.x;
    final dy = target.y - entity.y;
    final distance = math.max(dx.abs(), dy.abs());

    if (engine.gameMap.visible[entity.x][entity.y]) {
      if (distance <= 1) {
        return MeleeAction(entity, dx, dy).perform();
      }

      final path = getPathTo(target.x, target.y);
      if (path.isNotEmpty) {
        final destination = path.first;
        return MovementAction(
          entity,
          destination.x - entity.x,
          destination.y - entity.y,
        ).perform();
      }
    }

    return WaitAction(entity).perform();
  }

  @override
  HostileEnemy copy() {
    return HostileEnemy();
  }
}
