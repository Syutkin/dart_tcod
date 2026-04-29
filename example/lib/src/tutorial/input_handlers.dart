import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';
import 'color.dart' as color;
import 'engine.dart';
import 'entity.dart';
import 'exceptions.dart';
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

const confirmKeys = <TcodScancode>{
  TcodScancode.returnKey,
  TcodScancode.keypadEnter,
};

const cursorYKeys = <TcodScancode, int>{
  TcodScancode.up: -1,
  TcodScancode.down: 1,
  TcodScancode.pageUp: -10,
  TcodScancode.pageDown: 10,
};

const tilePixelWidth = 8;
const tilePixelHeight = 8;

const modifierKeys = <TcodScancode>{
  TcodScancode.lShift,
  TcodScancode.rShift,
  TcodScancode.lCtrl,
  TcodScancode.rCtrl,
  TcodScancode.lAlt,
  TcodScancode.rAlt,
};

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

  bool handleAction(Action? action) {
    if (action == null) {
      return false;
    }

    try {
      action.perform();
    } on Impossible catch (error) {
      engine.messageLog.addMessage(error.message, foreground: color.impossible);
      return false;
    }

    engine.handleEnemyTurns();
    engine.updateFov();
    return true;
  }

  void onRender(TcodConsole console) {
    engine.render(console);
  }

  Action? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const ExitGame();
    }
    return null;
  }

  void updateMouseLocation(TcodContextEvent event) {
    final tileLocation = eventTileLocation(event);
    if (tileLocation != null) {
      engine.mouseLocation = tileLocation;
    }
  }

  ({int x, int y})? eventTileLocation(TcodContextEvent event) {
    final ({double x, double y})? pixelLocation = switch (event) {
      TcodMouseMotionEvent(x: final x, y: final y) => (x: x, y: y),
      TcodMouseButtonEvent(x: final x, y: final y) => (x: x, y: y),
      _ => null,
    };
    if (pixelLocation == null) {
      return null;
    }

    final tileX = pixelLocation.x ~/ tilePixelWidth;
    final tileY = pixelLocation.y ~/ tilePixelHeight;
    if (!engine.gameMap.inBounds(tileX, tileY)) {
      return null;
    }

    return (x: tileX, y: tileY);
  }
}

final class MainGameEventHandler extends EventHandler {
  const MainGameEventHandler(super.engine);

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

    if (scancode == TcodScancode.escape) {
      throw const ExitGame();
    }
    if (scancode == TcodScancode.v) {
      engine.eventHandler = HistoryViewer(engine);
      return null;
    }
    if (scancode == TcodScancode.slash) {
      engine.eventHandler = LookHandler(engine);
      return null;
    }
    if (scancode == TcodScancode.g) {
      return PickupAction(player);
    }
    if (scancode == TcodScancode.i) {
      engine.eventHandler = InventoryActivateHandler(engine);
      return null;
    }
    if (scancode == TcodScancode.d) {
      engine.eventHandler = InventoryDropHandler(engine);
      return null;
    }
    final move = moveKeys[scancode];
    if (move != null) {
      return BumpAction(player, move.dx, move.dy);
    }
    if (waitKeys.contains(scancode)) {
      return WaitAction(player);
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
        throw const ExitGame(),
      _ => null,
    };
  }
}

base class AskUserEventHandler extends EventHandler {
  const AskUserEventHandler(super.engine);

  @override
  bool handleAction(Action? action) {
    if (super.handleAction(action)) {
      if (engine.player.isAlive) {
        engine.eventHandler = MainGameEventHandler(engine);
      }
      return true;
    }
    return false;
  }

  @override
  Action? dispatch(TcodContextEvent event) {
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    return switch (event) {
      TcodKeyboardEvent(isDown: true, scancodeValue: final scancode) =>
        _dispatchKeydown(scancode),
      TcodMouseButtonEvent(isDown: true) => onExit(),
      _ => null,
    };
  }

  Action? _dispatchKeydown(TcodScancode? scancode) {
    if (scancode != null && modifierKeys.contains(scancode)) {
      return null;
    }

    return onExit();
  }

  Action? onExit() {
    engine.eventHandler = MainGameEventHandler(engine);
    return null;
  }
}

