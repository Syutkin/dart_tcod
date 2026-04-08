import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../wrapper/wrapper.dart';

typedef CreateNativeConsoleCallback =
    ffi.Pointer<bindings.TCOD_Console> Function({
      required int width,
      required int height,
    });
typedef DeleteNativeConsoleCallback =
    void Function(ffi.Pointer<bindings.TCOD_Console> nativeConsole);
typedef ClearNativeConsoleCallback = void Function();
typedef SetNativeConsoleCharCallback =
    void Function(int x, int y, int codePoint);
typedef SetNativeConsoleColorCallback =
    void Function(int x, int y, TcodColor color);
typedef PutNativeConsoleCharExCallback =
    void Function(
      int x,
      int y,
      int codePoint,
      TcodColor foreground,
      TcodColor background,
    );

/// Safe owner for a native libtcod console.
final class TcodConsole extends OwnedNativeResource {
  TcodConsole._(
    this.width,
    this.height,
    this._nativeConsole,
    this._deleteNativeConsole,
    this._clearNativeConsole,
    this._setNativeChar,
    this._setNativeForeground,
    this._setNativeBackground,
    this._putNativeCharEx,
  );

  factory TcodConsole.create({required int width, required int height}) {
    final nativeCalls = TcodConsoleNativeCalls.forDefaultRuntime();
    return _createTcodConsole(
      nativeCalls: nativeCalls,
      width: width,
      height: height,
      createNativeConsole: ({required int width, required int height}) {
        return nativeCalls.createConsole(width: width, height: height);
      },
      deleteNativeConsole: nativeCalls.deleteConsole,
    );
  }

  final int width;
  final int height;
  ffi.Pointer<bindings.TCOD_Console> _nativeConsole;
  final DeleteNativeConsoleCallback _deleteNativeConsole;
  final ClearNativeConsoleCallback _clearNativeConsole;
  final SetNativeConsoleCharCallback _setNativeChar;
  final SetNativeConsoleColorCallback _setNativeForeground;
  final SetNativeConsoleColorCallback _setNativeBackground;
  final PutNativeConsoleCharExCallback _putNativeCharEx;

  void clear() {
    ensureNotDisposed('clear');
    _clearNativeConsole();
  }

  void setChar(int x, int y, int codePoint) {
    ensureNotDisposed('setChar');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _requireNonNegativeCodePoint(codePoint);
    _setNativeChar(x, y, codePoint);
  }

  void setForeground(int x, int y, TcodColor color) {
    ensureNotDisposed('setForeground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _setNativeForeground(x, y, color);
  }

  void setBackground(int x, int y, TcodColor color) {
    ensureNotDisposed('setBackground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _setNativeBackground(x, y, color);
  }

  void putCharEx(
    int x,
    int y,
    int codePoint,
    TcodColor foreground,
    TcodColor background,
  ) {
    ensureNotDisposed('putCharEx');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _requireNonNegativeCodePoint(codePoint);
    _putNativeCharEx(x, y, codePoint, foreground, background);
  }

  @override
  void disposeResource() {
    final nativeConsole = _nativeConsole;
    _nativeConsole = ffi.nullptr;
    _deleteNativeConsole(nativeConsole);
  }
}

TcodConsole createTcodConsoleForTest({
  required int width,
  required int height,
  required CreateNativeConsoleCallback createNativeConsole,
  required DeleteNativeConsoleCallback deleteNativeConsole,
  ClearNativeConsoleCallback clearNativeConsole = _noopClearNativeConsole,
  SetNativeConsoleCharCallback setNativeChar = _noopSetNativeChar,
  SetNativeConsoleColorCallback setNativeForeground = _noopSetNativeForeground,
  SetNativeConsoleColorCallback setNativeBackground = _noopSetNativeBackground,
  PutNativeConsoleCharExCallback putNativeCharEx = _noopPutNativeCharEx,
}) {
  return _createTcodConsole(
    width: width,
    height: height,
    createNativeConsole: createNativeConsole,
    deleteNativeConsole: deleteNativeConsole,
    clearNativeConsole: clearNativeConsole,
    setNativeChar: setNativeChar,
    setNativeForeground: setNativeForeground,
    setNativeBackground: setNativeBackground,
    putNativeCharEx: putNativeCharEx,
  );
}

TcodConsole _createTcodConsole({
  TcodConsoleNativeCalls? nativeCalls,
  required int width,
  required int height,
  required CreateNativeConsoleCallback createNativeConsole,
  required DeleteNativeConsoleCallback deleteNativeConsole,
  ClearNativeConsoleCallback? clearNativeConsole,
  SetNativeConsoleCharCallback? setNativeChar,
  SetNativeConsoleColorCallback? setNativeForeground,
  SetNativeConsoleColorCallback? setNativeBackground,
  PutNativeConsoleCharExCallback? putNativeCharEx,
}) {
  _requirePositiveDimension(width, 'width');
  _requirePositiveDimension(height, 'height');

  final nativeConsole = createNativeConsole(width: width, height: height);
  return TcodConsole._(
    width,
    height,
    nativeConsole,
    deleteNativeConsole,
    clearNativeConsole ?? (() => nativeCalls!.clearConsole(nativeConsole)),
    setNativeChar ??
        ((x, y, codePoint) =>
            nativeCalls!.setChar(nativeConsole, x, y, codePoint)),
    setNativeForeground ??
        ((x, y, color) =>
            nativeCalls!.setForeground(nativeConsole, x, y, color)),
    setNativeBackground ??
        ((x, y, color) =>
            nativeCalls!.setBackground(nativeConsole, x, y, color)),
    putNativeCharEx ??
        ((x, y, codePoint, foreground, background) => nativeCalls!.putCharEx(
          nativeConsole,
          x,
          y,
          codePoint,
          foreground,
          background,
        )),
  );
}

ffi.Pointer<bindings.TCOD_Console> nativeConsoleHandleForContext(
  TcodConsole console, {
  required String operation,
}) {
  console.ensureNotDisposed(operation);
  return console._nativeConsole;
}

void _noopClearNativeConsole() {}

void _noopSetNativeChar(int x, int y, int codePoint) {}

void _noopSetNativeForeground(int x, int y, TcodColor color) {}

void _noopSetNativeBackground(int x, int y, TcodColor color) {}

void _noopPutNativeCharEx(
  int x,
  int y,
  int codePoint,
  TcodColor foreground,
  TcodColor background,
) {}

void _requirePositiveDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void _requireCoordinates({
  required int width,
  required int height,
  required int x,
  required int y,
}) {
  if (x < 0 || x >= width) {
    throw RangeError.range(x, 0, width - 1, 'x');
  }
  if (y < 0 || y >= height) {
    throw RangeError.range(y, 0, height - 1, 'y');
  }
}

void _requireNonNegativeCodePoint(int codePoint) {
  if (codePoint < 0) {
    throw RangeError.range(codePoint, 0, null, 'codePoint');
  }
}
