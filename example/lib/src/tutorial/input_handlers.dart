import 'package:dart_tcod/dart_tcod.dart';

import 'actions.dart';

final class EventHandler {
  const EventHandler();

  Action? dispatch(TcodContextEvent event) {
    return switch (event) {
      TcodQuitEvent() => const EscapeAction(),
      TcodKeyboardEvent(isDown: true, scancodeValue: final scancode) =>
        switch (scancode) {
          TcodScancode.up || TcodScancode.w => const BumpAction(0, -1),
          TcodScancode.down || TcodScancode.s => const BumpAction(0, 1),
          TcodScancode.left || TcodScancode.a => const BumpAction(-1, 0),
          TcodScancode.right || TcodScancode.d => const BumpAction(1, 0),
          TcodScancode.escape => const EscapeAction(),
          _ => null,
        },
      _ => null,
    };
  }
}
