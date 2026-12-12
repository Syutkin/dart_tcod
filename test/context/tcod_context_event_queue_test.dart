import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/context/src/tcod_context_event_queue.dart'
    as internal;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _SdlPumpEventsNative = ffi.Void Function();
typedef _SdlPollEventNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventTimeoutNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>, ffi.Int32);
typedef _ContextConvertEventCoordinatesNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.SDL_Event>,
    );
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

typedef _EventWriter = void Function(ffi.Pointer<bindings.SDL_Event> event);

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
final List<_EventWriter> _pollQueue = <_EventWriter>[];
final List<_EventWriter> _waitQueue = <_EventWriter>[];
final List<_TimedQueuedEvent> _timedQueue = <_TimedQueuedEvent>[];
final List<int> _capturedWaitTimeoutMilliseconds = <int>[];
final List<int> _loggedMessages = <int>[];
final List<ffi.Pointer<ffi.Char>> _allocatedTextPointers =
    <ffi.Pointer<ffi.Char>>[];
ffi.Pointer<bindings.TCOD_Context>? _capturedConvertContext;
final List<int> _capturedConvertedEventTypes = <int>[];
bindings.TCOD_Error _convertEventCoordinatesResult =
    bindings.TCOD_Error.TCOD_E_OK;
String? _nextConvertEventCoordinatesErrorMessage;

