import 'engine.dart';
import 'entity.dart';

abstract base class Action {
  const Action(this.entity);

  final Entity entity;

  Engine get engine => entity.gameMap.engine;

  void perform();
}

final class ExitGame implements Exception {
  const ExitGame();
}

final class EscapeAction extends Action {
  const EscapeAction(super.entity);

  @override
  void perform() {
    throw const ExitGame();
  }
}

abstract base class ActionWithDirection extends Action {
  const ActionWithDirection(super.entity, this.dx, this.dy);

  final int dx;
  final int dy;

  ({int x, int y}) get destination => (x: entity.x + dx, y: entity.y + dy);

  Entity? get blockingEntity {
    final (:x, :y) = destination;
    return engine.gameMap.getBlockingEntityAtLocation(x, y);
  }
}

final class MeleeAction extends ActionWithDirection {
  const MeleeAction(super.entity, super.dx, super.dy);

  @override
  void perform() {
    final target = blockingEntity;
    if (target == null) {
      return;
    }

    print('You kick the ${target.name}, much to its annoyance!');
  }
}

final class MovementAction extends ActionWithDirection {
  const MovementAction(super.entity, super.dx, super.dy);

  @override
  void perform() {
    final (:x, :y) = destination;

    if (!engine.gameMap.inBounds(x, y)) {
      return;
    }
    if (!engine.gameMap.tiles[x][y].walkable) {
      return;
    }
    if (blockingEntity != null) {
      return;
    }

    entity.move(dx: dx, dy: dy);
  }
}

final class BumpAction extends ActionWithDirection {
  const BumpAction(super.entity, super.dx, super.dy);

  @override
  void perform() {
    if (blockingEntity != null) {
      return MeleeAction(entity, dx, dy).perform();
    }

    return MovementAction(entity, dx, dy).perform();
  }
}
