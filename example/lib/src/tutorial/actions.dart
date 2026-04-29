import 'color.dart' as color;
import 'engine.dart';
import 'entity.dart';
import 'exceptions.dart';

abstract base class Action {
  const Action(this.entity);

  final Actor entity;

  Engine get engine => entity.gameMap.engine;

  void perform();
}

final class ExitGame implements Exception {
  const ExitGame();
}

final class WaitAction extends Action {
  const WaitAction(super.entity);

  @override
  void perform() {}
}

final class TakeStairsAction extends Action {
  const TakeStairsAction(super.entity);

  @override
  void perform() {
    if ((x: entity.x, y: entity.y) != engine.gameMap.downstairsLocation) {
      throw const Impossible('There are no stairs here.');
    }

    engine.gameWorld.generateFloor();
    entity.fighter.heal(entity.fighter.maxHp ~/ 2);
    engine.messageLog.addMessage(
      'You descend the staircase.',
      foreground: color.descend,
    );
  }
}

enum LevelUpChoice { constitution, strength, agility }

final class LevelUpAction extends Action {
  const LevelUpAction(super.entity, this.choice);

  final LevelUpChoice choice;

  @override
  void perform() {
    switch (choice) {
      case LevelUpChoice.constitution:
        entity.level.increaseMaxHp();
      case LevelUpChoice.strength:
        entity.level.increasePower();
      case LevelUpChoice.agility:
        entity.level.increaseDefense();
    }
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
      throw const Impossible('Nothing to attack.');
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
      target.fighter.takeDamage(damage);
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
      throw const Impossible('That way is blocked.');
    }
    if (!engine.gameMap.tiles[x][y].walkable) {
      throw const Impossible('That way is blocked.');
    }
    if (blockingEntity != null) {
      throw const Impossible('That way is blocked.');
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

final class PickupAction extends Action {
  const PickupAction(super.entity);

  @override
  void perform() {
    final actorLocationX = entity.x;
    final actorLocationY = entity.y;
    final inventory = entity.inventory;

    for (final item in engine.gameMap.items) {
      if (actorLocationX != item.x || actorLocationY != item.y) {
        continue;
      }
      if (inventory.items.length >= inventory.capacity) {
        throw const Impossible('Your inventory is full.');
      }

      engine.gameMap.entities.remove(item);
      item.parent = inventory;
      inventory.items.add(item);
      engine.messageLog.addMessage('You picked up the ${item.name}!');
      return;
    }

    throw const Impossible('There is nothing here to pick up.');
  }
}

final class ItemAction extends Action {
  ItemAction(super.entity, this.item, {({int x, int y})? targetLocation})
    : targetLocation = targetLocation ?? (x: entity.x, y: entity.y);

  final Item item;
  final ({int x, int y}) targetLocation;

  Actor? get targetActor {
    final (:x, :y) = targetLocation;
    return engine.gameMap.getActorAtLocation(x, y);
  }

  @override
  void perform() {
    item.consumable?.activate(this);
  }
}

final class DropItem extends ItemAction {
  DropItem(super.entity, super.item);

  @override
  void perform() {
    if (entity.equipment.itemIsEquipped(item)) {
      entity.equipment.toggleEquip(item);
    }
    entity.inventory.drop(item);
  }
}

final class EquipAction extends Action {
  const EquipAction(super.entity, this.item);

  final Item item;

  @override
  void perform() {
    entity.equipment.toggleEquip(item);
  }
}
