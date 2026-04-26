import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';

final player = Entity(
  char: '@',
  color: const TcodColor(r: 255, g: 255, b: 255),
  name: 'Player',
  blocksMovement: true,
);

final orc = Entity(
  char: 'o',
  color: const TcodColor(r: 63, g: 127, b: 63),
  name: 'Orc',
  blocksMovement: true,
);

final troll = Entity(
  char: 'T',
  color: const TcodColor(r: 0, g: 127, b: 0),
  name: 'Troll',
  blocksMovement: true,
);
