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
      nativeSymbol: 'TCOD_console_put_rgb',
    );
    _putRgb(console: console, x: x, y: y, codePoint: codePoint);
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
      nativeSymbol: 'TCOD_console_put_rgb',
    );
    _putRgb(console: console, x: x, y: y, foreground: color);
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
      nativeSymbol: 'TCOD_console_put_rgb',
    );
    _putRgb(console: console, x: x, y: y, background: color);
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
      nativeSymbol: 'TCOD_console_put_rgb',
    );
    _putRgb(
      console: console,
      x: x,
      y: y,
      codePoint: codePoint,
      foreground: foreground,
      background: background,
    );
  }

  void _putRgb({
    required ffi.Pointer<bindings.TCOD_Console> console,
    required int x,
    required int y,
    int codePoint = 0,
    TcodColor? foreground,
    TcodColor? background,
  }) {
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_put_rgb(
        console,
        x,
        y,
        codePoint,
        _toNativeColorPointer(scope, foreground),
        _toNativeColorPointer(scope, background),
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
      );
    });
  }

  static ffi.Pointer<bindings.TCOD_color_t> _toNativeColorPointer(
    NativeAllocationScope scope,
    TcodColor? color,
  ) {
    if (color == null) {
      return ffi.nullptr;
    }

    final nativeColor = scope.allocate<bindings.TCOD_ColorRGB>();
    nativeColor.ref
      ..r = color.r
      ..g = color.g
      ..b = color.b;
    return nativeColor.cast<bindings.TCOD_color_t>();
  }
}
