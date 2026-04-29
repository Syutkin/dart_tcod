import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/consumable.dart';
import 'components/fighter.dart';
import 'components/inventory.dart';
import 'components/level.dart';
import 'entity.dart';

final player = Actor(
  aiFactory: HostileEnemy.new,
  fighter: Fighter(hp: 30, defense: 2, power: 5),
  inventory: Inventory(capacity: 26),
  level: Level(levelUpBase: 200),
  char: '@',
  color: const TcodColor(r: 255, g: 255, b: 255),
  name: 'Player',
);

final orc = Actor(
  aiFactory: HostileEnemy.new,
  fighter: Fighter(hp: 10, defense: 0, power: 3),
  inventory: Inventory(capacity: 0),
  level: Level(xpGiven: 35),
  char: 'o',
  color: const TcodColor(r: 63, g: 127, b: 63),
  name: 'Orc',
);

final troll = Actor(
  aiFactory: HostileEnemy.new,
  fighter: Fighter(hp: 16, defense: 1, power: 4),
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
