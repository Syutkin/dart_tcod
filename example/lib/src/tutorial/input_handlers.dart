import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';
import 'engine.dart';
import 'entity.dart';
import 'message_log.dart';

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

const cursorYKeys = <TcodScancode, int>{
  TcodScancode.up: -1,
  TcodScancode.down: 1,
  TcodScancode.pageUp: -10,
  TcodScancode.pageDown: 10,
};

const tilePixelWidth = 8;
const tilePixelHeight = 8;

abstract base class EventHandler {
  const EventHandler(this.engine);

  final Engine engine;

  void handleEvent(TcodContextEvent event) {
    handleEvents([event]);
  }

  void handleEvents(Iterable<TcodContextEvent> events) {
    for (final event in events) {
      updateMouseLocation(event);
      handleAction(dispatch(event));
    }
  }

  void handleAction(Action? action) {
    action?.perform();
  }

  void onRender(TcodConsole console) {
    engine.render(console);
  }

  Action? dispatch(TcodContextEvent event) {
    return switch (event) {
      TcodQuitEvent() => EscapeAction(engine.player),
      _ => null,
    };
  }

  void updateMouseLocation(TcodContextEvent event) {
    if (event is! TcodMouseMotionEvent) {
      return;
    }

    final tileX = event.x ~/ tilePixelWidth;
    final tileY = event.y ~/ tilePixelHeight;
    if (engine.gameMap.inBounds(tileX, tileY)) {
      engine.mouseLocation = (x: tileX, y: tileY);
    }
  }
}

final class MainGameEventHandler extends EventHandler {
  const MainGameEventHandler(super.engine);

  @override
  void handleAction(Action? action) {
    if (action == null) {
      return;
    }

    action.perform();
    engine.handleEnemyTurns();
    engine.updateFov();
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
    if (scancode == TcodScancode.v) {
      engine.eventHandler = HistoryViewer(engine);
      return null;
    }

    return null;
  }
}

final class GameOverEventHandler extends EventHandler {
  const GameOverEventHandler(super.engine);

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

final class HistoryViewer extends EventHandler {
  HistoryViewer(super.engine)
    : logLength = engine.messageLog.messages.length,
      cursor = engine.messageLog.messages.length - 1;

  final int logLength;
  int cursor;

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final width = console.width - 6;
    final height = console.height - 6;

    console.drawFrame(3, 3, width, height, title: 'Message history');

    final visibleMessages = cursor < 0
        ? engine.messageLog.messages.take(0)
        : engine.messageLog.messages.take(cursor + 1);
    MessageLog.renderMessages(
      console,
      x: 4,
      y: 4,
      width: width - 2,
      height: height - 2,
      messages: visibleMessages,
    );
  }

  @override
  Action? dispatch(TcodContextEvent event) {
    if (event is! TcodKeyboardEvent || !event.isDown) {
      return super.dispatch(event);
    }

    final scancode = event.scancodeValue;
    if (scancode == null || logLength == 0) {
      engine.eventHandler = MainGameEventHandler(engine);
      return null;
    }

    final adjust = cursorYKeys[scancode];
    if (adjust != null) {
      if (adjust < 0 && cursor == 0) {
        cursor = logLength - 1;
      } else if (adjust > 0 && cursor == logLength - 1) {
        cursor = 0;
      } else {
        cursor = (cursor + adjust).clamp(0, logLength - 1);
      }
    } else if (scancode == TcodScancode.home) {
      cursor = 0;
    } else if (scancode == TcodScancode.end) {
      cursor = logLength - 1;
    } else {
      engine.eventHandler = MainGameEventHandler(engine);
    }

    return null;
  }
}
