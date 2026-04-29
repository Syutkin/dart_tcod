import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'exceptions.dart';
import 'game_map.dart';
import 'input_handlers.dart';
import 'message_log.dart';
import 'render_functions.dart';

final class Engine {
  Engine({required this.player, required this.rng}) {
    eventHandler = MainGameEventHandler(this);
  }

  late EventHandler eventHandler;
  late GameMap gameMap;
  final MessageLog messageLog = MessageLog();
  ({int x, int y}) mouseLocation = (x: 0, y: 0);
  final Actor player;
  final TcodRandom rng;

  void handleEnemyTurns() {
    for (final entity in Set<Actor>.of(gameMap.actors).difference({player})) {
      try {
        entity.ai?.perform();
      } on Impossible {
        // Ignore impossible action exceptions from AI.
      }
    }
  }

  void switchToGameOver() {
    eventHandler = GameOverEventHandler(this);
  }

  void updateFov() {
    gameMap.computeFov(player.x, player.y, radius: 8);
  }

  void render(TcodConsole console) {
    gameMap.render(console);
    messageLog.render(console, x: 21, y: 45, width: 40, height: 5);
    renderBar(
      console,
      currentValue: player.fighter.hp,
      maximumValue: player.fighter.maxHp,
      totalWidth: 20,
    );
    renderNamesAtMouseLocation(console, x: 21, y: 44, engine: this);
  }
}
