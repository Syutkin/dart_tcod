import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'game_map.dart';
import 'input_handlers.dart';

final class Engine {
  Engine({required this.player}) {
    eventHandler = MainGameEventHandler(this);
  }

  late EventHandler eventHandler;
  late GameMap gameMap;
  final Actor player;

  void handleEnemyTurns() {
    for (final entity in Set<Actor>.of(gameMap.actors).difference({player})) {
      entity.ai?.perform();
    }
  }

  void switchToGameOver() {
    eventHandler = GameOverEventHandler(this);
  }

  void updateFov() {
    gameMap.computeFov(player.x, player.y, radius: 8);
  }

  void render(TcodConsole console, TcodContext context) {
    gameMap.render(console);
    console.print(1, 47, 'HP: ${player.fighter.hp}/${player.fighter.maxHp}');
    context.present(console);
    console.clear();
  }
}
