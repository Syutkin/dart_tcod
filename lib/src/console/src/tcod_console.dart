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
typedef GetNativeConsoleCharCallback = int Function(int x, int y);
typedef GetNativeConsoleColorCallback = TcodColor Function(int x, int y);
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
typedef RectNativeConsoleCallback =
    void Function(
      int x,
      int y,
      int width,
      int height, {
      bool clear,
      TcodBackgroundFlag backgroundFlag,
    });
typedef LineNativeConsoleCallback =
    void Function(
      int x,
      int y,
      int length, {
      TcodBackgroundFlag backgroundFlag,
    });
typedef DrawFrameNativeConsoleCallback =
    void Function(
      int x,
      int y,
      int width,
      int height, {
      TcodFrameDecoration? decoration,
      String? title,
      TcodColor? foreground,
      TcodColor? background,
      TcodBackgroundFlag backgroundFlag,
      bool clear,
    });
typedef BlitNativeConsoleCallback =
    void Function(
      TcodConsole destination, {
      required int sourceX,
      required int sourceY,
      required int width,
      required int height,
      required int destinationX,
      required int destinationY,
      required double foregroundAlpha,
      required double backgroundAlpha,
    });
typedef BlitKeyColorNativeConsoleCallback =
    void Function(
      TcodConsole destination, {
      required int sourceX,
      required int sourceY,
      required int width,
      required int height,
      required int destinationX,
      required int destinationY,
      required double foregroundAlpha,
      required double backgroundAlpha,
      required TcodColor keyColor,
    });

/// Immutable snapshot of one console tile with a glyph and RGB colors.
final class TcodConsoleTile {
  /// Create a tile snapshot with a Unicode [codePoint] and RGB colors.
  const TcodConsoleTile({
    required this.codePoint,
    required this.foreground,
    required this.background,
  });

  final int codePoint;
  final TcodColor foreground;
  final TcodColor background;

  /// Return a copy with any provided fields replaced.
  TcodConsoleTile copyWith({
    int? codePoint,
    TcodColor? foreground,
    TcodColor? background,
  }) {
    return TcodConsoleTile(
      codePoint: codePoint ?? this.codePoint,
      foreground: foreground ?? this.foreground,
      background: background ?? this.background,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TcodConsoleTile &&
        other.codePoint == codePoint &&
        other.foreground == foreground &&
        other.background == background;
  }

  @override
  int get hashCode => Object.hash(codePoint, foreground, background);

  @override
  String toString() {
    return 'TcodConsoleTile('
        'codePoint: $codePoint, '
        'foreground: $foreground, '
        'background: $background'
        ')';
  }
}

/// Mutable 2D RGB tile view over a console's native tile buffer.
final class TcodConsoleTilesRgbView {
  const TcodConsoleTilesRgbView._(this._console);

  final TcodConsole _console;

  /// The number of tile columns in this console.
  int get width {
    _console.ensureNotDisposed('tilesRgb.width');
    return _console.width;
  }

  /// The number of tile rows in this console.
  int get height {
    _console.ensureNotDisposed('tilesRgb.height');
    return _console.height;
  }

  /// Return the mutable column view at [x].
  TcodConsoleTilesRgbColumnView operator [](int x) {
    _console.ensureNotDisposed('tilesRgb');
    _requireCoordinate(x, maxExclusive: _console.width, name: 'x');
    return TcodConsoleTilesRgbColumnView._(_console, x);
  }

