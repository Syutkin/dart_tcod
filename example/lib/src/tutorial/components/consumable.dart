import '../actions.dart' as actions;
import '../color.dart' as color;
import '../entity.dart';
import '../exceptions.dart';
import '../input_handlers.dart';
import 'ai.dart';
import 'base_component.dart';
import 'inventory.dart';

abstract base class Consumable extends BaseComponent {
  Item get item => parent as Item;

  ActionOrHandler? getAction(Actor consumer) {
    return ActionResult(actions.ItemAction(consumer, item));
  }

  void activate(actions.ItemAction action);

  void consume() {
    final parent = item.parent;
    if (parent is Inventory) {
      parent.items.remove(item);
    }
  }

  Consumable copy();
}

final class HealingConsumable extends Consumable {
  HealingConsumable({required this.amount});

  final int amount;

  @override
  void activate(actions.ItemAction action) {
    final consumer = action.entity;
    final amountRecovered = consumer.fighter.heal(amount);

    if (amountRecovered > 0) {
      engine.messageLog.addMessage(
        'You consume the ${item.name}, and recover $amountRecovered HP!',
        foreground: color.healthRecovered,
      );
      consume();
    } else {
      throw const Impossible('Your health is already full.');
    }
  }

  @override
  HealingConsumable copy() {
    return HealingConsumable(amount: amount);
  }
}

final class LightningDamageConsumable extends Consumable {
  LightningDamageConsumable({required this.damage, required this.maximumRange});

  final int damage;
  final int maximumRange;

  @override
  void activate(actions.ItemAction action) {
    Actor? target;
    var closestDistance = maximumRange + 1.0;

    for (final actor in engine.gameMap.actors) {
      if (actor == action.entity || !engine.gameMap.visible[actor.x][actor.y]) {
        continue;
      }

      final distance = action.entity.distance(actor.x, actor.y);
      if (distance < closestDistance) {
        target = actor;
        closestDistance = distance;
      }
    }

    if (target == null) {
      throw const Impossible('No enemy is close enough to strike.');
    }

    engine.messageLog.addMessage(
      'A lightning bolt strikes the ${target.name} with a loud thunder, for $damage damage!',
      foreground: color.playerAtk,
    );
    target.fighter.takeDamage(damage);
    consume();
  }

  @override
  LightningDamageConsumable copy() {
    return LightningDamageConsumable(
      damage: damage,
      maximumRange: maximumRange,
    );
  }
}

final class ConfusionConsumable extends Consumable {
  ConfusionConsumable({required this.numberOfTurns});

  final int numberOfTurns;

  @override
  ActionOrHandler? getAction(Actor consumer) {
    engine.messageLog.addMessage(
      'Select a target location.',
      foreground: color.needsTarget,
    );
    return HandlerResult(
      SingleRangedAttackHandler(
        engine,
        callback: (targetLocation) => ActionResult(
          actions.ItemAction(consumer, item, targetLocation: targetLocation),
        ),
      ),
    );
  }

  @override
  void activate(actions.ItemAction action) {
    final (:x, :y) = action.targetLocation;

    if (!engine.gameMap.visible[x][y]) {
      throw const Impossible('You cannot target an area that you cannot see.');
    }

    final target = action.targetActor;
    if (target == null) {
      throw const Impossible('You must select an enemy to target.');
    }
    if (target == action.entity) {
      throw const Impossible('You cannot confuse yourself!');
    }

    final previousAi = target.ai;
    if (previousAi == null) {
      throw const Impossible('You must select an enemy to target.');
    }

    engine.messageLog.addMessage(
      'The eyes of the ${target.name} look vacant, as it starts to stumble around!',
      foreground: color.statusEffectApplied,
    );
    target.ai = ConfusedEnemy(
      target,
      previousAi: previousAi,
      turnsRemaining: numberOfTurns,
    );
    consume();
  }

  @override
  ConfusionConsumable copy() {
    return ConfusionConsumable(numberOfTurns: numberOfTurns);
  }
}

final class FireballDamageConsumable extends Consumable {
  FireballDamageConsumable({required this.damage, required this.radius});

  final int damage;
  final int radius;

  @override
  ActionOrHandler? getAction(Actor consumer) {
    engine.messageLog.addMessage(
      'Select a target location.',
      foreground: color.needsTarget,
    );
    return HandlerResult(
      AreaRangedAttackHandler(
        engine,
        radius: radius,
        callback: (targetLocation) => ActionResult(
          actions.ItemAction(consumer, item, targetLocation: targetLocation),
        ),
      ),
    );
  }

  @override
  void activate(actions.ItemAction action) {
    final (:x, :y) = action.targetLocation;

    if (!engine.gameMap.visible[x][y]) {
      throw const Impossible('You cannot target an area that you cannot see.');
    }

    var targetsHit = false;
    for (final actor in engine.gameMap.actors) {
      if (actor.distance(x, y) > radius) {
        continue;
      }

      engine.messageLog.addMessage(
        'The ${actor.name} is engulfed in a fiery explosion, taking $damage damage!',
        foreground: color.playerAtk,
      );
      actor.fighter.takeDamage(damage);
      targetsHit = true;
    }

    if (!targetsHit) {
      throw const Impossible('There are no targets in the radius.');
    }

    consume();
  }

  @override
  FireballDamageConsumable copy() {
    return FireballDamageConsumable(damage: damage, radius: radius);
  }
}
