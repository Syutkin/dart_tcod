import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../console/src/tcod_console.dart';
import '../../console/src/tcod_console_options.dart';
import '../../wrapper/wrapper.dart';

typedef CreateNativeImageCallback =
    ffi.Pointer<bindings.TCOD_Image> Function({
      required int width,
      required int height,
    });
typedef LoadNativeImageCallback =
    ffi.Pointer<bindings.TCOD_Image> Function(String path);
typedef FromNativeConsoleImageCallback =
    ffi.Pointer<bindings.TCOD_Image> Function(
      ffi.Pointer<bindings.TCOD_Console> nativeConsole,
    );
typedef DeleteNativeImageCallback =
    void Function(ffi.Pointer<bindings.TCOD_Image> nativeImage);
typedef GetNativeImageSizeCallback =
    ({int width, int height}) Function(ffi.Pointer<bindings.TCOD_Image>);
typedef RefreshNativeConsoleImageCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      ffi.Pointer<bindings.TCOD_Console> nativeConsole,
    );
typedef NativeImageColorCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      TcodColor color,
    );
typedef NativeImageVoidCallback =
    void Function(ffi.Pointer<bindings.TCOD_Image> nativeImage);
typedef NativeImageRotateCallback =
    void Function(ffi.Pointer<bindings.TCOD_Image> nativeImage, int rotations);
typedef NativeImageScaleCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage, {
      required int width,
      required int height,
    });
typedef NativeImageSaveCallback =
    void Function(ffi.Pointer<bindings.TCOD_Image> nativeImage, String path);
typedef NativeImageGetPixelCallback =
    TcodColor Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      int x,
      int y,
    );
typedef NativeImageGetMipmapPixelCallback =
    TcodColor Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage, {
      required double left,
      required double top,
      required double right,
      required double bottom,
    });
typedef NativeImageGetAlphaCallback =
    int Function(ffi.Pointer<bindings.TCOD_Image> nativeImage, int x, int y);
typedef NativeImagePutPixelCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      int x,
      int y,
      TcodColor color,
    );
typedef NativeImageTransparencyCallback =
    bool Function(ffi.Pointer<bindings.TCOD_Image> nativeImage, int x, int y);
typedef NativeImageBlitCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
      required double x,
      required double y,
      required TcodBackgroundFlag backgroundFlag,
      required double scaleX,
      required double scaleY,
      required double angle,
    });
typedef NativeImageBlitRectCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
      required int x,
      required int y,
      required int width,
      required int height,
      required TcodBackgroundFlag backgroundFlag,
    });
typedef NativeImageBlit2xCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Image> nativeImage,
      ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
      required int x,
      required int y,
      required int sourceX,
      required int sourceY,
      required int width,
      required int height,
    });

/// Safe owner for a native libtcod image.
final class TcodImage extends OwnedNativeResource {
  TcodImage._(
    this._nativeImage,
    this._deleteNativeImage,
    this._getNativeSize,
    this._refreshNativeConsole,
    this._clearNativeImage,
    this._invertNativeImage,
    this._flipNativeImageHorizontal,
    this._rotateNativeImage90,
    this._flipNativeImageVertical,
    this._scaleNativeImage,
    this._saveNativeImage,
    this._getNativePixel,
    this._getNativeMipmapPixel,
    this._getNativeAlpha,
    this._putNativePixel,
    this._setNativeKeyColor,
    this._isNativePixelTransparent,
    this._blitNativeImage,
    this._blitNativeImageRect,
    this._blitNativeImage2x,
  );

  /// Create a blank image with [width] by [height] pixels.
  factory TcodImage.create({required int width, required int height}) {
    final nativeCalls = TcodImageNativeCalls.forDefaultRuntime();
    return _createTcodImage(
      nativeCalls: nativeCalls,
      createNativeImage: nativeCalls.createImage,
      deleteNativeImage: nativeCalls.deleteImage,
      width: width,
      height: height,
    );
  }

