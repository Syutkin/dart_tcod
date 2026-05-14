import 'tcod_context_input.dart';

/// Base type for context-driven SDL events exposed by the safe Dart API.
sealed class TcodContextEvent {
  /// Create a context event with its SDL event [timestamp].
  const TcodContextEvent({required this.timestamp, int? timestampNs})
    : _timestampNs = timestampNs;

  final Duration timestamp;
  final int? _timestampNs;

  int get timestampNs => _timestampNs ?? timestamp.inMicroseconds * 1000;
}

/// Immutable quit event surfaced from the SDL event queue.
final class TcodQuitEvent extends TcodContextEvent {
  /// Create a quit event from the SDL event queue.
  const TcodQuitEvent({required super.timestamp, super.timestampNs});

  @override
  bool operator ==(Object other) {
    return other is TcodQuitEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs;
  }

  @override
  int get hashCode => Object.hash(TcodQuitEvent, timestamp, timestampNs);

  @override
  String toString() =>
      'TcodQuitEvent(timestamp: $timestamp, timestampNs: $timestampNs)';
}

/// Supported window event kinds surfaced by the safe context event API.
enum TcodWindowEventType {
  shown,
  hidden,
  exposed,
  moved,
  resized,
  minimized,
  maximized,
  restored,
  mouseEnter,
  mouseLeave,
  focusGained,
  focusLost,
  closeRequested,
}

/// Immutable window event surfaced from the SDL event queue.
final class TcodWindowEvent extends TcodContextEvent {
  /// Create a window event from the SDL event queue.
  const TcodWindowEvent({
    required super.timestamp,
    super.timestampNs,
    required this.kind,
    required this.type,
    required this.windowId,
    required this.data1,
    required this.data2,
  });

  final TcodWindowEventType kind;
  final int type;
  final int windowId;
  final int data1;
  final int data2;

  bool get isShown => kind == TcodWindowEventType.shown;
  bool get isHidden => kind == TcodWindowEventType.hidden;
  bool get isExposed => kind == TcodWindowEventType.exposed;
  bool get isMoved => kind == TcodWindowEventType.moved;
  bool get isResized => kind == TcodWindowEventType.resized;
  bool get isMinimized => kind == TcodWindowEventType.minimized;
  bool get isMaximized => kind == TcodWindowEventType.maximized;
  bool get isRestored => kind == TcodWindowEventType.restored;
  bool get isMouseEnter => kind == TcodWindowEventType.mouseEnter;
  bool get isMouseLeave => kind == TcodWindowEventType.mouseLeave;
  bool get isFocusGained => kind == TcodWindowEventType.focusGained;
  bool get isFocusLost => kind == TcodWindowEventType.focusLost;
  bool get isCloseRequested => kind == TcodWindowEventType.closeRequested;

  @override
  bool operator ==(Object other) {
    return other is TcodWindowEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.kind == kind &&
        other.type == type &&
        other.windowId == windowId &&
        other.data1 == data1 &&
        other.data2 == data2;
  }

  @override
  int get hashCode =>
      Object.hash(timestamp, timestampNs, kind, type, windowId, data1, data2);

  @override
  String toString() {
    return 'TcodWindowEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'kind: $kind, '
        'type: $type, '
        'windowId: $windowId, '
        'data1: $data1, '
        'data2: $data2'
        ')';
  }
}

/// Immutable keyboard event surfaced from the SDL event queue.
final class TcodKeyboardEvent extends TcodContextEvent {
  /// Create a keyboard event from the SDL event queue.
  const TcodKeyboardEvent({
    required super.timestamp,
    super.timestampNs,
    this.windowId = 0,
    this.which = 0,
    required this.isDown,
    required this.isRepeat,
    required this.keycode,
    required this.scancode,
    required this.modifiers,
    required this.raw,
  });

  final int windowId;
  final int which;
  final bool isDown;
  final bool isRepeat;
  final int keycode;
  final int scancode;
  final int modifiers;
  final int raw;

  /// Return `true` if [modifierMask] is present in this event.
  bool hasModifier(int modifierMask) => (modifiers & modifierMask) != 0;

  /// Return `true` if either Shift modifier bit is set.
  bool get hasShift => hasModifier(TcodKeyModifier.shift);

  /// Return `true` if either Control modifier bit is set.
  bool get hasCtrl => hasModifier(TcodKeyModifier.ctrl);

  /// Return `true` if either Alt modifier bit is set.
  bool get hasAlt => hasModifier(TcodKeyModifier.alt);

  /// Return `true` if either GUI modifier bit is set.
  bool get hasGui => hasModifier(TcodKeyModifier.gui);