void main() {
  setUp(() {
    _resetFakeState();
    internal.debugSetContextEventLogCallbackForTest((message) {
      _loggedMessages.add(message.hashCode);
    });
  });
  tearDown(() {
    internal.debugResetContextEventLogCallbackForTest();
    _resetFakeState();
  });

  group('context event queue helper', () {
    test('poll maps keyboard events without coordinate conversion', () {
      _pollQueue.add(_writeKeyDownEvent(timestamp: 101, keycode: 97));
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC01);

      final event = internal.pollContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodKeyboardEvent(
          timestamp: Duration(microseconds: 101),
          isDown: true,
          isRepeat: false,
          keycode: 97,
          scancode: 4,
          modifiers: 0,
          raw: 0,
        ),
      );
      expect(_capturedConvertContext, isNull);
      expect(_capturedConvertedEventTypes, isEmpty);
    });

    test('poll maps text input events without coordinate conversion', () {
      _pollQueue.add(_writeTextInputEvent(timestamp: 151, text: 'é'));
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC11);

      final event = internal.pollContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodTextInputEvent(
          timestamp: Duration(microseconds: 151),
          windowId: 915,
          text: 'é',
        ),
      );
      expect(_capturedConvertContext, isNull);
      expect(_capturedConvertedEventTypes, isEmpty);
    });

    test('poll converts mouse events before mapping', () {
      _pollQueue.add(
        _writeMouseMotionEvent(
          timestamp: 202,
          x: 10.0,
          y: 20.0,
          xrel: 1.0,
          yrel: 2.0,
          state: 3,
        ),
      );
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC02);

      final event = internal.pollContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodMouseMotionEvent(
          timestamp: Duration(microseconds: 202),
          x: 1.5,
          y: 2.5,
          deltaX: 0.25,
          deltaY: 0.5,
          buttonMask: 3,
        ),
      );
      expect(_capturedConvertContext?.address, context.address);
      expect(_capturedConvertedEventTypes, <int>[
        bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value,
      ]);
    });

    test('poll maps window events without coordinate conversion', () {
      _pollQueue.add(
        _writeWindowEvent(
          timestamp: 252,
          type: bindings.SDL_EventType.SDL_EVENT_WINDOW_RESIZED,
          data1: 100,
          data2: 50,
        ),
      );
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC12);

      final event = internal.pollContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodWindowEvent(
          timestamp: Duration(microseconds: 252),
          kind: TcodWindowEventType.resized,
          type: 518,
          windowId: 901,
          data1: 100,
          data2: 50,
        ),
      );
      expect((event! as TcodWindowEvent).isResized, isTrue);
      expect(_capturedConvertContext, isNull);
      expect(_capturedConvertedEventTypes, isEmpty);
    });

    test('poll skips deferred events, logs them, and keeps scanning', () {
      final loggedMessages = <String>[];
      internal.debugSetContextEventLogCallbackForTest(loggedMessages.add);
      _pollQueue.add(_writeTextEditingEvent(timestamp: 303));
      _pollQueue.add(_writeQuitEvent(timestamp: 304));
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC03);

      final event = internal.pollContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodQuitEvent(timestamp: Duration(microseconds: 304)),
      );
      expect(loggedMessages, hasLength(1));
      expect(loggedMessages.single, contains('SDL_EVENT_TEXT_EDITING'));
    });

    test('wait maps text input events', () {
      _waitQueue.add(_writeTextInputEvent(timestamp: 351, text: 'input'));
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC13);

      final event = internal.waitForContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodTextInputEvent(
          timestamp: Duration(microseconds: 351),
          windowId: 915,
          text: 'input',
        ),
      );
    });

    test('wait returns the first supported event after deferred ones', () {
      final loggedMessages = <String>[];
      internal.debugSetContextEventLogCallbackForTest(loggedMessages.add);
      _waitQueue.add(_writeTextEditingEvent(timestamp: 401));
      _waitQueue.add(_writeQuitEvent(timestamp: 402));
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC04);

      final event = internal.waitForContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
      );

      expect(
        event,
        const TcodQuitEvent(timestamp: Duration(microseconds: 402)),
      );
      expect(loggedMessages, hasLength(1));
      expect(loggedMessages.single, contains('SDL_EVENT_TEXT_EDITING'));
    });

    test(
      'timed wait reduces remaining timeout after skipped deferred events',
      () {
        _timedQueue.add(
          _TimedQueuedEvent(
            writer: _writeTextEditingEvent(timestamp: 501),
            delay: const Duration(milliseconds: 20),
          ),
        );
        _timedQueue.add(
          _TimedQueuedEvent(writer: _writeQuitEvent(timestamp: 502)),
        );
        final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
        final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC05);

        final event = internal.waitForContextEventFromNative(
          nativeCalls: nativeCalls,
          context: context,
          timeout: const Duration(milliseconds: 60),
        );

        expect(
          event,
          const TcodQuitEvent(timestamp: Duration(microseconds: 502)),
        );
        expect(_capturedWaitTimeoutMilliseconds, hasLength(2));
        expect(_capturedWaitTimeoutMilliseconds.first, 60);
        expect(_capturedWaitTimeoutMilliseconds.last, lessThan(60));
        expect(_capturedWaitTimeoutMilliseconds.last, greaterThanOrEqualTo(0));
      },
    );

    test(
      'timed wait with zero timeout is non-blocking and can skip deferred events',
      () {
        _timedQueue.add(
          _TimedQueuedEvent(writer: _writeTextEditingEvent(timestamp: 601)),
        );
        _timedQueue.add(
          _TimedQueuedEvent(writer: _writeQuitEvent(timestamp: 602)),
        );
        final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
        final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC06);

        final event = internal.waitForContextEventFromNative(
          nativeCalls: nativeCalls,
          context: context,
          timeout: Duration.zero,
        );

        expect(
          event,
          const TcodQuitEvent(timestamp: Duration(microseconds: 602)),
        );
        expect(_capturedWaitTimeoutMilliseconds, <int>[0, 0]);
      },
    );

    test('timed wait returns null when the queue stays empty', () {
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC07);

      final event = internal.waitForContextEventFromNative(
        nativeCalls: nativeCalls,
        context: context,
        timeout: const Duration(milliseconds: 10),
      );

      expect(event, isNull);
      expect(_capturedWaitTimeoutMilliseconds, <int>[10]);
    });

    test('coordinate conversion failures are propagated unchanged', () {
      _pollQueue.add(
        _writeMouseButtonEvent(
          timestamp: 701,
          type: bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN,
        ),
      );
      _convertEventCoordinatesResult =
          bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextConvertEventCoordinatesErrorMessage =
          'Coordinate conversion failed.';
      final nativeCalls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xC08);

      expect(
        () => internal.pollContextEventFromNative(
          nativeCalls: nativeCalls,
          context: context,
        ),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'convert SDL event coordinates',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_context_convert_event_coordinates',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Coordinate conversion failed.',
              ),
        ),
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'SDL_PumpEvents' => ffi.Pointer.fromFunction<_SdlPumpEventsNative>(
      _fakeSdlPumpEvents,
    ).cast<T>(),
    'SDL_PollEvent' => ffi.Pointer.fromFunction<_SdlPollEventNative>(
      _fakeSdlPollEvent,
      false,
    ).cast<T>(),
    'SDL_WaitEvent' => ffi.Pointer.fromFunction<_SdlWaitEventNative>(
      _fakeSdlWaitEvent,
      false,
    ).cast<T>(),
    'SDL_WaitEventTimeout' =>
      ffi.Pointer.fromFunction<_SdlWaitEventTimeoutNative>(
        _fakeSdlWaitEventTimeout,
        false,
      ).cast<T>(),
    'TCOD_context_convert_event_coordinates' =>
      ffi.Pointer.fromFunction<_ContextConvertEventCoordinatesNative>(
        _fakeConvertEventCoordinates,
        -1,
      ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

void _fakeSdlPumpEvents() {}

bool _fakeSdlPollEvent(ffi.Pointer<bindings.SDL_Event> event) {
  if (_pollQueue.isEmpty) {
    return false;
  }
  final writer = _pollQueue.removeAt(0);
  writer(event);
  return true;
}

bool _fakeSdlWaitEvent(ffi.Pointer<bindings.SDL_Event> event) {
  if (_waitQueue.isEmpty) {
    return false;
  }
  final writer = _waitQueue.removeAt(0);
  writer(event);
  return true;
}

bool _fakeSdlWaitEventTimeout(
  ffi.Pointer<bindings.SDL_Event> event,
  int timeoutMilliseconds,
) {
  _capturedWaitTimeoutMilliseconds.add(timeoutMilliseconds);
  if (_timedQueue.isEmpty) {
    return false;
  }
  final queuedEvent = _timedQueue.removeAt(0);
  if (queuedEvent.delay != Duration.zero) {
    sleep(queuedEvent.delay);
  }
  queuedEvent.writer(event);
  return true;
}

int _fakeConvertEventCoordinates(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.SDL_Event> event,
) {
  _capturedConvertContext = context;
  _capturedConvertedEventTypes.add(event.ref.type);
  if (_nextConvertEventCoordinatesErrorMessage != null) {
    _fakeErrorPointer = _nextConvertEventCoordinatesErrorMessage!
        .toNativeUtf8(allocator: pkg_ffi.calloc)
        .cast<ffi.Char>();
  }
  if (_convertEventCoordinatesResult != bindings.TCOD_Error.TCOD_E_OK) {
    return _convertEventCoordinatesResult.value;
  }

  if (event.ref.type == bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value) {
    event.ref.motion.x = 1.5;
    event.ref.motion.y = 2.5;
    event.ref.motion.xrel = 0.25;
    event.ref.motion.yrel = 0.5;
  } else if (event.ref.type ==
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value ||
      event.ref.type ==
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_UP.value) {
    event.ref.button.x = 3.5;
    event.ref.button.y = 4.5;
  } else if (event.ref.type ==
      bindings.SDL_EventType.SDL_EVENT_MOUSE_WHEEL.value) {
    event.ref.wheel.mouse_x = 5.5;
    event.ref.wheel.mouse_y = 6.5;
  }
  return _convertEventCoordinatesResult.value;
}

ffi.Pointer<ffi.Char> _fakeGetError() {
  return _fakeErrorPointer;
}

void _fakeClearError() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer);
    _fakeErrorPointer = ffi.nullptr;
  }
}

