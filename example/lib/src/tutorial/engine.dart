import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'game_map.dart';
import 'input_handlers.dart';

final class Engine {
  Engine({
    required this.entities,
    required this.eventHandler,
    required this.gameMap,
    required this.player,
  }) {
    updateFov();
  }

  final Set<Entity> entities;
  final EventHandler eventHandler;
  final GameMap gameMap;
  final Entity player;

  void handleEvents(Iterable<TcodContextEvent> events) {
    for (final event in events) {
      final action = eventHandler.dispatch(event);
      if (action == null) {
        continue;
      }

      action.perform(this, player);
      updateFov();
    }
  }

  void updateFov() {
    gameMap.computeFov(player.x, player.y, radius: 8);
  }

  void render(TcodConsole console, TcodContext context) {
    gameMap.render(console);
    for (final entity in entities) {
      if (gameMap.visible[entity.x][entity.y]) {
        console.print(
          entity.x,
          entity.y,
          entity.char,
          foreground: entity.color,
        );
      }
    }

    context.present(console);
    console.clear();
  }
}
