import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for console create/delete calls.
final class TcodConsoleNativeCalls {
  TcodConsoleNativeCalls(this._bindingsLibrary);

  factory TcodConsoleNativeCalls.forDefaultRuntime() {
    return TcodConsoleNativeCalls(tcodDefaultBindings());
  }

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

  void clearConsole(ffi.Pointer<bindings.TCOD_Console> console) {
    requireNonNullPointer(
      console,
      operation: 'clear console',
      nativeSymbol: 'TCOD_console_clear',
    );
    _bindingsLibrary.TCOD_console_clear(console);
  }

  void setChar(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int codePoint,
  ) {
    requireNonNullPointer(
      console,
      operation: 'set console char',
      nativeSymbol: 'TCOD_console_set_char',
    );
    _bindingsLibrary.TCOD_console_set_char(console, x, y, codePoint);
  }

  void setForeground(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    TcodColor color,
  ) {
    requireNonNullPointer(
      console,
      operation: 'set console foreground',
      nativeSymbol: 'TCOD_console_set_char_foreground',
    );
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_set_char_foreground(
        console,
        x,
        y,
        _toNativeColor(scope, color),
      );
    });
  }

  void setBackground(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    TcodColor color,
  ) {
    requireNonNullPointer(
      console,
      operation: 'set console background',
      nativeSymbol: 'TCOD_console_set_char_background',
    );
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_set_char_background(
        console,
        x,
        y,
        _toNativeColor(scope, color),
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
      );
    });
  }

  void putCharEx(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int codePoint,
    TcodColor foreground,
    TcodColor background,
  ) {
    requireNonNullPointer(
      console,
      operation: 'put console char with colors',
      nativeSymbol: 'TCOD_console_put_char_ex',
    );
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_put_char_ex(
        console,
        x,
        y,
        codePoint,
        _toNativeColor(scope, foreground),
        _toNativeColor(scope, background),
      );
    });
  }

  static bindings.TCOD_color_t _toNativeColor(
    NativeAllocationScope scope,
    TcodColor color,
  ) {
    final nativeColor = scope.allocate<bindings.TCOD_ColorRGB>();
    nativeColor.ref
      ..r = color.r
      ..g = color.g
      ..b = color.b;
    return nativeColor.ref;
  }
}