  /// Fill a rectangular block of this console with [tiles] at [x], [y].
  ///
  /// The input is expected to be a column-major `tiles[x][y]` grid.
  void fillRect(
    int x,
    int y,
    int width,
    int height,
    List<List<TcodConsoleTile>> tiles,
  ) {
    _console.ensureNotDisposed('tilesRgb.fillRect');
    _requireCoordinate(x, maxExclusive: _console.width, name: 'x');
    _requireCoordinate(y, maxExclusive: _console.height, name: 'y');
    _requireRectFits(
      x: x,
      y: y,
      width: width,
      height: height,
      maxWidth: _console.width,
      maxHeight: _console.height,
    );
    if (tiles.length != width) {
      throw ArgumentError.value(
        tiles.length,
        'tiles.length',
        'tiles width must match the requested rect width.',
      );
    }

    for (var sourceX = 0; sourceX < width; sourceX++) {
      final column = tiles[sourceX];
      if (column.length != height) {
        throw ArgumentError.value(
          column.length,
          'tiles[$sourceX].length',
          'tiles height must match the requested rect height.',
        );
      }

      final destinationColumn = this[x + sourceX];
      for (var sourceY = 0; sourceY < height; sourceY++) {
        destinationColumn[y + sourceY] = column[sourceY];
      }
    }
  }
}

/// Mutable column view for `console.tilesRgb[x][y]` access.
final class TcodConsoleTilesRgbColumnView {
  const TcodConsoleTilesRgbColumnView._(this._console, this._x);

  final TcodConsole _console;
  final int _x;

  /// Return the tile snapshot at row [y] for this column.
  TcodConsoleTile operator [](int y) {
    final nativeTile = _nativeTilePointerForConsole(
      _console,
      x: _x,
      y: y,
      operation: 'tilesRgb',
    ).ref;
    return TcodConsoleTile(
      codePoint: nativeTile.ch,
      foreground: _tcodColorFromNativeRgba(nativeTile.fg),
      background: _tcodColorFromNativeRgba(nativeTile.bg),
    );
  }

  /// Overwrite the native tile at row [y] with [value].
  void operator []=(int y, TcodConsoleTile value) {
    requireValidTcodColor(value.foreground, 'value.foreground');
    requireValidTcodColor(value.background, 'value.background');
    _requireNonNegativeCodePoint(value.codePoint);

    final nativeTilePointer = _nativeTilePointerForConsole(
      _console,
      x: _x,
      y: y,
      operation: 'tilesRgb',
    );
    nativeTilePointer.ref.ch = value.codePoint;
    _writeNativeRgba(nativeTilePointer.ref.fg, value.foreground);
    _writeNativeRgba(nativeTilePointer.ref.bg, value.background);
  }
}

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
    this._getNativeChar,
    this._getNativeForeground,
    this._getNativeBackground,
    this._putNativeCharEx,
    this._printNativeText,
    this._printRectNativeText,
    this._getHeightRectNativeText,
    this._drawNativeRect,
    this._rectNativeConsole,
    this._hLineNativeConsole,
    this._vLineNativeConsole,
    this._drawNativeFrame,
    this._blitNativeConsole,
    this._blitKeyColorNativeConsole,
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
  final GetNativeConsoleCharCallback _getNativeChar;
  final GetNativeConsoleColorCallback _getNativeForeground;
  final GetNativeConsoleColorCallback _getNativeBackground;
  final PutNativeConsoleCharExCallback _putNativeCharEx;
  final PrintNativeConsoleTextCallback _printNativeText;
  final PrintRectNativeConsoleTextCallback _printRectNativeText;
  final GetHeightRectNativeConsoleTextCallback _getHeightRectNativeText;
  final DrawRectNativeConsoleCallback _drawNativeRect;
  final RectNativeConsoleCallback _rectNativeConsole;
  final LineNativeConsoleCallback _hLineNativeConsole;
  final LineNativeConsoleCallback _vLineNativeConsole;
  final DrawFrameNativeConsoleCallback _drawNativeFrame;
  final BlitNativeConsoleCallback _blitNativeConsole;
  final BlitKeyColorNativeConsoleCallback _blitKeyColorNativeConsole;

  /// Return a mutable 2D view over this console's tile buffer.
  TcodConsoleTilesRgbView get tilesRgb {
    ensureNotDisposed('tilesRgb');
    return TcodConsoleTilesRgbView._(this);
  }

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

  /// Return the character code at tile [x], [y].
  int getChar(int x, int y) {
    ensureNotDisposed('getChar');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    return _getNativeChar(x, y);
  }

