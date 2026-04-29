import '../entity.dart';
import '../equipment_types.dart';
import 'base_component.dart';

final class Equipment extends BaseComponent {
  Equipment({this.weapon, this.armor});

  Item? weapon;
  Item? armor;

  Actor get actor => parent as Actor;

  int get defenseBonus {
    var bonus = 0;
    bonus += weapon?.equippable?.defenseBonus ?? 0;
    bonus += armor?.equippable?.defenseBonus ?? 0;
    return bonus;
  }

  int get powerBonus {
    var bonus = 0;
    bonus += weapon?.equippable?.powerBonus ?? 0;
    bonus += armor?.equippable?.powerBonus ?? 0;
    return bonus;
  }

  bool itemIsEquipped(Item item) {
    return identical(weapon, item) || identical(armor, item);
  }

  void equipMessage(String itemName) {
    engine.messageLog.addMessage('You equip the $itemName.');
  }

  void unequipMessage(String itemName) {
    engine.messageLog.addMessage('You remove the $itemName.');
  }

  void equipToSlot(EquipmentType slot, Item item, {required bool addMessage}) {
    final currentItem = _itemForSlot(slot);
    if (currentItem != null) {
      unequipFromSlot(slot, addMessage: addMessage);
    }

    _setItemForSlot(slot, item);
    if (addMessage) {
      equipMessage(item.name);
    }
  }

  void unequipFromSlot(EquipmentType slot, {required bool addMessage}) {
    final currentItem = _itemForSlot(slot);
    if (currentItem != null && addMessage) {
      unequipMessage(currentItem.name);
    }

    _setItemForSlot(slot, null);
  }

  void toggleEquip(Item equippableItem, {bool addMessage = true}) {
    final equippable = equippableItem.equippable;
    if (equippable == null) {
      return;
    }

    final slot = equippable.equipmentType;
    if (identical(_itemForSlot(slot), equippableItem)) {
      unequipFromSlot(slot, addMessage: addMessage);
    } else {
      equipToSlot(slot, equippableItem, addMessage: addMessage);
    }
  }

  Item? _itemForSlot(EquipmentType slot) {
    return switch (slot) {
      EquipmentType.weapon => weapon,
      EquipmentType.armor => armor,
    };
  }

  void _setItemForSlot(EquipmentType slot, Item? item) {
    switch (slot) {
      case EquipmentType.weapon:
        weapon = item;
      case EquipmentType.armor:
        armor = item;
    }
  }

  Equipment copy() {
    return Equipment();
  }
}