  /// Create an image from row-major RGB [pixels].
  ///
  /// The [pixels] list must contain exactly `width * height` colors, where
  /// `pixels[y * width + x]` is written to `(x, y)`.
  factory TcodImage.fromRgbPixels({
    required int width,
    required int height,
    required List<TcodColor> pixels,
  }) {
    final nativeCalls = TcodImageNativeCalls.forDefaultRuntime();
    return _createTcodImageFromRgbPixels(
      nativeCalls: nativeCalls,
      createNativeImage: nativeCalls.createImage,
      deleteNativeImage: nativeCalls.deleteImage,
      putNativePixel: nativeCalls.putPixel,
      width: width,
      height: height,
      pixels: pixels,
    );
  }

  /// Create an image from RGB rows.
  ///
  /// All rows must be non-empty and have the same width.
  factory TcodImage.fromRgbRows(List<List<TcodColor>> rows) {
    final imageData = _validateRgbRows(rows);
    return TcodImage.fromRgbPixels(
      width: imageData.width,
      height: imageData.height,
      pixels: imageData.pixels,
    );
  }

  /// Load RGB pixels from a PNG or BMP [path]. Native loading discards alpha.
  factory TcodImage.load(String path) {
    final nativeCalls = TcodImageNativeCalls.forDefaultRuntime();
    return _createTcodImageFromPointer(
      nativeCalls: nativeCalls,
      nativeImage: nativeCalls.loadImage(path),
      deleteNativeImage: nativeCalls.deleteImage,
    );
  }

