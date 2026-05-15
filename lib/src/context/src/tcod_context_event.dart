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

/// Base type for joystick events surfaced from the SDL event queue.
sealed class TcodJoystickEvent extends TcodContextEvent {
  /// Create a joystick event from the SDL event queue.
  const TcodJoystickEvent({
    required super.timestamp,
    super.timestampNs,
    required this.which,
  });

  /// SDL joystick instance identifier.
  final int which;

  /// Alias for [which] when the value is used as a joystick identifier.
  int get joystickId => which;
}

/// Immutable joystick axis event surfaced from the SDL event queue.
final class TcodJoystickAxisEvent extends TcodJoystickEvent {
  /// Create a joystick axis event from the SDL event queue.
  const TcodJoystickAxisEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.axis,
    required this.value,
  });

  final int axis;
  final int value;

  @override
  bool operator ==(Object other) {
    return other is TcodJoystickAxisEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.axis == axis &&
        other.value == value;
  }

  @override
  int get hashCode => Object.hash(timestamp, timestampNs, which, axis, value);

  @override
  String toString() {
    return 'TcodJoystickAxisEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'axis: $axis, '
        'value: $value'
        ')';
  }
}

/// Immutable joystick ball event surfaced from the SDL event queue.
final class TcodJoystickBallEvent extends TcodJoystickEvent {
  /// Create a joystick ball event from the SDL event queue.
  const TcodJoystickBallEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.ball,
    required this.deltaX,
    required this.deltaY,
  });

  final int ball;
  final int deltaX;
  final int deltaY;

  @override
  bool operator ==(Object other) {
    return other is TcodJoystickBallEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.ball == ball &&
        other.deltaX == deltaX &&
        other.deltaY == deltaY;
  }

  @override
  int get hashCode =>
      Object.hash(timestamp, timestampNs, which, ball, deltaX, deltaY);

  @override
  String toString() {
    return 'TcodJoystickBallEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'ball: $ball, '
        'deltaX: $deltaX, '
        'deltaY: $deltaY'
        ')';
  }
}

/// Immutable joystick hat event surfaced from the SDL event queue.
final class TcodJoystickHatEvent extends TcodJoystickEvent {
  /// Create a joystick hat event from the SDL event queue.
  const TcodJoystickHatEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.hat,
    required this.value,
  });

  static const int _up = 0x01;
  static const int _right = 0x02;
  static const int _down = 0x04;
  static const int _left = 0x08;

  final int hat;
  final int value;

  int get x => (value & _right == 0 ? 0 : 1) - (value & _left == 0 ? 0 : 1);

  int get y => (value & _down == 0 ? 0 : 1) - (value & _up == 0 ? 0 : 1);

  @override
  bool operator ==(Object other) {
    return other is TcodJoystickHatEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.hat == hat &&
        other.value == value;
  }

  @override
  int get hashCode => Object.hash(timestamp, timestampNs, which, hat, value);

  @override
  String toString() {
    return 'TcodJoystickHatEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'hat: $hat, '
        'value: $value, '
        'x: $x, '
        'y: $y'
        ')';
  }
}

/// Immutable joystick button event surfaced from the SDL event queue.
final class TcodJoystickButtonEvent extends TcodJoystickEvent {
  /// Create a joystick button event from the SDL event queue.
  const TcodJoystickButtonEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.button,
    required this.isDown,
  });

  final int button;
  final bool isDown;

  @override
  bool operator ==(Object other) {
    return other is TcodJoystickButtonEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.button == button &&
        other.isDown == isDown;
  }

  @override
  int get hashCode =>
      Object.hash(timestamp, timestampNs, which, button, isDown);

  @override
  String toString() {
    return 'TcodJoystickButtonEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'button: $button, '
        'isDown: $isDown'
        ')';
  }
}

/// Immutable joystick device event surfaced from the SDL event queue.
final class TcodJoystickDeviceEvent extends TcodJoystickEvent {
  /// Create a joystick device event from the SDL event queue.
  const TcodJoystickDeviceEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.isAdded,
  });

  final bool isAdded;

  @override
  bool operator ==(Object other) {
    return other is TcodJoystickDeviceEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.isAdded == isAdded;
  }

  @override
  int get hashCode => Object.hash(timestamp, timestampNs, which, isAdded);

  @override
  String toString() {
    return 'TcodJoystickDeviceEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'isAdded: $isAdded'
        ')';
  }
}

/// Base type for gamepad events surfaced from the SDL event queue.
sealed class TcodGamepadEvent extends TcodContextEvent {
  /// Create a gamepad event from the SDL event queue.
  const TcodGamepadEvent({
    required super.timestamp,
    super.timestampNs,
    required this.which,
  });

  /// SDL gamepad instance identifier.
  final int which;

  /// Alias for [which] when the value is used as a gamepad identifier.
  int get gamepadId => which;

  /// Alias for [which] matching python-tcod controller naming.
  int get controllerId => which;
}

/// Immutable gamepad axis event surfaced from the SDL event queue.
final class TcodGamepadAxisEvent extends TcodGamepadEvent {
  /// Create a gamepad axis event from the SDL event queue.
  const TcodGamepadAxisEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.axis,
    required this.value,
  });

  final int axis;
  final int value;

  @override
  bool operator ==(Object other) {
    return other is TcodGamepadAxisEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.axis == axis &&
        other.value == value;
  }

  @override
  int get hashCode => Object.hash(timestamp, timestampNs, which, axis, value);

  @override
  String toString() {
    return 'TcodGamepadAxisEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'axis: $axis, '
        'value: $value'
        ')';
  }
}

/// Immutable gamepad button event surfaced from the SDL event queue.
final class TcodGamepadButtonEvent extends TcodGamepadEvent {
  /// Create a gamepad button event from the SDL event queue.
  const TcodGamepadButtonEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.button,
    required this.isDown,
  });

  final int button;
  final bool isDown;

  @override
  bool operator ==(Object other) {
    return other is TcodGamepadButtonEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.button == button &&
        other.isDown == isDown;
  }

  @override
  int get hashCode =>
      Object.hash(timestamp, timestampNs, which, button, isDown);

  @override
  String toString() {
    return 'TcodGamepadButtonEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'button: $button, '
        'isDown: $isDown'
        ')';
  }
}

/// Immutable gamepad device event surfaced from the SDL event queue.
final class TcodGamepadDeviceEvent extends TcodGamepadEvent {
  /// Create a gamepad device event from the SDL event queue.
  const TcodGamepadDeviceEvent({
    required super.timestamp,
    super.timestampNs,
    required super.which,
    required this.isAdded,
    required this.isRemoved,
    required this.isRemapped,
  });

  final bool isAdded;
  final bool isRemoved;
  final bool isRemapped;

  @override
  bool operator ==(Object other) {
    return other is TcodGamepadDeviceEvent &&
        other.timestamp == timestamp &&
        other.timestampNs == timestampNs &&
        other.which == which &&
        other.isAdded == isAdded &&
        other.isRemoved == isRemoved &&
        other.isRemapped == isRemapped;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    timestampNs,
    which,
    isAdded,
    isRemoved,
    isRemapped,
  );

  @override
  String toString() {
    return 'TcodGamepadDeviceEvent('
        'timestamp: $timestamp, '
        'timestampNs: $timestampNs, '
        'which: $which, '
        'isAdded: $isAdded, '
        'isRemoved: $isRemoved, '
        'isRemapped: $isRemapped'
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
