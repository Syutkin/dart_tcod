import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';
import 'engine.dart';
import 'entity.dart';

const moveKeys = <TcodScancode, ({int dx, int dy})>{
  // Arrow keys.
  TcodScancode.up: (dx: 0, dy: -1),
  TcodScancode.down: (dx: 0, dy: 1),
  TcodScancode.left: (dx: -1, dy: 0),
  TcodScancode.right: (dx: 1, dy: 0),
  TcodScancode.home: (dx: -1, dy: -1),
  TcodScancode.end: (dx: -1, dy: 1),
  TcodScancode.pageUp: (dx: 1, dy: -1),
  TcodScancode.pageDown: (dx: 1, dy: 1),

  // Numpad keys.
  TcodScancode.keypad1: (dx: -1, dy: 1),
  TcodScancode.keypad2: (dx: 0, dy: 1),
  TcodScancode.keypad3: (dx: 1, dy: 1),
  TcodScancode.keypad4: (dx: -1, dy: 0),
  TcodScancode.keypad6: (dx: 1, dy: 0),
  TcodScancode.keypad7: (dx: -1, dy: -1),
  TcodScancode.keypad8: (dx: 0, dy: -1),
  TcodScancode.keypad9: (dx: 1, dy: -1),

  // Vi keys.
  TcodScancode.h: (dx: -1, dy: 0),
  TcodScancode.j: (dx: 0, dy: 1),
  TcodScancode.k: (dx: 0, dy: -1),
  TcodScancode.l: (dx: 1, dy: 0),
  TcodScancode.y: (dx: -1, dy: -1),
  TcodScancode.u: (dx: 1, dy: -1),
  TcodScancode.b: (dx: -1, dy: 1),
  TcodScancode.n: (dx: 1, dy: 1),

  // Preserve the tutorial example's earlier WASD controls.
  TcodScancode.w: (dx: 0, dy: -1),
  TcodScancode.a: (dx: -1, dy: 0),
  TcodScancode.s: (dx: 0, dy: 1),
  TcodScancode.d: (dx: 1, dy: 0),
};

const waitKeys = <TcodScancode>{
  TcodScancode.period,
  TcodScancode.keypad5,
  TcodScancode.clear,
};

abstract base class EventHandler {
  const EventHandler(this.engine);

  final Engine engine;

  void handleEvent(TcodContextEvent event) {
    handleEvents([event]);
  }

  void handleEvents(Iterable<TcodContextEvent> events);

  Action? dispatch(TcodContextEvent event) {
    return switch (event) {
      TcodQuitEvent() => EscapeAction(engine.player),
      _ => null,
    };
  }
}

final class MainGameEventHandler extends EventHandler {
  const MainGameEventHandler(super.engine);

  @override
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

  @override
  Action? dispatch(TcodContextEvent event) {
    final player = engine.player;
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    return switch (event) {
      TcodKeyboardEvent(isDown: true, scancodeValue: final scancode) =>
        _dispatchKeydown(player, scancode),
      _ => null,
    };
  }

  Action? _dispatchKeydown(Actor player, TcodScancode? scancode) {
    if (scancode == null) {
      return null;
    }

    final move = moveKeys[scancode];
    if (move != null) {
      return BumpAction(player, move.dx, move.dy);
    }
    if (waitKeys.contains(scancode)) {
      return WaitAction(player);
    }
    if (scancode == TcodScancode.escape) {
      return EscapeAction(player);
    }

    return null;
  }
}

final class GameOverEventHandler extends EventHandler {
  const GameOverEventHandler(super.engine);

  @override
  void handleEvents(Iterable<TcodContextEvent> events) {
    for (final event in events) {
      final action = dispatch(event);
      action?.perform();
    }
  }

  @override
  Action? dispatch(TcodContextEvent event) {
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    return switch (event) {
      TcodKeyboardEvent(isDown: true, scancodeValue: TcodScancode.escape) =>
        EscapeAction(engine.player),
      _ => null,
    };
  }
}