abstract base class InventoryEventHandler extends AskUserEventHandler {
  const InventoryEventHandler(super.engine);

  String get title;

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final numberOfItemsInInventory = engine.player.inventory.items.length;
    final height = (numberOfItemsInInventory + 2).clamp(3, console.height);
    final x = engine.player.x <= 30 ? 40 : 0;
    const y = 0;
    final width = title.length + 4;

    console.drawFrame(
      x,
      y,
      width,
      height,
      title: title,
      foreground: color.white,
      background: color.black,
    );

    if (numberOfItemsInInventory > 0) {
      for (var i = 0; i < numberOfItemsInInventory; i++) {
        final item = engine.player.inventory.items[i];
        final itemKey = String.fromCharCode('a'.codeUnitAt(0) + i);
        console.print(x + 1, y + i + 1, '($itemKey) ${item.name}');
      }
    } else {
      console.print(x + 1, y + 1, '(Empty)');
    }
  }

  @override
  Action? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const ExitGame();
    }

    if (event is TcodMouseButtonEvent && event.isDown) {
      return onExit();
    }

    if (event is! TcodKeyboardEvent || !event.isDown) {
      return null;
    }
    final scancode = event.scancodeValue;
    final index = inventoryIndex(scancode);
    if (index != null) {
      try {
        final selectedItem = engine.player.inventory.items[index];
        return onItemSelected(selectedItem);
      } on RangeError {
        engine.messageLog.addMessage(
          'Invalid entry.',
          foreground: color.invalid,
        );
        return null;
      }
    }

    if (scancode != null && modifierKeys.contains(scancode)) {
      return null;
    }
    return onExit();
  }

  int? inventoryIndex(TcodScancode? scancode) {
    if (scancode == null) {
      return null;
    }

    final index = scancode.value - TcodScancode.a.value;
    if (0 <= index && index <= 25) {
      return index;
    }
    return null;
  }

  Action? onItemSelected(Item item);
}

final class InventoryActivateHandler extends InventoryEventHandler {
  const InventoryActivateHandler(super.engine);

  @override
  String get title => 'Select an item to use';

  @override
  Action? onItemSelected(Item item) {
    return item.consumable.getAction(engine.player);
  }
}

final class InventoryDropHandler extends InventoryEventHandler {
  const InventoryDropHandler(super.engine);

  @override
  String get title => 'Select an item to drop';

  @override
  Action? onItemSelected(Item item) {
    return DropItem(engine.player, item);
  }
}

base class SelectIndexHandler extends AskUserEventHandler {
  SelectIndexHandler(super.engine)
    : cursorLocation = (x: engine.player.x, y: engine.player.y);

  ({int x, int y}) cursorLocation;

  @override
  void updateMouseLocation(TcodContextEvent event) {
    final tileLocation = eventTileLocation(event);
    if (tileLocation == null) {
      return;
    }

    engine.mouseLocation = tileLocation;
    cursorLocation = tileLocation;
  }

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final (:x, :y) = cursorLocation;
    if (!engine.gameMap.inBounds(x, y)) {
      return;
    }

    final tile = console.tilesRgb[x][y];
    console.tilesRgb[x][y] = tile.copyWith(
      foreground: color.black,
      background: color.white,
    );
  }

  @override
  Action? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const ExitGame();
    }

    if (event is TcodMouseButtonEvent && event.isDown) {
      if (event.buttonValue == TcodMouseButton.left) {
        final tileLocation = eventTileLocation(event);
        if (tileLocation != null) {
          cursorLocation = tileLocation;
          return onIndexSelected(tileLocation);
        }
      }
      return onExit();
    }

    if (event is! TcodKeyboardEvent || !event.isDown) {
      return null;
    }

    final scancode = event.scancodeValue;
    if (scancode == null) {
      return null;
    }
    if (modifierKeys.contains(scancode)) {
      return null;
    }
    if (confirmKeys.contains(scancode)) {
      return onIndexSelected(cursorLocation);
    }

    final move = moveKeys[scancode];
    if (move != null) {
      var modifier = 1;
      if (event.hasShift) {
        modifier *= 5;
      }
      if (event.hasCtrl) {
        modifier *= 10;
      }
      if (event.hasAlt) {
        modifier *= 20;
      }

      final maxX = engine.gameMap.width - 1;
      final maxY = engine.gameMap.height - 1;
      cursorLocation = (
        x: (cursorLocation.x + move.dx * modifier).clamp(0, maxX),
        y: (cursorLocation.y + move.dy * modifier).clamp(0, maxY),
      );
      return null;
    }

    return onExit();
  }

  Action? onIndexSelected(({int x, int y}) xy) {
    return null;
  }
}

final class LookHandler extends SelectIndexHandler {
  LookHandler(super.engine);

  @override
  Action? onIndexSelected(({int x, int y}) xy) {
    return onExit();
  }
}

final class SingleRangedAttackHandler extends SelectIndexHandler {
  SingleRangedAttackHandler(super.engine, {required this.callback});

  final Action? Function(({int x, int y}) xy) callback;

  @override
  Action? onIndexSelected(({int x, int y}) xy) {
    return callback(xy);
  }
}

final class AreaRangedAttackHandler extends SelectIndexHandler {
  AreaRangedAttackHandler(
    super.engine, {
    required this.radius,
    required this.callback,
  });

  final int radius;
  final Action? Function(({int x, int y}) xy) callback;

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final (:x, :y) = cursorLocation;
    final left = (x - radius - 1).clamp(0, console.width - 1);
    final top = (y - radius - 1).clamp(0, console.height - 1);
    final right = (x + radius + 2).clamp(0, console.width);
    final bottom = (y + radius + 2).clamp(0, console.height);
    final width = right - left;
    final height = bottom - top;

    if (width > 0 && height > 0) {
      console.drawFrame(
        left,
        top,
        width,
        height,
        foreground: color.red,
        clear: false,
      );
    }
  }

  @override
  Action? onIndexSelected(({int x, int y}) xy) {
    return callback(xy);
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