_EventWriter _writeQuitEvent({required int timestamp}) {
  return (event) {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
    event.ref.quit.typeAsInt = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
    event.ref.quit.timestamp = timestamp * 1000;
  };
}

_EventWriter _writeKeyDownEvent({
  required int timestamp,
  required int keycode,
}) {
  return (event) {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
    event.ref.key.typeAsInt = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
    event.ref.key.timestamp = timestamp * 1000;
    event.ref.key.scancodeAsInt = bindings.SDL_Scancode.SDL_SCANCODE_A.value;
    event.ref.key.key = keycode;
    event.ref.key.mod = 0;
    event.ref.key.raw = 0;
    event.ref.key.repeat = false;
  };
}

_EventWriter _writeMouseMotionEvent({
  required int timestamp,
  required double x,
  required double y,
  required double xrel,
  required double yrel,
  required int state,
}) {
  return (event) {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
    event.ref.motion.typeAsInt =
        bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
    event.ref.motion.timestamp = timestamp * 1000;
    event.ref.motion.x = x;
    event.ref.motion.y = y;
    event.ref.motion.xrel = xrel;
    event.ref.motion.yrel = yrel;
    event.ref.motion.state = state;
  };
}

_EventWriter _writeMouseButtonEvent({
  required int timestamp,
  required bindings.SDL_EventType type,
}) {
  return (event) {
    event.ref.type = type.value;
    event.ref.button.typeAsInt = type.value;
    event.ref.button.timestamp = timestamp * 1000;
    event.ref.button.button = 1;
    event.ref.button.clicks = 1;
    event.ref.button.x = 10.0;
    event.ref.button.y = 20.0;
    event.ref.button.down =
        type == bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN;
  };
}

