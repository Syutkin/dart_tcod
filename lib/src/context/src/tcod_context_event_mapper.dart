import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart' as pkg_ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/src/native_pointer_guard.dart';

import 'tcod_context_event.dart';

TcodContextEvent? mapContextEventFromSdl(
  ffi.Pointer<bindings.SDL_Event> event,
) {
  requireNonNullPointer(
    event,
    operation: 'map SDL event',
    nativeSymbol: 'SDL_Event',
  );

  final type = bindings.SDL_EventType.fromValue(event.ref.type);
  return switch (type) {
    bindings.SDL_EventType.SDL_EVENT_QUIT => TcodQuitEvent(
      timestamp: _timestampFromNanoseconds(event.ref.quit.timestamp),
      timestampNs: event.ref.quit.timestamp,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_SHOWN => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.shown,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_HIDDEN => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.hidden,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_EXPOSED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.exposed,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_MOVED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.moved,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_RESIZED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.resized,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_MINIMIZED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.minimized,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_MAXIMIZED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.maximized,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_RESTORED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.restored,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_MOUSE_ENTER => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.mouseEnter,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_MOUSE_LEAVE => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.mouseLeave,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_FOCUS_GAINED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.focusGained,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_FOCUS_LOST => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.focusLost,
    ),
    bindings.SDL_EventType.SDL_EVENT_WINDOW_CLOSE_REQUESTED => _mapWindowEvent(
      event.ref.window,
      TcodWindowEventType.closeRequested,
    ),
    bindings.SDL_EventType.SDL_EVENT_KEY_DOWN => _mapKeyboardEvent(
      event.ref.key,
      isDown: true,
    ),
    bindings.SDL_EventType.SDL_EVENT_KEY_UP => _mapKeyboardEvent(
      event.ref.key,
      isDown: false,
    ),
    bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION => _mapMouseMotionEvent(
      event.ref.motion,
    ),
    bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN => _mapMouseButtonEvent(
      event.ref.button,
      isDown: true,
    ),
    bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_UP => _mapMouseButtonEvent(
      event.ref.button,
      isDown: false,
    ),
    bindings.SDL_EventType.SDL_EVENT_MOUSE_WHEEL => _mapMouseWheelEvent(
      event.ref.wheel,
    ),
    bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT => _mapTextInputEvent(
      event.ref.text,
    ),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_AXIS_MOTION =>
      _mapJoystickAxisEvent(event.ref.jaxis),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BALL_MOTION =>
      _mapJoystickBallEvent(event.ref.jball),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_HAT_MOTION =>
      _mapJoystickHatEvent(event.ref.jhat),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_DOWN =>
      _mapJoystickButtonEvent(event.ref.jbutton, isDown: true),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_UP =>
      _mapJoystickButtonEvent(event.ref.jbutton, isDown: false),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_ADDED => _mapJoystickDeviceEvent(
      event.ref.jdevice,
      isAdded: true,
    ),
    bindings.SDL_EventType.SDL_EVENT_JOYSTICK_REMOVED =>
      _mapJoystickDeviceEvent(event.ref.jdevice, isAdded: false),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_AXIS_MOTION =>
      _mapGamepadAxisEvent(event.ref.gaxis),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_DOWN =>
      _mapGamepadButtonEvent(event.ref.gbutton, isDown: true),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_UP =>
      _mapGamepadButtonEvent(event.ref.gbutton, isDown: false),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_ADDED => _mapGamepadDeviceEvent(
      event.ref.gdevice,
      isAdded: true,
      isRemoved: false,
      isRemapped: false,
    ),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMOVED => _mapGamepadDeviceEvent(
      event.ref.gdevice,
      isAdded: false,
      isRemoved: true,
      isRemapped: false,
    ),
    bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMAPPED => _mapGamepadDeviceEvent(
      event.ref.gdevice,
      isAdded: false,
      isRemoved: false,
      isRemapped: true,
    ),
    _ => null,
  };
}

TcodWindowEvent _mapWindowEvent(
  bindings.SDL_WindowEvent event,
  TcodWindowEventType kind,
) {
  return TcodWindowEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    kind: kind,
    type: event.typeAsInt,
    windowId: event.windowID,
    data1: event.data1,
    data2: event.data2,
  );
}

