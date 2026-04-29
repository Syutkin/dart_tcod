import 'package:dart_tcod/dart_tcod.dart';

import 'color.dart' as color;
import 'engine.dart';
import 'entity_factories.dart' as entity_factories;
import 'game_map.dart';

const int mapWidth = 80;
const int mapHeight = 43;
const int roomMaxSize = 10;
const int roomMinSize = 6;
const int maxRooms = 30;

Engine newGame(TcodRandom rng) {
  final player = entity_factories.player.copy();
  final engine = Engine(player: player, rng: rng);

  engine.gameWorld = GameWorld(
    engine: engine,
    maxRooms: maxRooms,
    roomMinSize: roomMinSize,
    roomMaxSize: roomMaxSize,
    mapWidth: mapWidth,
    mapHeight: mapHeight,
  );
  engine.gameWorld.generateFloor();
  engine.updateFov();
  engine.messageLog.addMessage(
    'Hello and welcome, adventurer, to yet another dungeon!',
    foreground: color.welcomeText,
  );

  final dagger = entity_factories.dagger.copy();
  final leatherArmor = entity_factories.leatherArmor.copy();
  dagger.parent = player.inventory;
  leatherArmor.parent = player.inventory;

  player.inventory.items.add(dagger);
  player.equipment.toggleEquip(dagger, addMessage: false);

  player.inventory.items.add(leatherArmor);
  player.equipment.toggleEquip(leatherArmor, addMessage: false);

  return engine;
}
