import 'dart:ffi' as ffi;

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
      timestamp: _timestampFromMicros(event.ref.quit.timestamp),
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
    _ => null,
  };
}

TcodKeyboardEvent _mapKeyboardEvent(
  bindings.SDL_KeyboardEvent event, {
  required bool isDown,
}) {
  return TcodKeyboardEvent(
    timestamp: _timestampFromMicros(event.timestamp),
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
    timestamp: _timestampFromMicros(event.timestamp),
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
    timestamp: _timestampFromMicros(event.timestamp),
    isDown: isDown,
    button: event.button,
    clicks: event.clicks,
    x: event.x,
    y: event.y,
  );
}

TcodMouseWheelEvent _mapMouseWheelEvent(bindings.SDL_MouseWheelEvent event) {
  return TcodMouseWheelEvent(
    timestamp: _timestampFromMicros(event.timestamp),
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

Duration _timestampFromMicros(int timestamp) {
  return Duration(microseconds: timestamp);
}