  /// Return the foreground color at tile [x], [y].
  TcodColor getForeground(int x, int y) {
    ensureNotDisposed('getForeground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    return _getNativeForeground(x, y);
  }

  /// Return the background color at tile [x], [y].
  TcodColor getBackground(int x, int y) {
    ensureNotDisposed('getBackground');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    return _getNativeBackground(x, y);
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

  /// Draw a rectangle using the console's default colors.
  ///
  /// This is a thin wrapper over libtcod's legacy default-state drawing API.
  /// Prefer [drawRect] when explicit colors are needed.
  void rect(
    int x,
    int y,
    int width,
    int height, {
    bool clear = true,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    ensureNotDisposed('rect');
    _requireCoordinates(width: this.width, height: this.height, x: x, y: y);
    _requirePositiveDimension(width, 'width');
    _requirePositiveDimension(height, 'height');
    _requireRectWithinConsole(
      x: x,
      y: y,
      width: width,
      height: height,
      maxWidth: this.width,
      maxHeight: this.height,
    );
    _rectNativeConsole(
      x,
      y,
      width,
      height,
      clear: clear,
      backgroundFlag: backgroundFlag,
    );
  }

  /// Draw a horizontal line using the console's default colors.
  void hLine(
    int x,
    int y,
    int length, {
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    ensureNotDisposed('hLine');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _requirePositiveDimension(length, 'length');
    _requireHorizontalLineFits(x: x, length: length, maxWidth: width);
    _hLineNativeConsole(x, y, length, backgroundFlag: backgroundFlag);
  }

  /// Draw a vertical line using the console's default colors.
  void vLine(
    int x,
    int y,
    int length, {
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    ensureNotDisposed('vLine');
    _requireCoordinates(width: width, height: height, x: x, y: y);
    _requirePositiveDimension(length, 'length');
    _requireVerticalLineFits(y: y, length: length, maxHeight: height);
    _vLineNativeConsole(x, y, length, backgroundFlag: backgroundFlag);
  }

  /// Draw a decorated frame on this console.
  void drawFrame(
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
      decoration: decoration,
      title: title,
      foreground: foreground,
      background: background,
      backgroundFlag: backgroundFlag,
      clear: clear,
    );
  }

  /// Blit a rectangular region from this console onto [destination].
  void blit(
    TcodConsole destination, {
    int sourceX = 0,
    int sourceY = 0,
    int? width,
    int? height,
    int destinationX = 0,
    int destinationY = 0,
    double foregroundAlpha = 1.0,
    double backgroundAlpha = 1.0,
  }) {
    final region = _validatedBlitRegion(
      this,
      destination,
      sourceX: sourceX,
      sourceY: sourceY,
      width: width,
      height: height,
      foregroundAlpha: foregroundAlpha,
      backgroundAlpha: backgroundAlpha,
      operation: 'blit',
    );
    _blitNativeConsole(
      destination,
      sourceX: sourceX,
      sourceY: sourceY,
      width: region.width,
      height: region.height,
      destinationX: destinationX,
      destinationY: destinationY,
      foregroundAlpha: foregroundAlpha,
      backgroundAlpha: backgroundAlpha,
    );
  }

  /// Blit from this console while skipping tiles with [keyColor] backgrounds.
  void blitWithKeyColor(
    TcodConsole destination, {
    required TcodColor keyColor,
    int sourceX = 0,
    int sourceY = 0,
    int? width,
    int? height,
    int destinationX = 0,
    int destinationY = 0,
    double foregroundAlpha = 1.0,
    double backgroundAlpha = 1.0,
  }) {
    requireValidTcodColor(keyColor, 'keyColor');
    final region = _validatedBlitRegion(
      this,
      destination,
      sourceX: sourceX,
      sourceY: sourceY,
      width: width,
      height: height,
      foregroundAlpha: foregroundAlpha,
      backgroundAlpha: backgroundAlpha,
      operation: 'blitWithKeyColor',
    );
    _blitKeyColorNativeConsole(
      destination,
      sourceX: sourceX,
      sourceY: sourceY,
      width: region.width,
      height: region.height,
      destinationX: destinationX,
      destinationY: destinationY,
      foregroundAlpha: foregroundAlpha,
      backgroundAlpha: backgroundAlpha,
      keyColor: keyColor,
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
  GetNativeConsoleCharCallback getNativeChar = _noopGetNativeChar,
  GetNativeConsoleColorCallback getNativeForeground = _noopGetNativeForeground,
  GetNativeConsoleColorCallback getNativeBackground = _noopGetNativeBackground,
  PutNativeConsoleCharExCallback putNativeCharEx = _noopPutNativeCharEx,
  PrintNativeConsoleTextCallback printNativeText = _noopPrintNativeText,
  PrintRectNativeConsoleTextCallback printRectNativeText =
      _noopPrintRectNativeText,
  GetHeightRectNativeConsoleTextCallback getHeightRectNativeText =
      _noopGetHeightRectNativeText,
  DrawRectNativeConsoleCallback drawNativeRect = _noopDrawNativeRect,
  RectNativeConsoleCallback rectNativeConsole = _noopRectNativeConsole,
  LineNativeConsoleCallback hLineNativeConsole = _noopLineNativeConsole,
  LineNativeConsoleCallback vLineNativeConsole = _noopLineNativeConsole,
  DrawFrameNativeConsoleCallback drawNativeFrame = _noopDrawNativeFrame,
  BlitNativeConsoleCallback blitNativeConsole = _noopBlitNativeConsole,
  BlitKeyColorNativeConsoleCallback blitKeyColorNativeConsole =
      _noopBlitKeyColorNativeConsole,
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
    getNativeChar: getNativeChar,
    getNativeForeground: getNativeForeground,
    getNativeBackground: getNativeBackground,
    putNativeCharEx: putNativeCharEx,
    printNativeText: printNativeText,
    printRectNativeText: printRectNativeText,
    getHeightRectNativeText: getHeightRectNativeText,
    drawNativeRect: drawNativeRect,
    rectNativeConsole: rectNativeConsole,
    hLineNativeConsole: hLineNativeConsole,
    vLineNativeConsole: vLineNativeConsole,
    drawNativeFrame: drawNativeFrame,
    blitNativeConsole: blitNativeConsole,
    blitKeyColorNativeConsole: blitKeyColorNativeConsole,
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
  GetNativeConsoleCharCallback? getNativeChar,
  GetNativeConsoleColorCallback? getNativeForeground,
  GetNativeConsoleColorCallback? getNativeBackground,
  PutNativeConsoleCharExCallback? putNativeCharEx,
  PrintNativeConsoleTextCallback? printNativeText,
  PrintRectNativeConsoleTextCallback? printRectNativeText,
  GetHeightRectNativeConsoleTextCallback? getHeightRectNativeText,
  DrawRectNativeConsoleCallback? drawNativeRect,
  RectNativeConsoleCallback? rectNativeConsole,
  LineNativeConsoleCallback? hLineNativeConsole,
  LineNativeConsoleCallback? vLineNativeConsole,
  DrawFrameNativeConsoleCallback? drawNativeFrame,
  BlitNativeConsoleCallback? blitNativeConsole,
  BlitKeyColorNativeConsoleCallback? blitKeyColorNativeConsole,
}) {
  _requirePositiveDimension(width, 'width');
  _requirePositiveDimension(height, 'height');

  final nativeConsole = createNativeConsole(width: width, height: height);
  final console = TcodConsole._(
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
    getNativeChar ?? ((x, y) => nativeCalls!.getChar(nativeConsole, x, y)),
    getNativeForeground ??
        ((x, y) => nativeCalls!.getForeground(nativeConsole, x, y)),
    getNativeBackground ??
        ((x, y) => nativeCalls!.getBackground(nativeConsole, x, y)),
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
    rectNativeConsole ??
        ((
          x,
          y,
          width,
          height, {
          clear = true,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => nativeCalls!.rect(
          nativeConsole,
          x,
          y,
          width,
          height,
          clear: clear,
          backgroundFlag: backgroundFlag,
        )),
    hLineNativeConsole ??
        ((x, y, length, {backgroundFlag = TcodBackgroundFlag.set}) =>
            nativeCalls!.hLine(
              nativeConsole,
              x,
              y,
              length,
              backgroundFlag: backgroundFlag,
            )),
    vLineNativeConsole ??
        ((x, y, length, {backgroundFlag = TcodBackgroundFlag.set}) =>
            nativeCalls!.vLine(
              nativeConsole,
              x,
              y,
              length,
              backgroundFlag: backgroundFlag,
            )),
    drawNativeFrame ??
        ((
          x,
          y,
          width,
          height, {
          decoration,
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
          decoration: decoration,
          title: title,
          foreground: foreground,
          background: background,
          backgroundFlag: backgroundFlag,
          clear: clear,
        )),
    blitNativeConsole ??
        ((
          destination, {
          required sourceX,
          required sourceY,
          required width,
          required height,
          required destinationX,
          required destinationY,
          required foregroundAlpha,
          required backgroundAlpha,
        }) => nativeCalls!.blit(
          source: nativeConsole,
          destination: nativeConsoleHandleForOperation(
            destination,
            operation: 'blit console destination',
          ),
          sourceX: sourceX,
          sourceY: sourceY,
          width: width,
          height: height,
          destinationX: destinationX,
          destinationY: destinationY,
          foregroundAlpha: foregroundAlpha,
          backgroundAlpha: backgroundAlpha,
        )),
    blitKeyColorNativeConsole ??
        ((
          destination, {
          required sourceX,
          required sourceY,
          required width,
          required height,
          required destinationX,
          required destinationY,
          required foregroundAlpha,
          required backgroundAlpha,
          required keyColor,
        }) => nativeCalls!.blitWithKeyColor(
          source: nativeConsole,
          destination: nativeConsoleHandleForOperation(
            destination,
            operation: 'blit console destination',
          ),
          sourceX: sourceX,
          sourceY: sourceY,
          width: width,
          height: height,
          destinationX: destinationX,
          destinationY: destinationY,
          foregroundAlpha: foregroundAlpha,
          backgroundAlpha: backgroundAlpha,
          keyColor: keyColor,
        )),
  );
  console.registerNativeFinalizer(nativeConsole, deleteNativeConsole);
  return console;
}

ffi.Pointer<bindings.TCOD_Console> nativeConsoleHandleForContext(
  TcodConsole console, {
  required String operation,
}) {
  return nativeConsoleHandleForOperation(console, operation: operation);
}

ffi.Pointer<bindings.TCOD_Console> nativeConsoleHandleForOperation(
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

int _noopGetNativeChar(int x, int y) => 0;

TcodColor _noopGetNativeForeground(int x, int y) => TcodColor.white;

TcodColor _noopGetNativeBackground(int x, int y) => TcodColor.black;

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

void _noopRectNativeConsole(
  int x,
  int y,
  int width,
  int height, {
  bool clear = true,
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
}) {}

void _noopLineNativeConsole(
  int x,
  int y,
  int length, {
  TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
}) {}

void _noopDrawNativeFrame(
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
}) {}

void _noopBlitNativeConsole(
  TcodConsole destination, {
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
  required int destinationX,
  required int destinationY,
  required double foregroundAlpha,
  required double backgroundAlpha,
}) {}

void _noopBlitKeyColorNativeConsole(
  TcodConsole destination, {
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
  required int destinationX,
  required int destinationY,
  required double foregroundAlpha,
  required double backgroundAlpha,
  required TcodColor keyColor,
}) {}

({int width, int height}) _validatedBlitRegion(
  TcodConsole source,
  TcodConsole destination, {
  required int sourceX,
  required int sourceY,
  required int? width,
  required int? height,
  required double foregroundAlpha,
  required double backgroundAlpha,
  required String operation,
}) {
  source.ensureNotDisposed(operation);
  destination.ensureNotDisposed('$operation destination');
  _requireCoordinate(sourceX, maxExclusive: source.width, name: 'sourceX');
  _requireCoordinate(sourceY, maxExclusive: source.height, name: 'sourceY');

  final resolvedWidth = width ?? source.width - sourceX;
  final resolvedHeight = height ?? source.height - sourceY;
  _requirePositiveDimension(resolvedWidth, 'width');
  _requirePositiveDimension(resolvedHeight, 'height');
  _requireBlitRectFits(
    sourceX: sourceX,
    sourceY: sourceY,
    width: resolvedWidth,
    height: resolvedHeight,
    maxWidth: source.width,
    maxHeight: source.height,
  );
  _requireAlpha(foregroundAlpha, 'foregroundAlpha');
  _requireAlpha(backgroundAlpha, 'backgroundAlpha');
  return (width: resolvedWidth, height: resolvedHeight);
}

bindings.TCOD_ColorRGBA _writeNativeRgba(
  bindings.TCOD_ColorRGBA color,
  TcodColor value,
) {
  color
    ..r = value.r
    ..g = value.g
    ..b = value.b
    ..a = 255;
  return color;
}

TcodColor _tcodColorFromNativeRgba(bindings.TCOD_ColorRGBA color) {
  return TcodColor(r: color.r, g: color.g, b: color.b);
}

ffi.Pointer<bindings.TCOD_ConsoleTile> _nativeTilePointerForConsole(
  TcodConsole console, {
  required int x,
  required int y,
  required String operation,
}) {
  console.ensureNotDisposed(operation);
  _requireCoordinates(width: console.width, height: console.height, x: x, y: y);
  return console._nativeConsole.ref.tiles + _tileIndex(console, x, y);
}

int _tileIndex(TcodConsole console, int x, int y) {
  return (y * console.width) + x;
}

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
  _requireCoordinate(x, maxExclusive: width, name: 'x');
  _requireCoordinate(y, maxExclusive: height, name: 'y');
}

void _requireCoordinate(
  int value, {
  required int maxExclusive,
  required String name,
}) {
  if (value < 0 || value >= maxExclusive) {
    throw RangeError.range(value, 0, maxExclusive - 1, name);
  }
}

void _requireRectFits({
  required int x,
  required int y,
  required int width,
  required int height,
  required int maxWidth,
  required int maxHeight,
}) {
  _requirePositiveDimension(width, 'tiles.width');
  _requirePositiveDimension(height, 'tiles.height');

  if (x + width > maxWidth) {
    throw RangeError.range(x + width - 1, 0, maxWidth - 1, 'x + width - 1');
  }
  if (y + height > maxHeight) {
    throw RangeError.range(y + height - 1, 0, maxHeight - 1, 'y + height - 1');
  }
}

void _requireBlitRectFits({
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
  required int maxWidth,
  required int maxHeight,
}) {
  if (sourceX + width > maxWidth) {
    throw RangeError.range(
      sourceX + width - 1,
      0,
      maxWidth - 1,
      'sourceX + width - 1',
    );
  }
  if (sourceY + height > maxHeight) {
    throw RangeError.range(
      sourceY + height - 1,
      0,
      maxHeight - 1,
      'sourceY + height - 1',
    );
  }
}

void _requireRectWithinConsole({
  required int x,
  required int y,
  required int width,
  required int height,
  required int maxWidth,
  required int maxHeight,
}) {
  if (x + width > maxWidth) {
    throw RangeError.range(x + width - 1, 0, maxWidth - 1, 'x + width - 1');
  }
  if (y + height > maxHeight) {
    throw RangeError.range(y + height - 1, 0, maxHeight - 1, 'y + height - 1');
  }
}

void _requireHorizontalLineFits({
  required int x,
  required int length,
  required int maxWidth,
}) {
  if (x + length > maxWidth) {
    throw RangeError.range(x + length - 1, 0, maxWidth - 1, 'x + length - 1');
  }
}

void _requireVerticalLineFits({
  required int y,
  required int length,
  required int maxHeight,
}) {
  if (y + length > maxHeight) {
    throw RangeError.range(y + length - 1, 0, maxHeight - 1, 'y + length - 1');
  }
}

void _requireAlpha(double value, String name) {
  if (!value.isFinite || value < 0 || value > 1) {
    throw RangeError.value(value, name, 'Must be finite and in 0.0..1.0.');
  }
}

void _requireNonNegativeCodePoint(int codePoint) {
  if (codePoint < 0) {
    throw RangeError.range(codePoint, 0, null, 'codePoint');
  }
}