  /// Return a screenshot-like image rendered from [console].
  factory TcodImage.fromConsole(TcodConsole console) {
    final nativeCalls = TcodImageNativeCalls.forDefaultRuntime();
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: 'create image from console',
    );
    return _createTcodImageFromPointer(
      nativeCalls: nativeCalls,
      nativeImage: nativeCalls.fromConsole(nativeConsole),
      deleteNativeImage: nativeCalls.deleteImage,
    );
  }

  ffi.Pointer<bindings.TCOD_Image> _nativeImage;
  final DeleteNativeImageCallback _deleteNativeImage;
  final GetNativeImageSizeCallback _getNativeSize;
  final RefreshNativeConsoleImageCallback _refreshNativeConsole;
  final NativeImageColorCallback _clearNativeImage;
  final NativeImageVoidCallback _invertNativeImage;
  final NativeImageVoidCallback _flipNativeImageHorizontal;
  final NativeImageRotateCallback _rotateNativeImage90;
  final NativeImageVoidCallback _flipNativeImageVertical;
  final NativeImageScaleCallback _scaleNativeImage;
  final NativeImageSaveCallback _saveNativeImage;
  final NativeImageGetPixelCallback _getNativePixel;
  final NativeImageGetMipmapPixelCallback _getNativeMipmapPixel;
  final NativeImageGetAlphaCallback _getNativeAlpha;
  final NativeImagePutPixelCallback _putNativePixel;
  final NativeImageColorCallback _setNativeKeyColor;
  final NativeImageTransparencyCallback _isNativePixelTransparent;
  final NativeImageBlitCallback _blitNativeImage;
  final NativeImageBlitRectCallback _blitNativeImageRect;
  final NativeImageBlit2xCallback _blitNativeImage2x;

  /// Return this image size as `(width, height)`.
  ({int width, int height}) get size {
    final nativeImage = nativeImageHandleForOperation(this, operation: 'size');
    return _getNativeSize(nativeImage);
  }

  /// Refresh this image from [console].
  void refreshFromConsole(TcodConsole console) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'refreshFromConsole',
    );
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: 'refresh image from console',
    );
    _refreshNativeConsole(nativeImage, nativeConsole);
  }

  /// Fill this image with [color].
  void clear(TcodColor color) {
    requireValidTcodColor(color, 'color');
    final nativeImage = nativeImageHandleForOperation(this, operation: 'clear');
    _clearNativeImage(nativeImage, color);
  }

  /// Invert all image colors.
  void invert() {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'invert',
    );
    _invertNativeImage(nativeImage);
  }

  /// Flip this image horizontally.
  void flipHorizontal() {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'flipHorizontal',
    );
    _flipNativeImageHorizontal(nativeImage);
  }

  /// Rotate this image clockwise in 90-degree steps.
  void rotate90(int rotations) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'rotate90',
    );
    _rotateNativeImage90(nativeImage, rotations);
  }

  /// Flip this image vertically.
  void flipVertical() {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'flipVertical',
    );
    _flipNativeImageVertical(nativeImage);
  }

  /// Scale this image to [width] by [height].
  void scale({required int width, required int height}) {
    _requirePositiveDimension(width, 'width');
    _requirePositiveDimension(height, 'height');
    final nativeImage = nativeImageHandleForOperation(this, operation: 'scale');
    _scaleNativeImage(nativeImage, width: width, height: height);
  }

  /// Save this image to a PNG or BMP [path].
  void save(String path) {
    final nativeImage = nativeImageHandleForOperation(this, operation: 'save');
    _saveNativeImage(nativeImage, path);
  }

  /// Return the RGB color at pixel [x], [y].
  TcodColor getPixel(int x, int y) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'getPixel',
    );
    _requireImageCoordinates(_getNativeSize(nativeImage), x: x, y: y);
    return _getNativePixel(nativeImage, x, y);
  }

  /// Return the averaged RGB color inside the requested rectangle.
  TcodColor getMipmapPixel({
    required double left,
    required double top,
    required double right,
    required double bottom,
  }) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'getMipmapPixel',
    );
    _requireMipmapRect(
      _getNativeSize(nativeImage),
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
    return _getNativeMipmapPixel(
      nativeImage,
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
  }

  /// Native libtcod 2.3.4 returns 255 for every valid pixel.
  @Deprecated('Use TcodRgbaImage.load(path).getPixel(x, y).a for PNG alpha.')
  int getAlpha(int x, int y) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'getAlpha',
    );
    _requireImageCoordinates(_getNativeSize(nativeImage), x: x, y: y);
    return _getNativeAlpha(nativeImage, x, y);
  }

  /// Set pixel [x], [y] to [color].
  void putPixel(int x, int y, TcodColor color) {
    requireValidTcodColor(color, 'color');
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'putPixel',
    );
    _requireImageCoordinates(_getNativeSize(nativeImage), x: x, y: y);
    _putNativePixel(nativeImage, x, y, color);
  }

  /// Set the transparent key color used by image blitting.
  void setKeyColor(TcodColor color) {
    requireValidTcodColor(color, 'color');
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'setKeyColor',
    );
    _setNativeKeyColor(nativeImage, color);
  }

  /// Check transparency using the native key color. PNG alpha is discarded.
  bool isPixelTransparent(int x, int y) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'isPixelTransparent',
    );
    _requireImageCoordinates(_getNativeSize(nativeImage), x: x, y: y);
    return _isNativePixelTransparent(nativeImage, x, y);
  }

  /// Blit this image onto [console] using scaling and rotation.
  void blit(
    TcodConsole console, {
    required double x,
    required double y,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
    double scaleX = 1,
    double scaleY = 1,
    double angle = 0,
  }) {
    _requireFinite(x, 'x');
    _requireFinite(y, 'y');
    _requirePositiveFinite(scaleX, 'scaleX');
    _requirePositiveFinite(scaleY, 'scaleY');
    _requireFinite(angle, 'angle');
    final nativeImage = nativeImageHandleForOperation(this, operation: 'blit');
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: 'blit image',
    );
    _blitNativeImage(
      nativeImage,
      nativeConsole,
      x: x,
      y: y,
      backgroundFlag: backgroundFlag,
      scaleX: scaleX,
      scaleY: scaleY,
      angle: angle,
    );
  }

  /// Blit this image into a rectangular area on [console].
  void blitRect(
    TcodConsole console, {
    required int x,
    required int y,
    required int width,
    required int height,
    TcodBackgroundFlag backgroundFlag = TcodBackgroundFlag.set,
  }) {
    _requireImageBlitDimension(width, 'width');
    _requireImageBlitDimension(height, 'height');
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'blitRect',
    );
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: 'blit image rect',
    );
    _blitNativeImageRect(
      nativeImage,
      nativeConsole,
      x: x,
      y: y,
      width: width,
      height: height,
      backgroundFlag: backgroundFlag,
    );
  }

  /// Blit this image to [console] using 2x2 semigraphic tiles.
  void blit2x(
    TcodConsole console, {
    int x = 0,
    int y = 0,
    int sourceX = 0,
    int sourceY = 0,
    int? width,
    int? height,
  }) {
    final nativeImage = nativeImageHandleForOperation(
      this,
      operation: 'blit2x',
    );
    _requireImageBlit2xSourceRect(
      _getNativeSize(nativeImage),
      sourceX: sourceX,
      sourceY: sourceY,
      width: width,
      height: height,
    );
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: 'blit image 2x',
    );
    _blitNativeImage2x(
      nativeImage,
      nativeConsole,
      x: x,
      y: y,
      sourceX: sourceX,
      sourceY: sourceY,
      width: width ?? -1,
      height: height ?? -1,
    );
  }

  @override
  void disposeResource() {
    final nativeImage = _nativeImage;
    _nativeImage = ffi.nullptr;
    _deleteNativeImage(nativeImage);
  }
}

