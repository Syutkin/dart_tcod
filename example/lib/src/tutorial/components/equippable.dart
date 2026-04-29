import '../equipment_types.dart';
import 'base_component.dart';

abstract base class Equippable extends BaseComponent {
  Equippable({
    required this.equipmentType,
    this.powerBonus = 0,
    this.defenseBonus = 0,
  });

  final EquipmentType equipmentType;
  final int powerBonus;
  final int defenseBonus;

  Equippable copy();
}

final class Dagger extends Equippable {
  Dagger() : super(equipmentType: EquipmentType.weapon, powerBonus: 2);

  @override
  Dagger copy() => Dagger();
}

final class Sword extends Equippable {
  Sword() : super(equipmentType: EquipmentType.weapon, powerBonus: 4);

  @override
  Sword copy() => Sword();
}

final class LeatherArmor extends Equippable {
  LeatherArmor() : super(equipmentType: EquipmentType.armor, defenseBonus: 1);

  @override
  LeatherArmor copy() => LeatherArmor();
}

final class ChainMail extends Equippable {
  ChainMail() : super(equipmentType: EquipmentType.armor, defenseBonus: 3);

  @override
  ChainMail copy() => ChainMail();
}
