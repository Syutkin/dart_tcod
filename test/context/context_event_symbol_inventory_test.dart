import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _SdlPumpEventsNative = ffi.Void Function();
typedef _SdlPollEventNative = ffi.Int Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventNative = ffi.Int Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventTimeoutNative =
    ffi.Int Function(ffi.Pointer<bindings.SDL_Event>, ffi.Int32);
typedef _ContextConvertEventCoordinatesNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.SDL_Event>,
    );

void main() {
  group('P6 event symbol inventory', () {
    test('only queue symbols and coordinate conversion are needed', () {
      final lookedUpSymbols = <String>[];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbolName) {
          lookedUpSymbols.add(symbolName);

          return switch (symbolName) {
            'SDL_PumpEvents' => ffi.Pointer.fromFunction<_SdlPumpEventsNative>(
              _fakeSdlPumpEvents,
            ).cast<T>(),
            'SDL_PollEvent' => ffi.Pointer.fromFunction<_SdlPollEventNative>(
              _fakeSdlPollEvent,
              0,
            ).cast<T>(),
            'SDL_WaitEvent' => ffi.Pointer.fromFunction<_SdlWaitEventNative>(
              _fakeSdlWaitEvent,
              0,
            ).cast<T>(),
            'SDL_WaitEventTimeout' =>
              ffi.Pointer.fromFunction<_SdlWaitEventTimeoutNative>(
                _fakeSdlWaitEventTimeout,
                0,
              ).cast<T>(),
            'TCOD_context_convert_event_coordinates' =>
              ffi.Pointer.fromFunction<_ContextConvertEventCoordinatesNative>(
                _fakeContextConvertEventCoordinates,
                -1,
              ).cast<T>(),
            _ => throw UnsupportedError(
              'Unexpected symbol lookup: $symbolName',
            ),
          };
        },
      );

      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));

      bindingsLibrary.SDL_PumpEvents();
      final pollResult = bindingsLibrary.SDL_PollEvent(event);
      final waitResult = bindingsLibrary.SDL_WaitEvent(event);
      final waitTimeoutResult = bindingsLibrary.SDL_WaitEventTimeout(event, 16);
      final convertResult =
          bindingsLibrary.TCOD_context_convert_event_coordinates(
            ffi.nullptr,
            event,
          );

      expect(pollResult, 1);
      expect(waitResult, 1);
      expect(waitTimeoutResult, 0);
      expect(convertResult, bindings.TCOD_Error.TCOD_E_OK);
      expect(
        lookedUpSymbols,
        equals(<String>[
          'SDL_PumpEvents',
          'SDL_PollEvent',
          'SDL_WaitEvent',
          'SDL_WaitEventTimeout',
          'TCOD_context_convert_event_coordinates',
        ]),
      );
      expect(
        lookedUpSymbols,
        isNot(
          containsAll(<String>[
            'SDL_PeepEvents',
            'SDL_PushEvent',
            'SDL_RegisterEvents',
            'TCOD_sys_process_key_event',
            'TCOD_sys_process_mouse_event',
          ]),
        ),
      );
    });
  });
}

void _fakeSdlPumpEvents() {}

int _fakeSdlPollEvent(ffi.Pointer<bindings.SDL_Event> event) {
  event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
  return 1;
}

int _fakeSdlWaitEvent(ffi.Pointer<bindings.SDL_Event> event) {
  event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
  return 1;
}

int _fakeSdlWaitEventTimeout(
  ffi.Pointer<bindings.SDL_Event> event,
  int timeout,
) {
  return 0;
}

int _fakeContextConvertEventCoordinates(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.SDL_Event> event,
) {
  return bindings.TCOD_Error.TCOD_E_OK.value;
}
