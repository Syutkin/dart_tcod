import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'game_map.dart';
import 'input_handlers.dart';

final class Engine {
  Engine({required this.player}) {
    eventHandler = EventHandler(this);
  }

  late final EventHandler eventHandler;
  late GameMap gameMap;
  final Entity player;

  void handleEnemyTurns() {
    for (final entity in gameMap.entities.difference({player})) {
      print('The ${entity.name} wonders when it will get to take a real turn.');
    }
  }

  void updateFov() {
    gameMap.computeFov(player.x, player.y, radius: 8);
  }

  void render(TcodConsole console, TcodContext context) {
    gameMap.render(console);
    context.present(console);
    console.clear();
  }
}
