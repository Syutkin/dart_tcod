import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _SdlPumpEventsNative = ffi.Void Function();
typedef _SdlPollEventNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlWaitEventTimeoutNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>, ffi.Int32);
typedef _SdlGetKeyboardStateNative =
    ffi.Pointer<ffi.Bool> Function(ffi.Pointer<ffi.Int>);
typedef _SdlGetModStateNative = bindings.SDL_Keymod Function();
typedef _SdlGetMouseStateNative =
    bindings.SDL_MouseButtonFlags Function(
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );
typedef _SdlGetTicksNsNative = ffi.Uint64 Function();
typedef _ContextConvertEventCoordinatesNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.SDL_Event>,
    );

void main() {
  group('P6 event symbol inventory', () {
    test('only event queue and input state symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);

        return switch (symbolName) {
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
          'SDL_GetKeyboardState' =>
            ffi.Pointer.fromFunction<_SdlGetKeyboardStateNative>(
              _fakeSdlGetKeyboardState,
            ).cast<T>(),
          'SDL_GetModState' => ffi.Pointer.fromFunction<_SdlGetModStateNative>(
            _fakeSdlGetModState,
            0,
          ).cast<T>(),
          'SDL_GetMouseState' =>
            ffi.Pointer.fromFunction<_SdlGetMouseStateNative>(
              _fakeSdlGetMouseState,
              0,
            ).cast<T>(),
          'SDL_GetTicksNS' => ffi.Pointer.fromFunction<_SdlGetTicksNsNative>(
            _fakeSdlGetTicksNs,
            0,
          ).cast<T>(),
          'TCOD_context_convert_event_coordinates' =>
            ffi.Pointer.fromFunction<_ContextConvertEventCoordinatesNative>(
              _fakeContextConvertEventCoordinates,
              -1,
            ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });

      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));

      bindingsLibrary.SDL_PumpEvents();
      final pollResult = bindingsLibrary.SDL_PollEvent(event);
      final waitResult = bindingsLibrary.SDL_WaitEvent(event);
      final waitTimeoutResult = bindingsLibrary.SDL_WaitEventTimeout(event, 16);
      final keyboardCount = pkg_ffi.calloc<ffi.Int>();
      final mouseX = pkg_ffi.calloc<ffi.Float>();
      final mouseY = pkg_ffi.calloc<ffi.Float>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(keyboardCount)
          ..free(mouseX)
          ..free(mouseY);
      });
      final keyboardState = bindingsLibrary.SDL_GetKeyboardState(keyboardCount);
      final modifierState = bindingsLibrary.SDL_GetModState();
      final mouseState = bindingsLibrary.SDL_GetMouseState(mouseX, mouseY);
      final ticksNs = bindingsLibrary.SDL_GetTicksNS();
      final convertResult =
          bindingsLibrary.TCOD_context_convert_event_coordinates(
            ffi.nullptr,
            event,
          );

      expect(pollResult, isTrue);
      expect(waitResult, isTrue);
      expect(waitTimeoutResult, isFalse);
      expect(keyboardState, isNot(ffi.nullptr));
      expect(keyboardCount.value, 2);
      expect(modifierState, 0x0001);
      expect(mouseState, 1);
      expect(ticksNs, 123);
      expect(convertResult, bindings.TCOD_Error.TCOD_E_OK);
      expect(
        lookedUpSymbols,
        equals(<String>[
          'SDL_PumpEvents',
          'SDL_PollEvent',
          'SDL_WaitEvent',
          'SDL_WaitEventTimeout',
          'SDL_GetKeyboardState',
          'SDL_GetModState',
          'SDL_GetMouseState',
          'SDL_GetTicksNS',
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

bool _fakeSdlPollEvent(ffi.Pointer<bindings.SDL_Event> event) {
  event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
  return true;
}

bool _fakeSdlWaitEvent(ffi.Pointer<bindings.SDL_Event> event) {
  event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
  return true;
}

bool _fakeSdlWaitEventTimeout(
  ffi.Pointer<bindings.SDL_Event> event,
  int timeout,
) {
  return false;
}

ffi.Pointer<ffi.Bool> _fakeSdlGetKeyboardState(ffi.Pointer<ffi.Int> count) {
  count.value = 2;
  return ffi.Pointer<ffi.Bool>.fromAddress(0x1000);
}

int _fakeSdlGetModState() {
  return 0x0001;
}

int _fakeSdlGetMouseState(ffi.Pointer<ffi.Float> x, ffi.Pointer<ffi.Float> y) {
  x.value = 10;
  y.value = 20;
  return 1;
}

int _fakeSdlGetTicksNs() {
  return 123;
}

int _fakeContextConvertEventCoordinates(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.SDL_Event> event,
) {
  return bindings.TCOD_Error.TCOD_E_OK.value;
}
