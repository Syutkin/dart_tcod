import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';
import 'color.dart' as color;
import 'engine.dart';
import 'entity.dart';
import 'exceptions.dart';
import 'message_log.dart';
import 'savegame.dart';
import 'setup_game.dart' as setup_game;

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

const tilePixelWidth = 10;
const tilePixelHeight = 10;

const modifierKeys = <TcodScancode>{
  TcodScancode.lShift,
  TcodScancode.rShift,
  TcodScancode.lCtrl,
  TcodScancode.rCtrl,
  TcodScancode.lAlt,
  TcodScancode.rAlt,
};

sealed class ActionOrHandler {
  const ActionOrHandler();
}

final class ActionResult extends ActionOrHandler {
  const ActionResult(this.action);

  final Action action;
}

final class HandlerResult extends ActionOrHandler {
  const HandlerResult(this.handler);

  final BaseEventHandler handler;
}

abstract base class BaseEventHandler {
  const BaseEventHandler();

  BaseEventHandler handleEvent(TcodContextEvent event) {
    final state = dispatch(event);
    if (state is HandlerResult) {
      return state.handler;
    }
    if (state is ActionResult) {
      throw StateError('$runtimeType can not handle actions.');
    }
    return this;
  }

  ActionOrHandler? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const ExitGame();
    }
    return null;
  }

  void onRender(TcodConsole console);
}

final class MainMenu extends BaseEventHandler {
  const MainMenu({required this.backgroundImage, required this.rng});

  final TcodImage backgroundImage;
  final TcodRandom rng;

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    if (event is! TcodKeyboardEvent || !event.isDown) {
      return null;
    }

    return switch (event.scancodeValue) {
      TcodScancode.n => HandlerResult(
        MainGameEventHandler(setup_game.newGame(rng)),
      ),
      TcodScancode.c => _continueGame(),
      TcodScancode.q || TcodScancode.escape => throw const ExitGame(),
      _ => null,
    };
  }

  ActionOrHandler _continueGame() {
    try {
      return HandlerResult(MainGameEventHandler(loadGame(rng)));
    } catch (error) {
      return HandlerResult(PopupMessage(this, 'Failed to load save:\n$error'));
    }
  }

  @override
  void onRender(TcodConsole console) {
    backgroundImage.blitRect(
      console,
      x: 0,
      y: 0,
      width: console.width,
      height: console.height,
    );

    console.print(
      console.width ~/ 2,
      console.height ~/ 2 - 4,
      'TOMBS OF THE ANCIENT KINGS',
      foreground: color.menuTitle,
      alignment: TcodTextAlignment.center,
    );
    console.print(
      console.width ~/ 2,
      console.height - 2,
      'By (Your name here)',
      foreground: color.menuTitle,
      alignment: TcodTextAlignment.center,
    );

    const menuWidth = 24;
    final menuX = console.width ~/ 2 - menuWidth ~/ 2;
    final menuY = console.height ~/ 2 - 2;
    console.print(
      menuX,
      menuY,
      '[N] Play a new game',
      foreground: color.menuText,
    );
    console.print(
      menuX,
      menuY + 1,
      '[C] Continue last game',
      foreground: color.menuText,
    );
    console.print(menuX, menuY + 2, '[Q] Quit', foreground: color.menuText);
  }
}

final class PopupMessage extends BaseEventHandler {
  const PopupMessage(this.previousHandler, this.text);

  final BaseEventHandler previousHandler;
  final String text;

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }
    if (event is TcodKeyboardEvent && event.isDown) {
      return HandlerResult(previousHandler);
    }
    if (event is TcodMouseButtonEvent && event.isDown) {
      return HandlerResult(previousHandler);
    }
    return null;
  }

  @override
  void onRender(TcodConsole console) {
    previousHandler.onRender(console);

    const width = 60;
    final lines = MessageLog.wrap(text, width - 4).toList();
    final height = (lines.length + 4).clamp(5, console.height);
    final x = (console.width - width) ~/ 2;
    final y = (console.height - height) ~/ 2;

    console.drawFrame(
      x,
      y,
      width,
      height,
      foreground: color.white,
      background: color.black,
    );
    for (var i = 0; i < lines.length && i < height - 2; i++) {
      console.print(x + 2, y + 2 + i, lines[i], foreground: color.menuText);
    }
  }
}

