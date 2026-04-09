import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_console_options.dart';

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
typedef PrintNativeConsoleTextCallback =
    void Function(
      int x,
      int y,
      String text, {
      TcodColor? foreground,
      TcodColor? background,
      TcodTextAlignment alignment,
      TcodBackgroundFlag backgroundFlag,
    });
typedef PrintRectNativeConsoleTextCallback =
    int Function(
      int x,
      int y,
      int width,
      int height,
      String text, {
      TcodColor? foreground,
      TcodColor? background,
      TcodTextAlignment alignment,
      TcodBackgroundFlag backgroundFlag,
    });
typedef GetHeightRectNativeConsoleTextCallback =
    int Function(int x, int y, int width, int height, String text);
typedef DrawRectNativeConsoleCallback =
    void Function(
      int x,
      int y,
      int width,
      int height, {
      int codePoint,
      TcodColor? foreground,
      TcodColor? background,
      TcodBackgroundFlag backgroundFlag,
    });
typedef DrawFrameNativeConsoleCallback =
    void Function(
      int x,
      int y,
      int width,
      int height, {
      String? title,
      TcodColor? foreground,
      TcodColor? background,
      TcodBackgroundFlag backgroundFlag,
      bool clear,
    });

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
    this._printNativeText,
    this._printRectNativeText,
    this._getHeightRectNativeText,
    this._drawNativeRect,
    this._drawNativeFrame,
  );

  /// Create a new console with the given tile [width] and [height].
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
  final PrintNativeConsoleTextCallback _printNativeText;
  final PrintRectNativeConsoleTextCallback _printRectNativeText;
  final GetHeightRectNativeConsoleTextCallback _getHeightRectNativeText;
  final DrawRectNativeConsoleCallback _drawNativeRect;
  final DrawFrameNativeConsoleCallback _drawNativeFrame;

  /// Clear this console to its default colors and the space character.
  void clear() {
    ensureNotDisposed('clear');
    _clearNativeConsole();
  }

  /// Change the character on the tile at [x], [y] without changing its colors.
  void setChar(int x, int y, int codePoint) {
    ensureNotDisposed('setChar');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _requireNonNegativeCodePoint(codePoint);
    _setNativeChar(x, y, codePoint);
  }

  /// Change the foreground color of the tile at [x], [y].
  void setForeground(int x, int y, TcodColor color) {
    ensureNotDisposed('setForeground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    requireValidTcodColor(color, 'color');
    _setNativeForeground(x, y, color);
  }

  /// Blend the background color of the tile at [x], [y].
  void setBackground(int x, int y, TcodColor color) {
    ensureNotDisposed('setBackground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    requireValidTcodColor(color, 'color');
    _setNativeBackground(x, y, color);
  }

  /// Draw [codePoint] at [x], [y] with explicit [foreground] and [background].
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
    requireValidTcodColor(foreground, 'foreground');
    requireValidTcodColor(background, 'background');
    _putNativeCharEx(x, y, codePoint, foreground, background);
  }

  /// Print [text] at [x], [y] using the provided colors and alignment.
  void print(
    int x,
    int y,
    String text, {
    TcodColor? foreground,
    TcodColor? background,
    TcodTextAlignment alignment = TcodTextAlignment.left,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    ensureNotDisposed('print');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    requireValidOptionalTcodColor(foreground, 'foreground');
    requireValidOptionalTcodColor(background, 'background');
    _printNativeText(
      x,
      y,
      text,
      foreground: foreground,
      background: background,
      alignment: alignment,
      backgroundFlag: backgroundFlag,
    );
  }

  /// Print [text] inside the given bounding box and return the wrapped height.
  int printRect(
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
    ensureNotDisposed('printRect');
    _requireCoordinates(width: this.width, height: this.height, x: x, y: y);
    _requireNonNegativeDimension(width, 'width');
    _requireNonNegativeDimension(height, 'height');
    requireValidOptionalTcodColor(foreground, 'foreground');
    requireValidOptionalTcodColor(background, 'background');
    return _printRectNativeText(
      x,
      y,
      width,
      height,
      text,
      foreground: foreground,
      background: background,
      alignment: alignment,
      backgroundFlag: backgroundFlag,
    );
  }

  /// Return the wrapped height of [text] for the given bounding box.
  int getHeightRect(int x, int y, int width, int height, String text) {
    ensureNotDisposed('getHeightRect');
    _requireCoordinates(width: this.width, height: this.height, x: x, y: y);
    _requireNonNegativeDimension(width, 'width');
    _requireNonNegativeDimension(height, 'height');
    return _getHeightRectNativeText(x, y, width, height, text);
  }

  /// Draw a rectangle on this console using the given shape and colors.
  void drawRect(
    int x,
    int y,
    int width,
    int height, {
    int codePoint = 0,
    TcodColor? foreground,
    TcodColor? background,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    ensureNotDisposed('drawRect');
    _requireCoordinates(width: this.width, height: this.height, x: x, y: y);
    _requirePositiveDimension(width, 'width');
    _requirePositiveDimension(height, 'height');
    _requireNonNegativeCodePoint(codePoint);
    requireValidOptionalTcodColor(foreground, 'foreground');
    requireValidOptionalTcodColor(background, 'background');
    _drawNativeRect(
      x,
      y,
      width,
      height,
      codePoint: codePoint,
      foreground: foreground,
      background: background,
      backgroundFlag: backgroundFlag,
    );
  }

  /// Draw a decorated frame on this console.
  void drawFrame(
    int x,
    int y,
    int width,
    int height, {
    String? title,
    TcodColor? foreground,
    TcodColor? background,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
    bool clear = true,
  }) {
    ensureNotDisposed('drawFrame');
    _requireCoordinates(width: this.width, height: this.height, x: x, y: y);
    _requirePositiveDimension(width, 'width');
    _requirePositiveDimension(height, 'height');
    requireValidOptionalTcodColor(foreground, 'foreground');
    requireValidOptionalTcodColor(background, 'background');
    _drawNativeFrame(
      x,
      y,
      width,
      height,
      title: title,
      foreground: foreground,
      background: background,
      backgroundFlag: backgroundFlag,
      clear: clear,
    );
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
  PrintNativeConsoleTextCallback printNativeText = _noopPrintNativeText,
  PrintRectNativeConsoleTextCallback printRectNativeText =
      _noopPrintRectNativeText,
  GetHeightRectNativeConsoleTextCallback getHeightRectNativeText =
      _noopGetHeightRectNativeText,
  DrawRectNativeConsoleCallback drawNativeRect = _noopDrawNativeRect,
  DrawFrameNativeConsoleCallback drawNativeFrame = _noopDrawNativeFrame,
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
    printNativeText: printNativeText,
    printRectNativeText: printRectNativeText,
    getHeightRectNativeText: getHeightRectNativeText,
    drawNativeRect: drawNativeRect,
    drawNativeFrame: drawNativeFrame,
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
  PrintNativeConsoleTextCallback? printNativeText,
  PrintRectNativeConsoleTextCallback? printRectNativeText,
  GetHeightRectNativeConsoleTextCallback? getHeightRectNativeText,
  DrawRectNativeConsoleCallback? drawNativeRect,
  DrawFrameNativeConsoleCallback? drawNativeFrame,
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
    printNativeText ??
        ((
          x,
          y,
          text, {
          foreground,
          background,
          alignment = TcodTextAlignment.left,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => nativeCalls!.print(
          nativeConsole,
          x,
          y,
          text,
          foreground: foreground,
          background: background,
          alignment: alignment,
          backgroundFlag: backgroundFlag,
        )),
    printRectNativeText ??
        ((
          x,
          y,
          width,
          height,
          text, {
          foreground,
          background,
          alignment = TcodTextAlignment.left,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => nativeCalls!.printRect(
          nativeConsole,
          x,
          y,
          width,
          height,
          text,
          foreground: foreground,
          background: background,
          alignment: alignment,
          backgroundFlag: backgroundFlag,
        )),
    getHeightRectNativeText ??
        ((x, y, width, height, text) => nativeCalls!.getHeightRect(
          nativeConsole,
          x,
          y,
          width,
          height,
          text,
        )),
    drawNativeRect ??
        ((
          x,
          y,
          width,
          height, {
          codePoint = 0,
          foreground,
          background,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => nativeCalls!.drawRect(
          nativeConsole,
          x,
          y,
          width,
          height,
          codePoint: codePoint,
          foreground: foreground,
          background: background,
          backgroundFlag: backgroundFlag,
        )),
    drawNativeFrame ??
        ((
          x,
          y,
          width,
          height, {
          title,
          foreground,
          background,
          backgroundFlag = TcodBackgroundFlag.set,
          clear = true,
        }) => nativeCalls!.drawFrame(
          nativeConsole,
          x,
          y,
          width,
          height,
          title: title,
          foreground: foreground,
          background: background,
          backgroundFlag: backgroundFlag,
          clear: clear,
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

void _noopPrintNativeText(
  int x,
  int y,
  String text, {
  TcodColor? foreground,
  TcodColor? background,
  TcodTextAlignment alignment = TcodTextAlignment.left,
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
}) {}

int _noopPrintRectNativeText(
  int x,
  int y,
  int width,
  int height,
  String text, {
  TcodColor? foreground,
  TcodColor? background,
  TcodTextAlignment alignment = TcodTextAlignment.left,
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
}) => 0;

int _noopGetHeightRectNativeText(
  int x,
  int y,
  int width,
  int height,
  String text,
) => 0;

void _noopDrawNativeRect(
  int x,
  int y,
  int width,
  int height, {
  int codePoint = 0,
  TcodColor? foreground,
  TcodColor? background,
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
}) {}

void _noopDrawNativeFrame(
  int x,
  int y,
  int width,
  int height, {
  String? title,
  TcodColor? foreground,
  TcodColor? background,
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  bool clear = true,
}) {}

void _requirePositiveDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void _requireNonNegativeDimension(int value, String name) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, name);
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
