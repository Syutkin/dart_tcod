import 'engine.dart';
import 'entity.dart';
import 'color.dart' as color;

abstract base class Action {
  const Action(this.entity);

  final Actor entity;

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

final class WaitAction extends Action {
  const WaitAction(super.entity);

  @override
  void perform() {}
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

  Actor? get targetActor {
    final (:x, :y) = destination;
    return engine.gameMap.getActorAtLocation(x, y);
  }
}

final class MeleeAction extends ActionWithDirection {
  const MeleeAction(super.entity, super.dx, super.dy);

  @override
  void perform() {
    final target = targetActor;
    if (target == null) {
      return;
    }

    final damage = entity.fighter.power - target.fighter.defense;
    final attackDescription = '${entity.name} attacks ${target.name}';
    final attackColor = entity == engine.player
        ? color.playerAtk
        : color.enemyAtk;

    if (damage > 0) {
      engine.messageLog.addMessage(
        '$attackDescription for $damage hit points.',
        foreground: attackColor,
      );
      target.fighter.hp -= damage;
    } else {
      engine.messageLog.addMessage(
        '$attackDescription but does no damage.',
        foreground: attackColor,
      );
    }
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
    if (targetActor != null) {
      return MeleeAction(entity, dx, dy).perform();
    }

    return MovementAction(entity, dx, dy).perform();
  }
}