abstract base class EventHandler extends BaseEventHandler {
  const EventHandler(this.engine);

  final Engine engine;

  @override
  BaseEventHandler handleEvent(TcodContextEvent event) {
    updateMouseLocation(event);
    final state = dispatch(event);
    if (state is HandlerResult) {
      return state.handler;
    }
    if (state is ActionResult && handleAction(state.action)) {
      if (!engine.player.isAlive) {
        return GameOverEventHandler(engine);
      }
      if (engine.player.level.requiresLevelUp) {
        return LevelUpEventHandler(engine);
      }
      return MainGameEventHandler(engine);
    }
    return this;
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

  @override
  void onRender(TcodConsole console) {
    engine.render(console);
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
  ActionOrHandler? dispatch(TcodContextEvent event) {
    final player = engine.player;
    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    return switch (event) {
      TcodKeyboardEvent(isDown: true) => _dispatchKeydown(player, event),
      _ => null,
    };
  }

  ActionOrHandler? _dispatchKeydown(Actor player, TcodKeyboardEvent event) {
    final scancode = event.scancodeValue;
    if (scancode == null) {
      return null;
    }

    if (scancode == TcodScancode.escape) {
      throw const ExitGame();
    }
    if (scancode == TcodScancode.period && event.hasShift) {
      return ActionResult(TakeStairsAction(player));
    }
    if (scancode == TcodScancode.v) {
      return HandlerResult(HistoryViewer(engine));
    }
    if (scancode == TcodScancode.slash) {
      return HandlerResult(LookHandler(engine));
    }
    if (scancode == TcodScancode.g) {
      return ActionResult(PickupAction(player));
    }
    if (scancode == TcodScancode.i) {
      return HandlerResult(InventoryActivateHandler(engine));
    }
    if (scancode == TcodScancode.d) {
      return HandlerResult(InventoryDropHandler(engine));
    }
    if (scancode == TcodScancode.c) {
      return HandlerResult(CharacterScreenEventHandler(engine));
    }
    final move = moveKeys[scancode];
    if (move != null) {
      return ActionResult(BumpAction(player, move.dx, move.dy));
    }
    if (waitKeys.contains(scancode)) {
      return ActionResult(WaitAction(player));
    }

    return null;
  }
}

final class GameOverEventHandler extends EventHandler {
  const GameOverEventHandler(super.engine);

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const QuitWithoutSaving();
    }

    final baseAction = super.dispatch(event);
    if (baseAction != null) {
      return baseAction;
    }

    return switch (event) {
      TcodKeyboardEvent(isDown: true, scancodeValue: TcodScancode.escape) =>
        throw const QuitWithoutSaving(),
      _ => null,
    };
  }
}

base class AskUserEventHandler extends EventHandler {
  const AskUserEventHandler(super.engine);

  @override
  BaseEventHandler handleEvent(TcodContextEvent event) {
    updateMouseLocation(event);
    final state = dispatch(event);
    if (state is HandlerResult) {
      return state.handler;
    }
    if (state is ActionResult && handleAction(state.action)) {
      if (!engine.player.isAlive) {
        return GameOverEventHandler(engine);
      }
      if (engine.player.level.requiresLevelUp) {
        return LevelUpEventHandler(engine);
      }
      return MainGameEventHandler(engine);
    }
    return this;
  }

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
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

  ActionOrHandler? _dispatchKeydown(TcodScancode? scancode) {
    if (scancode != null && modifierKeys.contains(scancode)) {
      return null;
    }

    return onExit();
  }

  ActionOrHandler? onExit() {
    return HandlerResult(MainGameEventHandler(engine));
  }
}

final class LevelUpEventHandler extends AskUserEventHandler {
  const LevelUpEventHandler(super.engine);

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final x = engine.player.x <= 30 ? 40 : 0;
    const y = 0;
    const width = 35;
    const height = 8;

