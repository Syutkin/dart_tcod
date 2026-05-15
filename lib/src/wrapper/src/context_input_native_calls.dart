import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../context/src/tcod_context_input.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for SDL input state snapshots.
final class TcodContextInputNativeCalls {
  TcodContextInputNativeCalls(this._bindingsLibrary);

  factory TcodContextInputNativeCalls.forDefaultRuntime() {
    return TcodContextInputNativeCalls(tcodDefaultBindings());
  }

  factory TcodContextInputNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodContextInputNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  void pumpEvents() {
    _bindingsLibrary.SDL_PumpEvents();
  }

  int ticksNs() {
    return _bindingsLibrary.SDL_GetTicksNS();
  }

  TcodKeyboardState keyboardState() {
    pumpEvents();
    return withNativeAllocationScope((scope) {
      final count = scope.allocate<ffi.Int>();
      final state = _bindingsLibrary.SDL_GetKeyboardState(count);
      requireNonNullPointer(
        state,
        operation: 'get keyboard state',
        nativeSymbol: 'SDL_GetKeyboardState',
      );

      final pressedScancodes = <int>[];
      for (var scancode = 0; scancode < count.value; scancode++) {
        if ((state + scancode).value != 0) {
          pressedScancodes.add(scancode);
        }
      }
      return TcodKeyboardState(pressedScancodes: pressedScancodes);
    });
  }

  TcodModifierState modifierState() {
    pumpEvents();
    return TcodModifierState(modifiers: _bindingsLibrary.SDL_GetModState());
  }

  ({double x, double y, int state, int timestampNs}) mouseState() {
    pumpEvents();
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Float>();
      final y = scope.allocate<ffi.Float>();
      final state = _bindingsLibrary.SDL_GetMouseState(x, y);
      final timestampNs = ticksNs();
      return (x: x.value, y: y.value, state: state, timestampNs: timestampNs);
    });
  }
}
