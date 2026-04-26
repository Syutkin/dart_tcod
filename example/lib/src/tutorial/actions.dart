import 'engine.dart';
import 'entity.dart';

abstract interface class Action {
  void perform(Engine engine, Entity entity);
}

final class ExitGame implements Exception {
  const ExitGame();
}

final class EscapeAction implements Action {
  const EscapeAction();

  @override
  void perform(Engine engine, Entity entity) {
    throw const ExitGame();
  }
}

abstract base class ActionWithDirection implements Action {
  const ActionWithDirection(this.dx, this.dy);

  final int dx;
  final int dy;
}

final class MeleeAction extends ActionWithDirection {
  const MeleeAction(super.dx, super.dy);

  @override
  void perform(Engine engine, Entity entity) {
    final destinationX = entity.x + dx;
    final destinationY = entity.y + dy;
    final target = engine.gameMap.getBlockingEntityAtLocation(
      destinationX,
      destinationY,
    );
    if (target == null) {
      return;
    }

    print('You kick the ${target.name}, much to its annoyance!');
  }
}

final class MovementAction extends ActionWithDirection {
  const MovementAction(super.dx, super.dy);

  @override
  void perform(Engine engine, Entity entity) {
    final destinationX = entity.x + dx;
    final destinationY = entity.y + dy;

    if (!engine.gameMap.inBounds(destinationX, destinationY)) {
      return;
    }
    if (!engine.gameMap.tiles[destinationX][destinationY].walkable) {
      return;
    }
    if (engine.gameMap.getBlockingEntityAtLocation(
          destinationX,
          destinationY,
        ) !=
        null) {
      return;
    }

    entity.move(dx: dx, dy: dy);
  }
}

final class BumpAction extends ActionWithDirection {
  const BumpAction(super.dx, super.dy);

  @override
  void perform(Engine engine, Entity entity) {
    final destinationX = entity.x + dx;
    final destinationY = entity.y + dy;

    if (engine.gameMap.getBlockingEntityAtLocation(
          destinationX,
          destinationY,
        ) !=
        null) {
      return MeleeAction(dx, dy).perform(engine, entity);
    }

    return MovementAction(dx, dy).perform(engine, entity);
  }
}
