import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/context/src/tcod_context.dart'
    as internal_context;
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

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
int _pumpEventsCalls = 0;
ffi.Pointer<bindings.SDL_Event>? _capturedPollEventPointer;
bool _pollEventResult = false;
ffi.Pointer<bindings.SDL_Event>? _capturedWaitEventPointer;
bool _waitEventResult = false;
({ffi.Pointer<bindings.SDL_Event> event, int timeoutMilliseconds})?
_capturedWaitEventTimeoutArgs;
bool _waitEventTimeoutResult = false;
({
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.SDL_Event> event,
})?
_capturedConvertEventCoordinatesArgs;
bindings.TCOD_Error _convertEventCoordinatesResult =
    bindings.TCOD_Error.TCOD_E_OK;
String? _nextConvertEventCoordinatesErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodContextEventNativeCalls', () {
    test('pumpEvents calls only SDL_PumpEvents', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);

      calls.pumpEvents();

      expect(_pumpEventsCalls, 1);
      expect(_capturedPollEventPointer, isNull);
      expect(_capturedWaitEventPointer, isNull);
      expect(_capturedWaitEventTimeoutArgs, isNull);
      expect(_capturedConvertEventCoordinatesArgs, isNull);
    });

    test('allocateEvent returns a non-null SDL_Event buffer', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);

      withNativeAllocationScope((scope) {
        final event = calls.allocateEvent(scope);

        expect(event, isNot(ffi.nullptr));
      });
    });

    test('pollEvent forwards the exact pointer and returns true', () {
      _pollEventResult = true;
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x901);

      final result = calls.pollEvent(event);

      expect(result, isTrue);
      expect(_capturedPollEventPointer?.address, event.address);
    });

    test('pollEvent forwards the exact pointer and returns false', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x902);

      final result = calls.pollEvent(event);

      expect(result, isFalse);
      expect(_capturedPollEventPointer?.address, event.address);
    });

    test('waitEvent forwards the exact pointer and returns true', () {
      _waitEventResult = true;
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x903);

      final result = calls.waitEvent(event);

      expect(result, isTrue);
      expect(_capturedWaitEventPointer?.address, event.address);
    });

    test('waitEvent throws TcodNativeException when SDL returns 0', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x904);

      expect(
        () => calls.waitEvent(event),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'wait for SDL event',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'SDL_WaitEvent',
              )
              .having(
                (error) => error.toString(),
                'toString',
                contains(
                  'SDL_WaitEvent returned 0 without producing an event.',
                ),
              ),
        ),
      );
      expect(_capturedWaitEventPointer?.address, event.address);
    });

    test('waitEventTimeout converts Duration to whole milliseconds', () {
      _waitEventTimeoutResult = true;
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x905);

      final result = calls.waitEventTimeout(
        event,
        timeout: const Duration(milliseconds: 1234, microseconds: 999),
      );

      expect(result, isTrue);
      expect(_capturedWaitEventTimeoutArgs, isNotNull);
      expect(_capturedWaitEventTimeoutArgs!.event.address, event.address);
      expect(_capturedWaitEventTimeoutArgs!.timeoutMilliseconds, 1234);
    });

    test('waitEventTimeout returns false when no event arrives', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x906);

      final result = calls.waitEventTimeout(
        event,
        timeout: const Duration(milliseconds: 250),
      );

      expect(result, isFalse);
      expect(_capturedWaitEventTimeoutArgs, isNotNull);
      expect(_capturedWaitEventTimeoutArgs!.event.address, event.address);
      expect(_capturedWaitEventTimeoutArgs!.timeoutMilliseconds, 250);
    });

    test('waitEventTimeout rejects negative timeouts', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x907);

      expect(
        () => calls.waitEventTimeout(
          event,
          timeout: const Duration(milliseconds: -1),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(_capturedWaitEventTimeoutArgs, isNull);
    });

    test('waitEventTimeout rejects timeouts above signed int32 range', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0x908);

      expect(
        () => calls.waitEventTimeout(
          event,
          timeout: const Duration(milliseconds: 2147483648),
        ),
        throwsA(isA<RangeError>()),
      );
      expect(_capturedWaitEventTimeoutArgs, isNull);
    });

    test('convertEventCoordinates forwards both pointers', () {
      final calls = TcodContextEventNativeCalls(_fakeBindings);
      final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xA01);
      final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0xA02);

      calls.convertEventCoordinates(context: context, event: event);

      expect(_capturedConvertEventCoordinatesArgs, isNotNull);
      expect(
        _capturedConvertEventCoordinatesArgs!.context.address,
        context.address,
      );
      expect(
        _capturedConvertEventCoordinatesArgs!.event.address,
        event.address,
      );
    });

    test(
      'convertEventCoordinates maps native errors into TcodNativeException',
      () {
        _convertEventCoordinatesResult =
            bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
        _nextConvertEventCoordinatesErrorMessage = 'Bad event coordinates.';
        final calls = TcodContextEventNativeCalls(_fakeBindings);
        final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xA03);
        final event = ffi.Pointer<bindings.SDL_Event>.fromAddress(0xA04);

        expect(
          () => calls.convertEventCoordinates(context: context, event: event),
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
                  'Bad event coordinates.',
                ),
          ),
        );
      },
    );
  });

  group('nativeContextHandleForContext', () {
    test('returns the native context pointer for a live context', () {
      final nativeContext = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0xB01,
      );
      final context = internal_context.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
        createNativeContext:
            ({
              required int columns,
              required int rows,
              required bindings.TCOD_renderer_t rendererType,
              required bool vsync,
              required int sdlWindowFlags,
              required String windowTitle,
              required List<String> argv,
              required int windowX,
              required int windowY,
              required bool windowXyDefined,
              required int pixelWidth,
              required int pixelHeight,
              required ffi.Pointer<bindings.TCOD_Console>? console,
              required ffi.Pointer<bindings.TCOD_Tileset>? tileset,
            }) => nativeContext,
        deleteNativeContext: (_) {},
      );

      final handle = internal_context.nativeContextHandleForContext(
        context,
        operation: 'poll events',
      );

      expect(handle.address, nativeContext.address);
    });

    test('rejects disposed contexts', () {
      final context = internal_context.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
        createNativeContext:
            ({
              required int columns,
              required int rows,
              required bindings.TCOD_renderer_t rendererType,
              required bool vsync,
              required int sdlWindowFlags,
              required String windowTitle,
              required List<String> argv,
              required int windowX,
              required int windowY,
              required bool windowXyDefined,
              required int pixelWidth,
              required int pixelHeight,
              required ffi.Pointer<bindings.TCOD_Console>? console,
              required ffi.Pointer<bindings.TCOD_Tileset>? tileset,
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0xB02),
        deleteNativeContext: (_) {},
      );

      context.dispose();

      expect(
        () => internal_context.nativeContextHandleForContext(
          context,
          operation: 'wait for events',
        ),
        throwsA(isA<TcodDisposedException>()),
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

void _fakeSdlPumpEvents() {
  _pumpEventsCalls++;
}

bool _fakeSdlPollEvent(ffi.Pointer<bindings.SDL_Event> event) {
  _capturedPollEventPointer = event;
  return _pollEventResult;
}

bool _fakeSdlWaitEvent(ffi.Pointer<bindings.SDL_Event> event) {
  _capturedWaitEventPointer = event;
  return _waitEventResult;
}

bool _fakeSdlWaitEventTimeout(
  ffi.Pointer<bindings.SDL_Event> event,
  int timeoutMilliseconds,
) {
  _capturedWaitEventTimeoutArgs = (
    event: event,
    timeoutMilliseconds: timeoutMilliseconds,
  );
  return _waitEventTimeoutResult;
}

int _fakeConvertEventCoordinates(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.SDL_Event> event,
) {
  _capturedConvertEventCoordinatesArgs = (context: context, event: event);
  if (_nextConvertEventCoordinatesErrorMessage != null) {
    _fakeErrorPointer = _nextConvertEventCoordinatesErrorMessage!
        .toNativeUtf8(allocator: pkg_ffi.calloc)
        .cast<ffi.Char>();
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

void _resetFakeState() {
  _fakeClearError();
  _pumpEventsCalls = 0;
  _capturedPollEventPointer = null;
  _pollEventResult = false;
  _capturedWaitEventPointer = null;
  _waitEventResult = false;
  _capturedWaitEventTimeoutArgs = null;
  _waitEventTimeoutResult = false;
  _capturedConvertEventCoordinatesArgs = null;
  _convertEventCoordinatesResult = bindings.TCOD_Error.TCOD_E_OK;
  _nextConvertEventCoordinatesErrorMessage = null;
}