_EventWriter _writeWindowEvent({
  required int timestamp,
  required bindings.SDL_EventType type,
  int data1 = 0,
  int data2 = 0,
}) {
  return (event) {
    event.ref.type = type.value;
    event.ref.window.typeAsInt = type.value;
    event.ref.window.timestamp = timestamp * 1000;
    event.ref.window.windowID = 901;
    event.ref.window.data1 = data1;
    event.ref.window.data2 = data2;
  };
}

_EventWriter _writeTextInputEvent({
  required int timestamp,
  required String text,
}) {
  return (event) {
    final textPointer = text.toNativeUtf8(allocator: pkg_ffi.calloc);
    _allocatedTextPointers.add(textPointer.cast());
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
    event.ref.text.typeAsInt =
        bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
    event.ref.text.timestamp = timestamp * 1000;
    event.ref.text.windowID = 915;
    event.ref.text.text = textPointer.cast();
  };
}

_EventWriter _writeTextEditingEvent({required int timestamp}) {
  return (event) {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_TEXT_EDITING.value;
    event.ref.edit.typeAsInt =
        bindings.SDL_EventType.SDL_EVENT_TEXT_EDITING.value;
    event.ref.edit.timestamp = timestamp * 1000;
  };
}

void _resetFakeState() {
  _fakeClearError();
  for (final pointer in _allocatedTextPointers) {
    pkg_ffi.calloc.free(pointer);
  }
  _allocatedTextPointers.clear();
  _pollQueue.clear();
  _waitQueue.clear();
  _timedQueue.clear();
  _capturedWaitTimeoutMilliseconds.clear();
  _loggedMessages.clear();
  _capturedConvertContext = null;
  _capturedConvertedEventTypes.clear();
  _convertEventCoordinatesResult = bindings.TCOD_Error.TCOD_E_OK;
  _nextConvertEventCoordinatesErrorMessage = null;
}

final class _TimedQueuedEvent {
  const _TimedQueuedEvent({required this.writer, this.delay = Duration.zero});

  final _EventWriter writer;
  final Duration delay;
}