TcodImage createTcodImageForTest({
  required int width,
  required int height,
  required CreateNativeImageCallback createNativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback refreshNativeConsole =
      _noopRefreshNativeConsole,
  NativeImageColorCallback clearNativeImage = _noopNativeImageColor,
  NativeImageVoidCallback invertNativeImage = _noopNativeImageVoid,
  NativeImageVoidCallback flipNativeImageHorizontal = _noopNativeImageVoid,
  NativeImageRotateCallback rotateNativeImage90 = _noopNativeImageRotate,
  NativeImageVoidCallback flipNativeImageVertical = _noopNativeImageVoid,
  NativeImageScaleCallback scaleNativeImage = _noopNativeImageScale,
  NativeImageSaveCallback saveNativeImage = _noopNativeImageSave,
  NativeImageGetPixelCallback getNativePixel = _noopNativeImageGetPixel,
  NativeImageGetMipmapPixelCallback getNativeMipmapPixel =
      _noopNativeImageGetMipmapPixel,
  NativeImageGetAlphaCallback getNativeAlpha = _noopNativeImageGetAlpha,
  NativeImagePutPixelCallback putNativePixel = _noopNativeImagePutPixel,
  NativeImageColorCallback setNativeKeyColor = _noopNativeImageColor,
  NativeImageTransparencyCallback isNativePixelTransparent =
      _noopNativeImageTransparency,
  NativeImageBlitCallback blitNativeImage = _noopNativeImageBlit,
  NativeImageBlitRectCallback blitNativeImageRect = _noopNativeImageBlitRect,
  NativeImageBlit2xCallback blitNativeImage2x = _noopNativeImageBlit2x,
}) {
  return _createTcodImage(
    width: width,
    height: height,
    createNativeImage: createNativeImage,
    deleteNativeImage: deleteNativeImage,
    getNativeSize: getNativeSize,
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

TcodImage createTcodImageFromRgbPixelsForTest({
  required int width,
  required int height,
  required List<TcodColor> pixels,
  required CreateNativeImageCallback createNativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback refreshNativeConsole =
      _noopRefreshNativeConsole,
  NativeImageColorCallback clearNativeImage = _noopNativeImageColor,
  NativeImageVoidCallback invertNativeImage = _noopNativeImageVoid,
  NativeImageVoidCallback flipNativeImageHorizontal = _noopNativeImageVoid,
  NativeImageRotateCallback rotateNativeImage90 = _noopNativeImageRotate,
  NativeImageVoidCallback flipNativeImageVertical = _noopNativeImageVoid,
  NativeImageScaleCallback scaleNativeImage = _noopNativeImageScale,
  NativeImageSaveCallback saveNativeImage = _noopNativeImageSave,
  NativeImageGetPixelCallback getNativePixel = _noopNativeImageGetPixel,
  NativeImageGetMipmapPixelCallback getNativeMipmapPixel =
      _noopNativeImageGetMipmapPixel,
  NativeImageGetAlphaCallback getNativeAlpha = _noopNativeImageGetAlpha,
  NativeImagePutPixelCallback putNativePixel = _noopNativeImagePutPixel,
  NativeImageColorCallback setNativeKeyColor = _noopNativeImageColor,
  NativeImageTransparencyCallback isNativePixelTransparent =
      _noopNativeImageTransparency,
  NativeImageBlitCallback blitNativeImage = _noopNativeImageBlit,
  NativeImageBlitRectCallback blitNativeImageRect = _noopNativeImageBlitRect,
  NativeImageBlit2xCallback blitNativeImage2x = _noopNativeImageBlit2x,
}) {
  return _createTcodImageFromRgbPixels(
    width: width,
    height: height,
    pixels: pixels,
    createNativeImage: createNativeImage,
    deleteNativeImage: deleteNativeImage,
    getNativeSize: getNativeSize,
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

TcodImage createTcodImageFromRgbRowsForTest({
  required List<List<TcodColor>> rows,
  required CreateNativeImageCallback createNativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback refreshNativeConsole =
      _noopRefreshNativeConsole,
  NativeImageColorCallback clearNativeImage = _noopNativeImageColor,
  NativeImageVoidCallback invertNativeImage = _noopNativeImageVoid,
  NativeImageVoidCallback flipNativeImageHorizontal = _noopNativeImageVoid,
  NativeImageRotateCallback rotateNativeImage90 = _noopNativeImageRotate,
  NativeImageVoidCallback flipNativeImageVertical = _noopNativeImageVoid,
  NativeImageScaleCallback scaleNativeImage = _noopNativeImageScale,
  NativeImageSaveCallback saveNativeImage = _noopNativeImageSave,
  NativeImageGetPixelCallback getNativePixel = _noopNativeImageGetPixel,
  NativeImageGetMipmapPixelCallback getNativeMipmapPixel =
      _noopNativeImageGetMipmapPixel,
  NativeImageGetAlphaCallback getNativeAlpha = _noopNativeImageGetAlpha,
  NativeImagePutPixelCallback putNativePixel = _noopNativeImagePutPixel,
  NativeImageColorCallback setNativeKeyColor = _noopNativeImageColor,
  NativeImageTransparencyCallback isNativePixelTransparent =
      _noopNativeImageTransparency,
  NativeImageBlitCallback blitNativeImage = _noopNativeImageBlit,
  NativeImageBlitRectCallback blitNativeImageRect = _noopNativeImageBlitRect,
  NativeImageBlit2xCallback blitNativeImage2x = _noopNativeImageBlit2x,
}) {
  final imageData = _validateRgbRows(rows);
  return createTcodImageFromRgbPixelsForTest(
    width: imageData.width,
    height: imageData.height,
    pixels: imageData.pixels,
    createNativeImage: createNativeImage,
    deleteNativeImage: deleteNativeImage,
    getNativeSize: getNativeSize,
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

TcodImage _createTcodImage({
  TcodImageNativeCalls? nativeCalls,
  required int width,
  required int height,
  required CreateNativeImageCallback createNativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback? refreshNativeConsole,
  NativeImageColorCallback? clearNativeImage,
  NativeImageVoidCallback? invertNativeImage,
  NativeImageVoidCallback? flipNativeImageHorizontal,
  NativeImageRotateCallback? rotateNativeImage90,
  NativeImageVoidCallback? flipNativeImageVertical,
  NativeImageScaleCallback? scaleNativeImage,
  NativeImageSaveCallback? saveNativeImage,
  NativeImageGetPixelCallback? getNativePixel,
  NativeImageGetMipmapPixelCallback? getNativeMipmapPixel,
  NativeImageGetAlphaCallback? getNativeAlpha,
  NativeImagePutPixelCallback? putNativePixel,
  NativeImageColorCallback? setNativeKeyColor,
  NativeImageTransparencyCallback? isNativePixelTransparent,
  NativeImageBlitCallback? blitNativeImage,
  NativeImageBlitRectCallback? blitNativeImageRect,
  NativeImageBlit2xCallback? blitNativeImage2x,
}) {
  _requirePositiveDimension(width, 'width');
  _requirePositiveDimension(height, 'height');
  return _createTcodImageFromPointer(
    nativeCalls: nativeCalls,
    nativeImage: createNativeImage(width: width, height: height),
    deleteNativeImage: deleteNativeImage,
    getNativeSize:
        getNativeSize ??
        nativeCalls?.size ??
        ((_) => (width: width, height: height)),
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

TcodImage _createTcodImageFromRgbPixels({
  TcodImageNativeCalls? nativeCalls,
  required int width,
  required int height,
  required List<TcodColor> pixels,
  required CreateNativeImageCallback createNativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback? refreshNativeConsole,
  NativeImageColorCallback? clearNativeImage,
  NativeImageVoidCallback? invertNativeImage,
  NativeImageVoidCallback? flipNativeImageHorizontal,
  NativeImageRotateCallback? rotateNativeImage90,
  NativeImageVoidCallback? flipNativeImageVertical,
  NativeImageScaleCallback? scaleNativeImage,
  NativeImageSaveCallback? saveNativeImage,
  NativeImageGetPixelCallback? getNativePixel,
  NativeImageGetMipmapPixelCallback? getNativeMipmapPixel,
  NativeImageGetAlphaCallback? getNativeAlpha,
  required NativeImagePutPixelCallback putNativePixel,
  NativeImageColorCallback? setNativeKeyColor,
  NativeImageTransparencyCallback? isNativePixelTransparent,
  NativeImageBlitCallback? blitNativeImage,
  NativeImageBlitRectCallback? blitNativeImageRect,
  NativeImageBlit2xCallback? blitNativeImage2x,
}) {
  _requirePositiveDimension(width, 'width');
  _requirePositiveDimension(height, 'height');
  _requirePixelCount(pixels, width: width, height: height);
  _requireValidPixels(pixels);
  final nativeImage = createNativeImage(width: width, height: height);
  try {
    for (var y = 0; y < height; y += 1) {
      for (var x = 0; x < width; x += 1) {
        putNativePixel(nativeImage, x, y, pixels[y * width + x]);
      }
    }
  } catch (_) {
    deleteNativeImage(nativeImage);
    rethrow;
  }
  return _createTcodImageFromPointer(
    nativeCalls: nativeCalls,
    nativeImage: nativeImage,
    deleteNativeImage: deleteNativeImage,
    getNativeSize:
        getNativeSize ??
        nativeCalls?.size ??
        ((_) => (width: width, height: height)),
    refreshNativeConsole: refreshNativeConsole,
    clearNativeImage: clearNativeImage,
    invertNativeImage: invertNativeImage,
    flipNativeImageHorizontal: flipNativeImageHorizontal,
    rotateNativeImage90: rotateNativeImage90,
    flipNativeImageVertical: flipNativeImageVertical,
    scaleNativeImage: scaleNativeImage,
    saveNativeImage: saveNativeImage,
    getNativePixel: getNativePixel,
    getNativeMipmapPixel: getNativeMipmapPixel,
    getNativeAlpha: getNativeAlpha,
    putNativePixel: putNativePixel,
    setNativeKeyColor: setNativeKeyColor,
    isNativePixelTransparent: isNativePixelTransparent,
    blitNativeImage: blitNativeImage,
    blitNativeImageRect: blitNativeImageRect,
    blitNativeImage2x: blitNativeImage2x,
  );
}

TcodImage _createTcodImageFromPointer({
  TcodImageNativeCalls? nativeCalls,
  required ffi.Pointer<bindings.TCOD_Image> nativeImage,
  required DeleteNativeImageCallback deleteNativeImage,
  GetNativeImageSizeCallback? getNativeSize,
  RefreshNativeConsoleImageCallback? refreshNativeConsole,
  NativeImageColorCallback? clearNativeImage,
  NativeImageVoidCallback? invertNativeImage,
  NativeImageVoidCallback? flipNativeImageHorizontal,
  NativeImageRotateCallback? rotateNativeImage90,
  NativeImageVoidCallback? flipNativeImageVertical,
  NativeImageScaleCallback? scaleNativeImage,
  NativeImageSaveCallback? saveNativeImage,
  NativeImageGetPixelCallback? getNativePixel,
  NativeImageGetMipmapPixelCallback? getNativeMipmapPixel,
  NativeImageGetAlphaCallback? getNativeAlpha,
  NativeImagePutPixelCallback? putNativePixel,
  NativeImageColorCallback? setNativeKeyColor,
  NativeImageTransparencyCallback? isNativePixelTransparent,
  NativeImageBlitCallback? blitNativeImage,
  NativeImageBlitRectCallback? blitNativeImageRect,
  NativeImageBlit2xCallback? blitNativeImage2x,
}) {
  final image = TcodImage._(
    nativeImage,
    deleteNativeImage,
    getNativeSize ?? nativeCalls!.size,
    refreshNativeConsole ?? nativeCalls!.refreshConsole,
    clearNativeImage ?? nativeCalls!.clear,
    invertNativeImage ?? nativeCalls!.invert,
    flipNativeImageHorizontal ?? nativeCalls!.flipHorizontal,
    rotateNativeImage90 ?? nativeCalls!.rotate90,
    flipNativeImageVertical ?? nativeCalls!.flipVertical,
    scaleNativeImage ?? nativeCalls!.scale,
    saveNativeImage ?? nativeCalls!.save,
    getNativePixel ?? nativeCalls!.getPixel,
    getNativeMipmapPixel ?? nativeCalls!.getMipmapPixel,
    getNativeAlpha ?? nativeCalls!.getAlpha,
    putNativePixel ?? nativeCalls!.putPixel,
    setNativeKeyColor ?? nativeCalls!.setKeyColor,
    isNativePixelTransparent ?? nativeCalls!.isPixelTransparent,
    blitNativeImage ?? nativeCalls!.blit,
    blitNativeImageRect ?? nativeCalls!.blitRect,
    blitNativeImage2x ?? nativeCalls!.blit2x,
  );
  image.registerNativeFinalizer(nativeImage, deleteNativeImage);
  return image;
}

ffi.Pointer<bindings.TCOD_Image> nativeImageHandleForOperation(
  TcodImage image, {
  required String operation,
}) {
  image.ensureNotDisposed(operation);
  return image._nativeImage;
}

void _requirePositiveDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void _requireImageCoordinates(
  ({int width, int height}) size, {
  required int x,
  required int y,
}) {
  _requireCoordinate(x, maxExclusive: size.width, name: 'x');
  _requireCoordinate(y, maxExclusive: size.height, name: 'y');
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

void _requirePixelCount(
  List<TcodColor> pixels, {
  required int width,
  required int height,
}) {
  final expectedCount = width * height;
  if (pixels.length != expectedCount) {
    throw ArgumentError.value(
      pixels.length,
      'pixels.length',
      'must equal width * height ($expectedCount).',
    );
  }
}

void _requireValidPixels(List<TcodColor> pixels) {
  for (var i = 0; i < pixels.length; i += 1) {
    requireValidTcodColor(pixels[i], 'pixels[$i]');
  }
}

({int width, int height, List<TcodColor> pixels}) _validateRgbRows(
  List<List<TcodColor>> rows,
) {
  if (rows.isEmpty) {
    throw ArgumentError.value(rows.length, 'rows.length', 'must be positive.');
  }
  final width = rows.first.length;
  if (width == 0) {
    throw ArgumentError.value(width, 'rows[0].length', 'must be positive.');
  }
  final pixels = <TcodColor>[];
  for (var y = 0; y < rows.length; y += 1) {
    final row = rows[y];
    if (row.length != width) {
      throw ArgumentError.value(
        row.length,
        'rows[$y].length',
        'must equal rows[0].length ($width).',
      );
    }
    pixels.addAll(row);
  }
  return (width: width, height: rows.length, pixels: pixels);
}

void _requireMipmapRect(
  ({int width, int height}) size, {
  required double left,
  required double top,
  required double right,
  required double bottom,
}) {
  _requireFinite(left, 'left');
  _requireFinite(top, 'top');
  _requireFinite(right, 'right');
  _requireFinite(bottom, 'bottom');
  if (left < 0 || left >= right || right > size.width) {
    throw ArgumentError.value(
      right,
      'right',
      'must be greater than left and no greater than image width.',
    );
  }
  if (top < 0 || top >= bottom || bottom > size.height) {
    throw ArgumentError.value(
      bottom,
      'bottom',
      'must be greater than top and no greater than image height.',
    );
  }
}

void _requireFinite(double value, String name) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be finite.');
  }
}

void _requirePositiveFinite(double value, String name) {
  _requireFinite(value, name);
  if (value <= 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void _requireImageBlitDimension(int value, String name) {
  if (value == -1 || value > 0) {
    return;
  }
  throw RangeError.range(value, 1, null, name);
}

void _requireImageBlit2xSourceRect(
  ({int width, int height}) size, {
  required int sourceX,
  required int sourceY,
  required int? width,
  required int? height,
}) {
  _requireCoordinate(sourceX, maxExclusive: size.width, name: 'sourceX');
  _requireCoordinate(sourceY, maxExclusive: size.height, name: 'sourceY');
  if (width != null) {
    _requirePositiveDimension(width, 'width');
    if (sourceX + width > size.width) {
      throw RangeError.range(width, 1, size.width - sourceX, 'width');
    }
  } else if (sourceX != 0) {
    throw ArgumentError.value(
      sourceX,
      'sourceX',
      'must be 0 when width is omitted.',
    );
  }
  if (height != null) {
    _requirePositiveDimension(height, 'height');
    if (sourceY + height > size.height) {
      throw RangeError.range(height, 1, size.height - sourceY, 'height');
    }
  } else if (sourceY != 0) {
    throw ArgumentError.value(
      sourceY,
      'sourceY',
      'must be 0 when height is omitted.',
    );
  }
}

void _noopRefreshNativeConsole(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole,
) {}

void _noopNativeImageColor(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  TcodColor color,
) {}

void _noopNativeImageVoid(ffi.Pointer<bindings.TCOD_Image> nativeImage) {}

void _noopNativeImageRotate(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int rotations,
) {}

void _noopNativeImageScale(
  ffi.Pointer<bindings.TCOD_Image> nativeImage, {
  required int width,
  required int height,
}) {}

void _noopNativeImageSave(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  String path,
) {}

TcodColor _noopNativeImageGetPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
) {
  return const TcodColor(r: 0, g: 0, b: 0);
}

TcodColor _noopNativeImageGetMipmapPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage, {
  required double left,
  required double top,
  required double right,
  required double bottom,
}) {
  return const TcodColor(r: 0, g: 0, b: 0);
}

int _noopNativeImageGetAlpha(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
) {
  return 255;
}

void _noopNativeImagePutPixel(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
  TcodColor color,
) {}

bool _noopNativeImageTransparency(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  int x,
  int y,
) {
  return false;
}

void _noopNativeImageBlit(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required double x,
  required double y,
  required TcodBackgroundFlag backgroundFlag,
  required double scaleX,
  required double scaleY,
  required double angle,
}) {}

void _noopNativeImageBlitRect(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required int x,
  required int y,
  required int width,
  required int height,
  required TcodBackgroundFlag backgroundFlag,
}) {}

void _noopNativeImageBlit2x(
  ffi.Pointer<bindings.TCOD_Image> nativeImage,
  ffi.Pointer<bindings.TCOD_Console> nativeConsole, {
  required int x,
  required int y,
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
}) {}
