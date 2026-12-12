import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _SdlPumpEventsNative = ffi.Void Function();
typedef _SdlGetKeyboardStateNative =
    ffi.Pointer<ffi.Bool> Function(ffi.Pointer<ffi.Int>);
typedef _SdlGetModStateNative = bindings.SDL_Keymod Function();
typedef _SdlGetMouseStateNative =
    bindings.SDL_MouseButtonFlags Function(
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );
typedef _SdlGetTicksNsNative = ffi.Uint64 Function();

final List<String> _lookedUpSymbols = <String>[];
ffi.Pointer<ffi.Bool> _keyboardStatePointer = ffi.nullptr;
int _keyboardStateCount = 0;
int _pumpEventsCalls = 0;
ffi.Pointer<ffi.Int>? _capturedKeyboardCountPointer;
int? _capturedKeyboardCountValue;
int _modifierState = 0;
ffi.Pointer<ffi.Float>? _capturedMouseXPointer;
ffi.Pointer<ffi.Float>? _capturedMouseYPointer;
double _mouseX = 0;
double _mouseY = 0;
int _mouseState = 0;
int _ticksNs = 0;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodContextInputNativeCalls', () {
    test('keyboardState pumps events and copies pressed scancodes', () {
      _installKeyboardState([false, true, false, true, true]);
      final calls = TcodContextInputNativeCalls(_fakeBindings());

      final state = calls.keyboardState();
      (_keyboardStatePointer + 1).value = false;

      expect(_pumpEventsCalls, 1);
      expect(_capturedKeyboardCountPointer, isNotNull);
      expect(_capturedKeyboardCountValue, 5);
      expect(state.pressedScancodes, <int>[1, 3, 4]);
      expect(state.isScancodePressed(1), isTrue);
      expect(state.isScancodePressed(2), isFalse);
      expect(
        _lookedUpSymbols,
        containsAll(<String>['SDL_PumpEvents', 'SDL_GetKeyboardState']),
      );
    });

    test('keyboardState rejects a null SDL state pointer', () {
      final calls = TcodContextInputNativeCalls(_fakeBindings());

      expect(() => calls.keyboardState(), throwsA(isA<ArgumentError>()));
      expect(_pumpEventsCalls, 1);
    });

    test('modifierState pumps events and returns modifier snapshot', () {
      _modifierState = TcodKeyModifier.leftShift | TcodKeyModifier.rightAlt;
      final calls = TcodContextInputNativeCalls(_fakeBindings());

      final state = calls.modifierState();

      expect(_pumpEventsCalls, 1);
      expect(state.modifiers, _modifierState);
      expect(state.hasShift, isTrue);
      expect(state.hasAlt, isTrue);
      expect(
        _lookedUpSymbols,
        containsAll(<String>['SDL_PumpEvents', 'SDL_GetModState']),
      );
    });

    test(
      'mouseState pumps events and marshals position, buttons, and time',
      () {
        _mouseX = 12.5;
        _mouseY = -4.25;
        _mouseState = TcodMouseButton.left.mask | TcodMouseButton.x2.mask;
        _ticksNs = 987654321;
        final calls = TcodContextInputNativeCalls(_fakeBindings());

        final state = calls.mouseState();

        expect(_pumpEventsCalls, 1);
        expect(_capturedMouseXPointer, isNotNull);
        expect(_capturedMouseYPointer, isNotNull);
        expect(state.x, closeTo(12.5, 0.0001));
        expect(state.y, closeTo(-4.25, 0.0001));
        expect(state.state, _mouseState);
        expect(state.timestampNs, 987654321);
        expect(
          _lookedUpSymbols,
          containsAll(<String>[
            'SDL_PumpEvents',
            'SDL_GetMouseState',
            'SDL_GetTicksNS',
          ]),
        );
      },
    );
  });
}

bindings.TcodBindings _fakeBindings() {
  return bindings.TcodBindings.fromLookup(<T extends ffi.NativeType>(
    String symbolName,
  ) {
    _lookedUpSymbols.add(symbolName);
    return switch (symbolName) {
      'SDL_PumpEvents' => ffi.Pointer.fromFunction<_SdlPumpEventsNative>(
        _fakeSdlPumpEvents,
      ).cast<T>(),
      'SDL_GetKeyboardState' =>
        ffi.Pointer.fromFunction<_SdlGetKeyboardStateNative>(
          _fakeSdlGetKeyboardState,
        ).cast<T>(),
      'SDL_GetModState' => ffi.Pointer.fromFunction<_SdlGetModStateNative>(
        _fakeSdlGetModState,
        0,
      ).cast<T>(),
      'SDL_GetMouseState' => ffi.Pointer.fromFunction<_SdlGetMouseStateNative>(
        _fakeSdlGetMouseState,
        0,
      ).cast<T>(),
      'SDL_GetTicksNS' => ffi.Pointer.fromFunction<_SdlGetTicksNsNative>(
        _fakeSdlGetTicksNs,
        0,
      ).cast<T>(),
      _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
    };
  });
}

void _fakeSdlPumpEvents() {
  _pumpEventsCalls++;
}

ffi.Pointer<ffi.Bool> _fakeSdlGetKeyboardState(ffi.Pointer<ffi.Int> count) {
  _capturedKeyboardCountPointer = count;
  if (count != ffi.nullptr) {
    count.value = _keyboardStateCount;
    _capturedKeyboardCountValue = count.value;
  }
  return _keyboardStatePointer;
}

int _fakeSdlGetModState() {
  return _modifierState;
}

int _fakeSdlGetMouseState(ffi.Pointer<ffi.Float> x, ffi.Pointer<ffi.Float> y) {
  _capturedMouseXPointer = x;
  _capturedMouseYPointer = y;
  x.value = _mouseX;
  y.value = _mouseY;
  return _mouseState;
}

int _fakeSdlGetTicksNs() {
  return _ticksNs;
}

void _installKeyboardState(List<bool> values) {
  _keyboardStatePointer = pkg_ffi.calloc<ffi.Bool>(values.length);
  _keyboardStateCount = values.length;
  for (var index = 0; index < values.length; index++) {
    (_keyboardStatePointer + index).value = values[index];
  }
}

void _resetFakeState() {
  if (_keyboardStatePointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_keyboardStatePointer);
  }
  _lookedUpSymbols.clear();
  _keyboardStatePointer = ffi.nullptr;
  _keyboardStateCount = 0;
  _pumpEventsCalls = 0;
  _capturedKeyboardCountPointer = null;
  _capturedKeyboardCountValue = null;
  _modifierState = 0;
  _capturedMouseXPointer = null;
  _capturedMouseYPointer = null;
  _mouseX = 0;
  _mouseY = 0;
  _mouseState = 0;
  _ticksNs = 0;
}
