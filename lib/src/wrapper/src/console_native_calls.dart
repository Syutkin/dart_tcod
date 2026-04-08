import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for console create/delete calls.
final class TcodConsoleNativeCalls {
  TcodConsoleNativeCalls(this._bindingsLibrary);

  factory TcodConsoleNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodConsoleNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Console> createConsole({
    required int width,
    required int height,
  }) {
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_console_new(width, height),
      operation: 'create console',
      nativeSymbol: 'TCOD_console_new',
      fallbackMessage: 'Console allocation returned NULL.',
    );
  }

  void deleteConsole(ffi.Pointer<bindings.TCOD_Console> console) {
    requireNonNullPointer(
      console,
      operation: 'delete console',
      nativeSymbol: 'TCOD_console_delete',
    );
    _bindingsLibrary.TCOD_console_delete(console);
  }
}
