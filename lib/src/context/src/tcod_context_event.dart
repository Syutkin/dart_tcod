import 'tcod_context_input.dart';

/// Base type for context-driven SDL events exposed by the safe Dart API.
sealed class TcodContextEvent {
  const TcodContextEvent({required this.timestamp});

  final Duration timestamp;
}

/// Immutable quit event surfaced from the SDL event queue.
final class TcodQuitEvent extends TcodContextEvent {
  const TcodQuitEvent({required super.timestamp});

  @override
  bool operator ==(Object other) {
    return other is TcodQuitEvent && other.timestamp == timestamp;
  }

  @override
  int get hashCode => Object.hash(TcodQuitEvent, timestamp);

  @override
  String toString() => 'TcodQuitEvent(timestamp: $timestamp)';
}

/// Immutable keyboard event surfaced from the SDL event queue.
final class TcodKeyboardEvent extends TcodContextEvent {
  const TcodKeyboardEvent({
    required super.timestamp,
    required this.isDown,
    required this.isRepeat,
    required this.keycode,
    required this.scancode,
    required this.modifiers,
    required this.raw,
  });

  final bool isDown;
  final bool isRepeat;
  final int keycode;
  final int scancode;
  final int modifiers;
  final int raw;

  bool hasModifier(int modifierMask) => (modifiers & modifierMask) != 0;

  bool get hasShift => hasModifier(TcodKeyModifier.shift);

  bool get hasCtrl => hasModifier(TcodKeyModifier.ctrl);

  bool get hasAlt => hasModifier(TcodKeyModifier.alt);

  bool get hasGui => hasModifier(TcodKeyModifier.gui);

  TcodScancode? get scancodeValue => TcodScancode.fromValue(scancode);

  @override
  bool operator ==(Object other) {
    return other is TcodKeyboardEvent &&
        other.timestamp == timestamp &&
        other.isDown == isDown &&
        other.isRepeat == isRepeat &&
        other.keycode == keycode &&
        other.scancode == scancode &&
        other.modifiers == modifiers &&
        other.raw == raw;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    isDown,
    isRepeat,
    keycode,
    scancode,
    modifiers,
    raw,
  );

  @override
  String toString() {
    return 'TcodKeyboardEvent('
        'timestamp: $timestamp, '
        'isDown: $isDown, '
        'isRepeat: $isRepeat, '
        'keycode: $keycode, '
        'scancode: $scancode, '
        'modifiers: $modifiers, '
        'raw: $raw'
        ')';
  }
}

/// Immutable mouse motion event surfaced from the SDL event queue.
final class TcodMouseMotionEvent extends TcodContextEvent {
  const TcodMouseMotionEvent({
    required super.timestamp,
    required this.x,
    required this.y,
    required this.deltaX,
    required this.deltaY,
    required this.buttonMask,
  });

  final double x;
  final double y;
  final double deltaX;
  final double deltaY;
  final int buttonMask;

  bool hasButton(TcodMouseButton button) => (buttonMask & button.mask) != 0;

  bool get isLeftButtonDown => hasButton(TcodMouseButton.left);

  bool get isMiddleButtonDown => hasButton(TcodMouseButton.middle);

  bool get isRightButtonDown => hasButton(TcodMouseButton.right);

  @override
  bool operator ==(Object other) {
    return other is TcodMouseMotionEvent &&
        other.timestamp == timestamp &&
        other.x == x &&
        other.y == y &&
        other.deltaX == deltaX &&
        other.deltaY == deltaY &&
        other.buttonMask == buttonMask;
  }

  @override
  int get hashCode => Object.hash(timestamp, x, y, deltaX, deltaY, buttonMask);

  @override
  String toString() {
    return 'TcodMouseMotionEvent('
        'timestamp: $timestamp, '
        'x: $x, '
        'y: $y, '
        'deltaX: $deltaX, '
        'deltaY: $deltaY, '
        'buttonMask: $buttonMask'
        ')';
  }
}

/// Immutable mouse button event surfaced from the SDL event queue.
final class TcodMouseButtonEvent extends TcodContextEvent {
  const TcodMouseButtonEvent({
    required super.timestamp,
    required this.isDown,
    required this.button,
    required this.clicks,
    required this.x,
    required this.y,
  });

  final bool isDown;
  final int button;
  final int clicks;
  final double x;
  final double y;

  TcodMouseButton? get buttonValue => TcodMouseButton.fromValue(button);

  @override
  bool operator ==(Object other) {
    return other is TcodMouseButtonEvent &&
        other.timestamp == timestamp &&
        other.isDown == isDown &&
        other.button == button &&
        other.clicks == clicks &&
        other.x == x &&
        other.y == y;
  }

  @override
  int get hashCode => Object.hash(timestamp, isDown, button, clicks, x, y);

  @override
  String toString() {
    return 'TcodMouseButtonEvent('
        'timestamp: $timestamp, '
        'isDown: $isDown, '
        'button: $button, '
        'clicks: $clicks, '
        'x: $x, '
        'y: $y'
        ')';
  }
}

/// Immutable mouse wheel event surfaced from the SDL event queue.
final class TcodMouseWheelEvent extends TcodContextEvent {
  const TcodMouseWheelEvent({
    required super.timestamp,
    required this.deltaX,
    required this.deltaY,
    required this.mouseX,
    required this.mouseY,
    required this.integerDeltaX,
    required this.integerDeltaY,
    required this.isFlipped,
  });

  final double deltaX;
  final double deltaY;
  final double mouseX;
  final double mouseY;
  final int integerDeltaX;
  final int integerDeltaY;
  final bool isFlipped;

  @override
  bool operator ==(Object other) {
    return other is TcodMouseWheelEvent &&
        other.timestamp == timestamp &&
        other.deltaX == deltaX &&
        other.deltaY == deltaY &&
        other.mouseX == mouseX &&
        other.mouseY == mouseY &&
        other.integerDeltaX == integerDeltaX &&
        other.integerDeltaY == integerDeltaY &&
        other.isFlipped == isFlipped;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    deltaX,
    deltaY,
    mouseX,
    mouseY,
    integerDeltaX,
    integerDeltaY,
    isFlipped,
  );

  @override
  String toString() {
    return 'TcodMouseWheelEvent('
        'timestamp: $timestamp, '
        'deltaX: $deltaX, '
        'deltaY: $deltaY, '
        'mouseX: $mouseX, '
        'mouseY: $mouseY, '
        'integerDeltaX: $integerDeltaX, '
        'integerDeltaY: $integerDeltaY, '
        'isFlipped: $isFlipped'
        ')';
  }
}
