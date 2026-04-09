import 'dart:ffi' as ffi;
import 'dart:io';

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/wrapper.dart';
import 'tcod_context_event.dart';
import 'tcod_context_event_mapper.dart';

typedef _ContextEventLogCallback = void Function(String message);

_ContextEventLogCallback _contextEventLogCallback = _defaultContextEventLog;

TcodContextEvent? pollContextEventFromNative({
  required TcodContextEventNativeCalls nativeCalls,
  required ffi.Pointer<bindings.TCOD_Context> context,
}) {
  return withNativeAllocationScope((scope) {
    final event = nativeCalls.allocateEvent(scope);

    while (nativeCalls.pollEvent(event)) {
      final mapped = _prepareContextEvent(
        nativeCalls: nativeCalls,
        context: context,
        event: event,
      );
      if (mapped != null) {
        return mapped;
      }
    }
    return null;
  });
}

TcodContextEvent waitForContextEventFromNative({
  required TcodContextEventNativeCalls nativeCalls,
  required ffi.Pointer<bindings.TCOD_Context> context,
}) {
  return withNativeAllocationScope((scope) {
    final event = nativeCalls.allocateEvent(scope);

    while (true) {
      nativeCalls.waitEvent(event);
      final mapped = _prepareContextEvent(
        nativeCalls: nativeCalls,
        context: context,
        event: event,
      );
      if (mapped != null) {
        return mapped;
      }
    }
  });
}

TcodContextEvent? waitForContextEventWithTimeoutFromNative({
  required TcodContextEventNativeCalls nativeCalls,
  required ffi.Pointer<bindings.TCOD_Context> context,
  required Duration timeout,
}) {
  return withNativeAllocationScope((scope) {
    final event = nativeCalls.allocateEvent(scope);
    final stopwatch = Stopwatch()..start();
    var remaining = timeout;

    while (true) {
      final hasEvent = nativeCalls.waitEventTimeout(event, timeout: remaining);
      if (!hasEvent) {
        return null;
      }

      final mapped = _prepareContextEvent(
        nativeCalls: nativeCalls,
        context: context,
        event: event,
      );
      if (mapped != null) {
        return mapped;
      }

      remaining = timeout - stopwatch.elapsed;
      if (remaining.isNegative) {
        remaining = Duration.zero;
      }
    }
  });
}

void debugSetContextEventLogCallbackForTest(void Function(String message) log) {
  _contextEventLogCallback = log;
}

void debugResetContextEventLogCallbackForTest() {
  _contextEventLogCallback = _defaultContextEventLog;
}

TcodContextEvent? _prepareContextEvent({
  required TcodContextEventNativeCalls nativeCalls,
  required ffi.Pointer<bindings.TCOD_Context> context,
  required ffi.Pointer<bindings.SDL_Event> event,
}) {
  final rawType = event.ref.type;

  if (_isMouseEventType(rawType)) {
    nativeCalls.convertEventCoordinates(context: context, event: event);
  }

  try {
    final mapped = mapContextEventFromSdl(event);
    if (mapped != null) {
      return mapped;
    }
  } on ArgumentError {
    // Unknown SDL event types are treated as deferred for this slice.
  }

  _logSkippedContextEvent(rawType);
  return null;
}

bool _isMouseEventType(int rawType) {
  return rawType == bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value ||
      rawType == bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value ||
      rawType == bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_UP.value ||
      rawType == bindings.SDL_EventType.SDL_EVENT_MOUSE_WHEEL.value;
}

void _logSkippedContextEvent(int rawType) {
  final eventTypeName = _describeSdlEventType(rawType);
  _contextEventLogCallback(
    'Skipping unsupported SDL event $eventTypeName in TcodContext queue API.',
  );
}

String _describeSdlEventType(int rawType) {
  try {
    return bindings.SDL_EventType.fromValue(rawType).name;
  } on ArgumentError {
    return 'type=$rawType';
  }
}

void _defaultContextEventLog(String message) {
  stderr.writeln(message);
}