  /// Resolve [scancode] to a known [TcodScancode] value when available.
  TcodScancode? get scancodeValue => TcodScancode.fromValue(scancode);

  @override
  bool operator ==(Object other) {
    return other is TcodKeyboardEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.which == which &&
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
    timestampNs,
    windowId,
    which,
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
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'which: $which, '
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
  /// Create a mouse motion event from the SDL event queue.
  const TcodMouseMotionEvent({
    required super.timestamp,
    super.timestampNs,
    this.windowId = 0,
    this.which = 0,
    required this.x,
    required this.y,
    required this.deltaX,
    required this.deltaY,
    required this.buttonMask,
  });

  final int windowId;
  final int which;
  final double x;
  final double y;
  final double deltaX;
  final double deltaY;
  final int buttonMask;

  /// Return `true` if [button] was held during this motion event.
  bool hasButton(TcodMouseButton button) => (buttonMask & button.mask) != 0;

  /// Return `true` if the left mouse button was held during this motion event.
  bool get isLeftButtonDown => hasButton(TcodMouseButton.left);

  /// Return `true` if the middle mouse button was held during this motion event.
  bool get isMiddleButtonDown => hasButton(TcodMouseButton.middle);

  /// Return `true` if the right mouse button was held during this motion event.
  bool get isRightButtonDown => hasButton(TcodMouseButton.right);

  ({int x, int y}) get integerPosition => (x: x.toInt(), y: y.toInt());

  ({int x, int y}) get integerMotion => (x: deltaX.toInt(), y: deltaY.toInt());

  @override
  bool operator ==(Object other) {
    return other is TcodMouseMotionEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.which == which &&
        other.x == x &&
        other.y == y &&
        other.deltaX == deltaX &&
        other.deltaY == deltaY &&
        other.buttonMask == buttonMask;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    timestampNs,
    windowId,
    which,
    x,
    y,
    deltaX,
    deltaY,
    buttonMask,
  );

  @override
  String toString() {
    return 'TcodMouseMotionEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'which: $which, '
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
  /// Create a mouse button event from the SDL event queue.
  const TcodMouseButtonEvent({
    required super.timestamp,
    super.timestampNs,
    this.windowId = 0,
    this.which = 0,
    required this.isDown,
    required this.button,
    required this.clicks,
    required this.x,
    required this.y,
  });

  final int windowId;
  final int which;
  final bool isDown;
  final int button;
  final int clicks;
  final double x;
  final double y;

  /// Resolve [button] to a known [TcodMouseButton] value when available.
  TcodMouseButton? get buttonValue => TcodMouseButton.fromValue(button);

  ({int x, int y}) get integerPosition => (x: x.toInt(), y: y.toInt());

  @override
  bool operator ==(Object other) {
    return other is TcodMouseButtonEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.which == which &&
        other.isDown == isDown &&
        other.button == button &&
        other.clicks == clicks &&
        other.x == x &&
        other.y == y;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    timestampNs,
    windowId,
    which,
    isDown,
    button,
    clicks,
    x,
    y,
  );

  @override
  String toString() {
    return 'TcodMouseButtonEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'which: $which, '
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
  /// Create a mouse wheel event from the SDL event queue.
  const TcodMouseWheelEvent({
    required super.timestamp,
    super.timestampNs,
    this.windowId = 0,
    this.which = 0,
    required this.deltaX,
    required this.deltaY,
    required this.mouseX,
    required this.mouseY,
    required this.integerDeltaX,
    required this.integerDeltaY,
    required this.isFlipped,
  });

  final int windowId;
  final int which;
  final double deltaX;
  final double deltaY;
  final double mouseX;
  final double mouseY;
  final int integerDeltaX;
  final int integerDeltaY;
  final bool isFlipped;

  ({int x, int y}) get integerPosition =>
      (x: mouseX.toInt(), y: mouseY.toInt());

  @override
  bool operator ==(Object other) {
    return other is TcodMouseWheelEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.which == which &&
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
    timestampNs,
    windowId,
    which,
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
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'which: $which, '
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

/// Immutable text input event surfaced from the SDL event queue.
final class TcodTextInputEvent extends TcodContextEvent {
  /// Create a text input event from the SDL event queue.
  const TcodTextInputEvent({
    required super.timestamp,
    super.timestampNs,
    required this.windowId,
    required this.text,
  });

  final int windowId;
  final String text;

  @override
  bool operator ==(Object other) {
    return other is TcodTextInputEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.windowId == windowId &&
        other.text == text;
  }

  @override
  int get hashCode => Object.hash(timestamp, timestampNs, windowId, text);

  @override
  String toString() {
    return 'TcodTextInputEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'windowId: $windowId, '
        'text: $text'
        ')';
  }
}
