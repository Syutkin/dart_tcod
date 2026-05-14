import 'package:dart_tcod/dart_tcod.dart';

import 'entity.dart';
import 'exceptions.dart';
import 'game_map.dart';
import 'message_log.dart';
import 'render_functions.dart';

final class Engine {
  Engine({required this.player, required this.rng});

  late GameMap gameMap;
  late GameWorld gameWorld;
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

  void updateFov() {
    gameMap.computeFov(
      player.x,
      player.y,
      radius: 14,
      lights: [
        for (final emitter in gameMap.lightEmitters) emitter.lightSource,
        LightSource(
          x: player.x,
          y: player.y,
          radius: 8,
          intensity: 1,
          color: TcodColor(r: 255, g: 220, b: 160),
        ),
      ],
    );
  }

  void render(TcodConsole console) {
    final uiTop = console.height - 5;
    final namesY = uiTop - 1;
    gameMap.render(console);
    messageLog.render(
      console,
      x: 21,
      y: uiTop,
      width: console.width - 21,
      height: 5,
    );
    renderBar(
      console,
      currentValue: player.fighter.hp,
      maximumValue: player.fighter.maxHp,
      totalWidth: 20,
      y: uiTop,
    );
    renderDungeonLevel(
      console,
      dungeonLevel: gameWorld.currentFloor,
      location: (x: 0, y: uiTop + 2),
    );
    renderPlayerPortrait(console, x: 0, y: uiTop + 3);
    renderNamesAtMouseLocation(console, x: 21, y: namesY, engine: this);
  }
}
