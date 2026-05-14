import 'dart:convert';
import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../console/src/tcod_console_options.dart';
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
    _putRgb(
      console: console,
      x: x,
      y: y,
      foreground: color,
      foregroundName: 'color',
    );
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
    _putRgb(
      console: console,
      x: x,
      y: y,
      background: color,
      backgroundName: 'color',
    );
  }

  int getChar(ffi.Pointer<bindings.TCOD_Console> console, int x, int y) {
    requireNonNullPointer(
      console,
      operation: 'get console char',
      nativeSymbol: 'TCOD_console_get_char',
    );
    return _bindingsLibrary.TCOD_console_get_char(console, x, y);
  }

  TcodColor getForeground(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
  ) {
    requireNonNullPointer(
      console,
      operation: 'get console foreground',
      nativeSymbol: 'TCOD_console_get_char_foreground',
    );
    return _fromNativeColor(
      _bindingsLibrary.TCOD_console_get_char_foreground(console, x, y),
    );
  }

  TcodColor getBackground(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
  ) {
    requireNonNullPointer(
      console,
      operation: 'get console background',
      nativeSymbol: 'TCOD_console_get_char_background',
    );
    return _fromNativeColor(
      _bindingsLibrary.TCOD_console_get_char_background(console, x, y),
    );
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

  void print(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    String text, {
    TcodColor? foreground,
    TcodColor? background,
    TcodTextAlignment alignment = TcodTextAlignment.left,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'print console text',
      nativeSymbol: 'TCOD_console_printn',
    );
    withNativeAllocationScope((scope) {
      final textPointer = scope.allocateUtf8(text);
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_printn(
          console,
          x,
          y,
          _utf8ByteLength(text),
          textPointer,
          _toNativeColorPointer(scope, foreground, argumentName: 'foreground'),
          _toNativeColorPointer(scope, background, argumentName: 'background'),
          backgroundFlag.nativeValue,
          alignment.nativeValue,
        ),
        operation: 'print console text',
        nativeSymbol: 'TCOD_console_printn',
      );
    });
  }

  int printRect(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int width,
    int height,
    String text, {
    TcodColor? foreground,
    TcodColor? background,
    TcodTextAlignment alignment = TcodTextAlignment.left,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'print console text in rect',
      nativeSymbol: 'TCOD_console_printn_rect',
    );
    return withNativeAllocationScope((scope) {
      final textPointer = scope.allocateUtf8(text);
      return callAndRequireNonNegativeResult(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_printn_rect(
          console,
          x,
          y,
          width,
          height,
          _utf8ByteLength(text),
          textPointer,
          _toNativeColorPointer(scope, foreground, argumentName: 'foreground'),
          _toNativeColorPointer(scope, background, argumentName: 'background'),
          backgroundFlag.nativeValue,
          alignment.nativeValue,
        ),
        operation: 'print console text in rect',
        nativeSymbol: 'TCOD_console_printn_rect',
      );
    });
  }

  int getHeightRect(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int width,
    int height,
    String text,
  ) {
    requireNonNullPointer(
      console,
      operation: 'measure console text height',
      nativeSymbol: 'TCOD_console_get_height_rect_n',
    );
    return withNativeAllocationScope((scope) {
      final textPointer = scope.allocateUtf8(text);
      return callAndRequireNonNegativeResult(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_get_height_rect_n(
          console,
          x,
          y,
          width,
          height,
          _utf8ByteLength(text),
          textPointer,
        ),
        operation: 'measure console text height',
        nativeSymbol: 'TCOD_console_get_height_rect_n',
      );
    });
  }

  void drawRect(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int width,
    int height, {
    int codePoint = 0,
    TcodColor? foreground,
    TcodColor? background,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'draw console rect',
      nativeSymbol: 'TCOD_console_draw_rect_rgb',
    );
    withNativeAllocationScope((scope) {
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_draw_rect_rgb(
          console,
          x,
          y,
          width,
          height,
          codePoint,
          _toNativeColorPointer(scope, foreground, argumentName: 'foreground'),
          _toNativeColorPointer(scope, background, argumentName: 'background'),
          backgroundFlag.nativeValue,
        ),
        operation: 'draw console rect',
        nativeSymbol: 'TCOD_console_draw_rect_rgb',
      );
    });
  }

  void drawFrame(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int width,
    int height, {
    TcodFrameDecoration? decoration,
    String? title,
    TcodColor? foreground,
    TcodColor? background,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
    bool clear = true,
  }) {
    requireNonNullPointer(
      console,
      operation: 'draw console frame',
      nativeSymbol: 'TCOD_console_draw_frame_rgb',
    );
    withNativeAllocationScope((scope) {
      final decorationPointer = _toNativeFrameDecorationPointer(
        scope,
        decoration,
      );
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_draw_frame_rgb(
          console,
          x,
          y,
          width,
          height,
          decorationPointer,
          _toNativeColorPointer(scope, foreground, argumentName: 'foreground'),
          _toNativeColorPointer(scope, background, argumentName: 'background'),
          backgroundFlag.nativeValue,
          clear,
        ),
        operation: 'draw console frame',
        nativeSymbol: 'TCOD_console_draw_frame_rgb',
      );

      final titleBanner = _frameTitleBanner(title, width);
      if (titleBanner == null) {
        return;
      }

      final titlePointer = scope.allocateUtf8(titleBanner);
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_console_printn(
          console,
          x + (width ~/ 2),
          y,
          _utf8ByteLength(titleBanner),
          titlePointer,
          _toNativeColorPointer(scope, foreground, argumentName: 'foreground'),
          _toNativeColorPointer(scope, background, argumentName: 'background'),
          backgroundFlag.nativeValue,
          TcodTextAlignment.center.nativeValue,
        ),
        operation: 'print console frame title',
        nativeSymbol: 'TCOD_console_printn',
      );
    });
  }

  void rect(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int width,
    int height, {
    bool clear = true,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'draw console legacy rect',
      nativeSymbol: 'TCOD_console_rect',
    );
    _bindingsLibrary.TCOD_console_rect(
      console,
      x,
      y,
      width,
      height,
      clear,
      backgroundFlag.nativeValue,
    );
  }

  void hLine(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int length, {
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'draw console horizontal line',
      nativeSymbol: 'TCOD_console_hline',
    );
    _bindingsLibrary.TCOD_console_hline(
      console,
      x,
      y,
      length,
      backgroundFlag.nativeValue,
    );
  }

  void vLine(
    ffi.Pointer<bindings.TCOD_Console> console,
    int x,
    int y,
    int length, {
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    requireNonNullPointer(
      console,
      operation: 'draw console vertical line',
      nativeSymbol: 'TCOD_console_vline',
    );
    _bindingsLibrary.TCOD_console_vline(
      console,
      x,
      y,
      length,
      backgroundFlag.nativeValue,
    );
  }

  void blit({
    required ffi.Pointer<bindings.TCOD_Console> source,
    required ffi.Pointer<bindings.TCOD_Console> destination,
    required int sourceX,
    required int sourceY,
    required int width,
    required int height,
    required int destinationX,
    required int destinationY,
    required double foregroundAlpha,
    required double backgroundAlpha,
  }) {
    requireNonNullPointer(
      source,
      operation: 'blit console',
      nativeSymbol: 'TCOD_console_blit',
    );
    requireNonNullPointer(
      destination,
      operation: 'blit console',
      nativeSymbol: 'TCOD_console_blit',
    );
    _bindingsLibrary.TCOD_console_blit(
      source,
      sourceX,
      sourceY,
      width,
      height,
      destination,
      destinationX,
      destinationY,
      foregroundAlpha,
      backgroundAlpha,
    );
  }

  void blitWithKeyColor({
    required ffi.Pointer<bindings.TCOD_Console> source,
    required ffi.Pointer<bindings.TCOD_Console> destination,
    required int sourceX,
    required int sourceY,
    required int width,
    required int height,
    required int destinationX,
    required int destinationY,
    required double foregroundAlpha,
    required double backgroundAlpha,
    required TcodColor keyColor,
  }) {
    requireNonNullPointer(
      source,
      operation: 'blit console with key color',
      nativeSymbol: 'TCOD_console_blit_key_color',
    );
    requireNonNullPointer(
      destination,
      operation: 'blit console with key color',
      nativeSymbol: 'TCOD_console_blit_key_color',
    );
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_blit_key_color(
        source,
        sourceX,
        sourceY,
        width,
        height,
        destination,
        destinationX,
        destinationY,
        foregroundAlpha,
        backgroundAlpha,
        _toNativeColorPointer(scope, keyColor, argumentName: 'keyColor'),
      );
    });
  }

  static TcodColor _fromNativeColor(bindings.TCOD_ColorRGB color) {
    return TcodColor(r: color.r, g: color.g, b: color.b);
  }

  void _putRgb({
    required ffi.Pointer<bindings.TCOD_Console> console,
    required int x,
    required int y,
    int codePoint = 0,
    TcodColor? foreground,
    TcodColor? background,
    String foregroundName = 'foreground',
    String backgroundName = 'background',
  }) {
    withNativeAllocationScope((scope) {
      _bindingsLibrary.TCOD_console_put_rgb(
        console,
        x,
        y,
        codePoint,
        _toNativeColorPointer(scope, foreground, argumentName: foregroundName),
        _toNativeColorPointer(scope, background, argumentName: backgroundName),
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
      );
    });
  }

  static int _utf8ByteLength(String value) => utf8.encode(value).length;

  static String? _frameTitleBanner(String? title, int width) {
    if (title == null || title.isEmpty || width <= 2) {
      return null;
    }

    final truncatedBanner = _truncateUtf8ToMaxBytes(title, width - 2);
    if (truncatedBanner.isEmpty) {
      return null;
    }
    return truncatedBanner;
  }

  static ffi.Pointer<ffi.Int> _toNativeFrameDecorationPointer(
    NativeAllocationScope scope,
    TcodFrameDecoration? decoration,
  ) {
    if (decoration == null) {
      return ffi.nullptr;
    }

    final codePoints = decoration.codePoints;
    final pointer = scope.allocateArray<ffi.Int>(codePoints.length);
    for (var index = 0; index < codePoints.length; index += 1) {
      pointer[index] = codePoints[index];
    }
    return pointer;
  }

  static String _truncateUtf8ToMaxBytes(String value, int maxBytes) {
    if (maxBytes <= 0 || _utf8ByteLength(value) <= maxBytes) {
      return maxBytes <= 0 ? '' : value;
    }

    final buffer = StringBuffer();
    var usedBytes = 0;
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final charBytes = _utf8ByteLength(char);
      if (usedBytes + charBytes > maxBytes) {
        break;
      }
      buffer.write(char);
      usedBytes += charBytes;
    }
    return buffer.toString();
  }

  static ffi.Pointer<bindings.TCOD_ColorRGB> _toNativeColorPointer(
    NativeAllocationScope scope,
    TcodColor? color, {
    required String argumentName,
  }) {
    if (color == null) {
      return ffi.nullptr;
    }

    requireValidTcodColor(color, argumentName);
    final nativeColor = scope.allocate<bindings.TCOD_ColorRGB>();
    nativeColor.ref
      ..r = color.r
      ..g = color.g
      ..b = color.b;
    return nativeColor;
  }
}
