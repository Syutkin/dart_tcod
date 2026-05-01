import 'dart:math' as math;

import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/consumable.dart';
import 'components/equipment.dart';
import 'components/equippable.dart';
import 'components/fighter.dart';
import 'components/inventory.dart';
import 'components/level.dart';
import 'entity.dart';

final player = Actor(
  aiFactory: HostileEnemy.new,
  equipment: Equipment(),
  fighter: Fighter(hp: 30, baseDefense: 1, basePower: 2),
  inventory: Inventory(capacity: 26),
  level: Level(levelUpBase: 200),
  char: '@',
  color: const TcodColor(r: 255, g: 255, b: 255),
  name: 'Player',
);

final orc = Actor(
  aiFactory: HostileEnemy.new,
  equipment: Equipment(),
  fighter: Fighter(hp: 10, baseDefense: 0, basePower: 3),
  inventory: Inventory(capacity: 0),
  level: Level(xpGiven: 35),
  char: 'o',
  color: const TcodColor(r: 63, g: 127, b: 63),
  name: 'Orc',
);

final troll = Actor(
  aiFactory: HostileEnemy.new,
  equipment: Equipment(),
  fighter: Fighter(hp: 16, baseDefense: 1, basePower: 4),
  inventory: Inventory(capacity: 0),
  level: Level(xpGiven: 100),
  char: 'T',
  color: const TcodColor(r: 0, g: 127, b: 0),
  name: 'Troll',
);

final healthPotion = Item(
  consumable: HealingConsumable(amount: 4),
  char: '!',
  color: const TcodColor(r: 127, g: 0, b: 255),
  name: 'Health Potion',
);

final lightningScroll = Item(
  consumable: LightningDamageConsumable(damage: 20, maximumRange: 5),
  char: '~',
  color: const TcodColor(r: 255, g: 255, b: 0),
  name: 'Lightning Scroll',
);

final confusionScroll = Item(
  consumable: ConfusionConsumable(numberOfTurns: 10),
  char: '~',
  color: const TcodColor(r: 207, g: 63, b: 255),
  name: 'Confusion Scroll',
);

final fireballScroll = Item(
  consumable: FireballDamageConsumable(damage: 12, radius: 3),
  char: '~',
  color: const TcodColor(r: 255, g: 0, b: 0),
  name: 'Fireball Scroll',
);

final dagger = Item(
  equippable: Dagger(),
  char: '/',
  color: const TcodColor(r: 0, g: 191, b: 255),
  name: 'Dagger',
);

final sword = Item(
  equippable: Sword(),
  char: '/',
  color: const TcodColor(r: 0, g: 191, b: 255),
  name: 'Sword',
);

final leatherArmor = Item(
  equippable: LeatherArmor(),
  char: '[',
  color: const TcodColor(r: 139, g: 69, b: 19),
  name: 'Leather Armor',
);

final chainMail = Item(
  equippable: ChainMail(),
  char: '[',
  color: const TcodColor(r: 139, g: 69, b: 19),
  name: 'Chain Mail',
);

final torch = LightEmitter(
  radius: 7,
  intensity: 0.85,
  lightColor: const TcodColor(r: 255, g: 140, b: 45),
  char: '*',
  color: const TcodColor(r: 255, g: 191, b: 63),
  name: 'Torch',
);

final magicTorch = LightEmitter(
  radius: 7,
  intensity: 0.6,
  lightColor: const TcodColor(r: 180, g: 80, b: 255),
  char: '*',
  color: const TcodColor(r: 180, g: 80, b: 255),
  name: 'Magic Torch',
);

LightEmitter createMagicTorch(TcodRandom rng) {
  final lightColor = _randomMagicTorchLightColor(rng);

  return LightEmitter(
    radius: magicTorch.radius,
    intensity: rng.nextDouble(0.4, 0.75),
    lightColor: lightColor,
    char: magicTorch.char,
    color: lightColor,
    name: magicTorch.name,
  );
}

TcodColor _randomMagicTorchLightColor(TcodRandom rng) {
  final red = rng.nextInt(0, 255);
  final blue = rng.nextInt(0, 255);
  final dominantRed = rng.nextInt(180, 255);
  final dominantBlue = rng.nextInt(180, 255);

  return switch (rng.nextInt(0, 2)) {
    0 => TcodColor(
      r: dominantRed,
      g: rng.nextInt(35, 95),
      b: rng.nextInt(60, 170),
    ),
    1 => TcodColor(
      r: rng.nextInt(60, 170),
      g: rng.nextInt(35, 105),
      b: dominantBlue,
    ),
    _ => TcodColor(
      r: math.max(red, 140),
      g: rng.nextInt(30, 90),
      b: math.max(blue, 140),
    ),
  };
}
