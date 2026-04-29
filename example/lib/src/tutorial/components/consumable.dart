import '../actions.dart' as actions;
import '../color.dart' as color;
import '../entity.dart';
import '../exceptions.dart';
import 'base_component.dart';
import 'inventory.dart';

abstract base class Consumable extends BaseComponent {
  Item get item => parent as Item;

  actions.Action? getAction(Actor consumer) {
    return actions.ItemAction(consumer, item);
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
