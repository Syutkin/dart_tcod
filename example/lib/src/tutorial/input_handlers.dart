import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';
import 'engine.dart';

final class EventHandler {
  const EventHandler(this.engine);

  final Engine engine;

  void handleEvent(TcodContextEvent event) {
    handleEvents([event]);
  }

  void handleEvents(Iterable<TcodContextEvent> events) {
    for (final event in events) {
      final action = dispatch(event);
      if (action == null) {
        continue;
      }

      action.perform();
      engine.handleEnemyTurns();
      engine.updateFov();
    }
  }

  Action? dispatch(TcodContextEvent event) {
    final player = engine.player;

    return switch (event) {
      TcodQuitEvent() => EscapeAction(player),
      TcodKeyboardEvent(isDown: true, scancodeValue: final scancode) =>
        switch (scancode) {
          TcodScancode.up || TcodScancode.w => BumpAction(player, 0, -1),
          TcodScancode.down || TcodScancode.s => BumpAction(player, 0, 1),
          TcodScancode.left || TcodScancode.a => BumpAction(player, -1, 0),
          TcodScancode.right || TcodScancode.d => BumpAction(player, 1, 0),
          TcodScancode.escape => EscapeAction(player),
          _ => null,
        },
      _ => null,
    };
  }
}
