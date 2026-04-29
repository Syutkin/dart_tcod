import 'package:dart_tcod/dart_tcod.dart';

import 'components/ai.dart';
import 'components/fighter.dart';
import 'entity.dart';

final player = Actor(
  ai: HostileEnemy(),
  fighter: Fighter(hp: 30, defense: 2, power: 5),
  char: '@',
  color: const TcodColor(r: 255, g: 255, b: 255),
  name: 'Player',
);

final orc = Actor(
  ai: HostileEnemy(),
  fighter: Fighter(hp: 10, defense: 0, power: 3),
  char: 'o',
  color: const TcodColor(r: 63, g: 127, b: 63),
  name: 'Orc',
);

final troll = Actor(
  ai: HostileEnemy(),
  fighter: Fighter(hp: 16, defense: 1, power: 4),
  char: 'T',
  color: const TcodColor(r: 0, g: 127, b: 0),
  name: 'Troll',
);