    console.drawFrame(
      x,
      y,
      width,
      height,
      title: 'Level Up',
      foreground: color.white,
      background: color.black,
    );
    console.print(x + 1, y + 1, 'Congratulations! You level up!');
    console.print(x + 1, y + 2, 'Select an attribute to increase.');
    console.print(x + 1, y + 4, 'a) Constitution (+20 HP)');
    console.print(x + 1, y + 5, 'b) Strength (+1 attack)');
    console.print(x + 1, y + 6, 'c) Agility (+1 defense)');
  }

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
    if (event is TcodQuitEvent) {
      throw const ExitGame();
    }
    if (event is TcodMouseButtonEvent && event.isDown) {
      return null;
    }
    if (event is! TcodKeyboardEvent || !event.isDown) {
      return null;
    }

    final choice = switch (event.scancodeValue) {
      TcodScancode.a => LevelUpChoice.constitution,
      TcodScancode.b => LevelUpChoice.strength,
      TcodScancode.c => LevelUpChoice.agility,
      _ => null,
    };
    if (choice == null) {
      engine.messageLog.addMessage('Invalid entry.', foreground: color.invalid);
      return null;
    }

    LevelUpAction(engine.player, choice).perform();
    if (engine.player.level.requiresLevelUp) {
      return HandlerResult(LevelUpEventHandler(engine));
    }
    return onExit();
  }
}

final class CharacterScreenEventHandler extends AskUserEventHandler {
  const CharacterScreenEventHandler(super.engine);

  @override
  void onRender(TcodConsole console) {
    super.onRender(console);

    final player = engine.player;
    final x = player.x <= 30 ? 40 : 0;
    const y = 0;
    const width = 30;
    const height = 10;

    console.drawFrame(
      x,
      y,
      width,
      height,
      title: 'Character Information',
      foreground: color.white,
      background: color.black,
    );
    console.print(x + 1, y + 1, 'Level: ${player.level.currentLevel}');
    console.print(x + 1, y + 2, 'XP: ${player.level.currentXp}');
    console.print(
      x + 1,
      y + 3,
      'XP for next Level: ${player.level.experienceToNextLevel}',
    );
    console.print(x + 1, y + 5, 'Attack: ${player.fighter.power}');
    console.print(x + 1, y + 6, 'Defense: ${player.fighter.defense}');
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
        final isEquipped = engine.player.equipment.itemIsEquipped(item);
        final itemString = isEquipped
            ? '($itemKey) ${item.name} (E)'
            : '($itemKey) ${item.name}';
        console.print(x + 1, y + i + 1, itemString);
      }
    } else {
      console.print(x + 1, y + 1, '(Empty)');
    }
  }

  @override
  ActionOrHandler? dispatch(TcodContextEvent event) {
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

  ActionOrHandler? onItemSelected(Item item);
}

final class InventoryActivateHandler extends InventoryEventHandler {
  const InventoryActivateHandler(super.engine);

  @override
  String get title => 'Select an item to use';

  @override
  ActionOrHandler? onItemSelected(Item item) {
    final consumable = item.consumable;
    if (consumable != null) {
      return consumable.getAction(engine.player);
    }
    if (item.equippable != null) {
      return ActionResult(EquipAction(engine.player, item));
    }
    return null;
  }
}

final class InventoryDropHandler extends InventoryEventHandler {
  const InventoryDropHandler(super.engine);

  @override
  String get title => 'Select an item to drop';

  @override
  ActionOrHandler? onItemSelected(Item item) {
    return ActionResult(DropItem(engine.player, item));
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
  ActionOrHandler? dispatch(TcodContextEvent event) {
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

  ActionOrHandler? onIndexSelected(({int x, int y}) xy) {
    return null;
  }
}

final class LookHandler extends SelectIndexHandler {
  LookHandler(super.engine);

  @override
  ActionOrHandler? onIndexSelected(({int x, int y}) xy) {
    return onExit();
  }
}

final class SingleRangedAttackHandler extends SelectIndexHandler {
  SingleRangedAttackHandler(super.engine, {required this.callback});

  final ActionOrHandler? Function(({int x, int y}) xy) callback;

  @override
  ActionOrHandler? onIndexSelected(({int x, int y}) xy) {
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
  final ActionOrHandler? Function(({int x, int y}) xy) callback;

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
  ActionOrHandler? onIndexSelected(({int x, int y}) xy) {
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
  ActionOrHandler? dispatch(TcodContextEvent event) {
    if (event is! TcodKeyboardEvent || !event.isDown) {
      return super.dispatch(event);
    }

    final scancode = event.scancodeValue;
    if (scancode == null || logLength == 0) {
      return HandlerResult(MainGameEventHandler(engine));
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
      return HandlerResult(MainGameEventHandler(engine));
    }

    return null;
  }
}
