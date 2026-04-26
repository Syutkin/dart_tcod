import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'game_map.dart';
import 'input_handlers.dart';

final class Engine {
  Engine({
    required this.eventHandler,
    required this.gameMap,
    required this.player,
  }) {
    updateFov();
  }

  final EventHandler eventHandler;
  final GameMap gameMap;
  final Entity player;

  void handleEnemyTurns() {
    for (final entity in gameMap.entities.difference({player})) {
      print('The ${entity.name} wonders when it will get to take a real turn.');
    }
  }

  void handleEvents(Iterable<TcodContextEvent> events) {
    for (final event in events) {
      final action = eventHandler.dispatch(event);
      if (action == null) {
        continue;
      }

      action.perform(this, player);
      handleEnemyTurns();
      updateFov();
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