TcodKeyboardEvent _mapKeyboardEvent(
  bindings.SDL_KeyboardEvent event, {
  required bool isDown,
}) {
  return TcodKeyboardEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    windowId: event.windowID,
    which: event.which,
    isDown: isDown,
    isRepeat: event.repeat != 0,
    keycode: event.key,
    scancode: event.scancodeAsInt,
    modifiers: event.mod,
    raw: event.raw,
  );
}

TcodMouseMotionEvent _mapMouseMotionEvent(bindings.SDL_MouseMotionEvent event) {
  return TcodMouseMotionEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    windowId: event.windowID,
    which: event.which,
    x: event.x,
    y: event.y,
    deltaX: event.xrel,
    deltaY: event.yrel,
    buttonMask: event.state,
  );
}

TcodMouseButtonEvent _mapMouseButtonEvent(
  bindings.SDL_MouseButtonEvent event, {
  required bool isDown,
}) {
  return TcodMouseButtonEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    windowId: event.windowID,
    which: event.which,
    isDown: isDown,
    button: event.button,
    clicks: event.clicks,
    x: event.x,
    y: event.y,
  );
}

TcodMouseWheelEvent _mapMouseWheelEvent(bindings.SDL_MouseWheelEvent event) {
  return TcodMouseWheelEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    windowId: event.windowID,
    which: event.which,
    deltaX: event.x,
    deltaY: event.y,
    mouseX: event.mouse_x,
    mouseY: event.mouse_y,
    integerDeltaX: event.integer_x,
    integerDeltaY: event.integer_y,
    isFlipped:
        event.directionAsInt ==
        bindings.SDL_MouseWheelDirection.SDL_MOUSEWHEEL_FLIPPED.value,
  );
}

TcodTextInputEvent _mapTextInputEvent(bindings.SDL_TextInputEvent event) {
  return TcodTextInputEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    windowId: event.windowID,
    text: event.text == ffi.nullptr
        ? ''
        : event.text.cast<pkg_ffi.Utf8>().toDartString(),
  );
}

TcodJoystickAxisEvent _mapJoystickAxisEvent(bindings.SDL_JoyAxisEvent event) {
  return TcodJoystickAxisEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    axis: event.axis,
    value: event.value,
  );
}

TcodJoystickBallEvent _mapJoystickBallEvent(bindings.SDL_JoyBallEvent event) {
  return TcodJoystickBallEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    ball: event.ball,
    deltaX: event.xrel,
    deltaY: event.yrel,
  );
}

TcodJoystickHatEvent _mapJoystickHatEvent(bindings.SDL_JoyHatEvent event) {
  return TcodJoystickHatEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    hat: event.hat,
    value: event.value,
  );
}

TcodJoystickButtonEvent _mapJoystickButtonEvent(
  bindings.SDL_JoyButtonEvent event, {
  required bool isDown,
}) {
  return TcodJoystickButtonEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    button: event.button,
    isDown: isDown,
  );
}

TcodJoystickDeviceEvent _mapJoystickDeviceEvent(
  bindings.SDL_JoyDeviceEvent event, {
  required bool isAdded,
}) {
  return TcodJoystickDeviceEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    isAdded: isAdded,
  );
}

TcodGamepadAxisEvent _mapGamepadAxisEvent(bindings.SDL_GamepadAxisEvent event) {
  return TcodGamepadAxisEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    axis: event.axis,
    value: event.value,
  );
}

TcodGamepadButtonEvent _mapGamepadButtonEvent(
  bindings.SDL_GamepadButtonEvent event, {
  required bool isDown,
}) {
  return TcodGamepadButtonEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    button: event.button,
    isDown: isDown,
  );
}

TcodGamepadDeviceEvent _mapGamepadDeviceEvent(
  bindings.SDL_GamepadDeviceEvent event, {
  required bool isAdded,
  required bool isRemoved,
  required bool isRemapped,
}) {
  return TcodGamepadDeviceEvent(
    timestamp: _timestampFromNanoseconds(event.timestamp),
    timestampNs: event.timestamp,
    which: event.which,
    isAdded: isAdded,
    isRemoved: isRemoved,
    isRemapped: isRemapped,
  );
}

Duration _timestampFromNanoseconds(int timestampNs) {
  return Duration(microseconds: timestampNs ~/ 1000);
}
