import 'dart:math' as math;

import 'package:dart_tcod/dart_tcod.dart';

import '../actions.dart';
import '../color.dart' as color;

abstract base class BaseAI extends Action {
  const BaseAI(super.entity);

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
}

final class HostileEnemy extends BaseAI {
  const HostileEnemy(super.entity);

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
}

final class ConfusedEnemy extends BaseAI {
  ConfusedEnemy(
    super.entity, {
    required this.previousAi,
    required this.turnsRemaining,
  });

  final BaseAI previousAi;
  int turnsRemaining;

  @override
  void perform() {
    if (turnsRemaining <= 0) {
      engine.messageLog.addMessage(
        'The ${entity.name} is no longer confused.',
        foreground: color.statusEffectApplied,
      );
      entity.ai = previousAi;
      return;
    }

    final dx = engine.rng.nextInt(-1, 1);
    final dy = engine.rng.nextInt(-1, 1);
    turnsRemaining -= 1;

    if (dx != 0 || dy != 0) {
      return BumpAction(entity, dx, dy).perform();
    }

    return WaitAction(entity).perform();
  }
}
