import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ImageNewNative =
    ffi.Pointer<bindings.TCOD_Image> Function(ffi.Int, ffi.Int);
typedef _ImageFromConsoleNative =
    ffi.Pointer<bindings.TCOD_Image> Function(
      ffi.Pointer<bindings.TCOD_Console>,
    );
typedef _ImageRefreshConsoleNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Pointer<bindings.TCOD_Console>,
    );
typedef _ImageColorNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Image>, bindings.TCOD_color_t);
typedef _ImageVoidNative = ffi.Void Function(ffi.Pointer<bindings.TCOD_Image>);
typedef _ImageRotateNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Image>, ffi.Int);
typedef _ImageScaleNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Image>, ffi.Int, ffi.Int);
typedef _ImageLoadNative =
    ffi.Pointer<bindings.TCOD_Image> Function(ffi.Pointer<ffi.Char>);
typedef _ImageSaveNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Image>, ffi.Pointer<ffi.Char>);
typedef _ImageGetSizeNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _ImageGetPixelNative =
    bindings.TCOD_color_t Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Int,
      ffi.Int,
    );
typedef _ImageGetMipmapPixelNative =
    bindings.TCOD_color_t Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _ImageGetAlphaNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Image>, ffi.Int, ffi.Int);
typedef _ImagePutPixelNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
    );
typedef _ImageBlitNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Float,
      ffi.Float,
      ffi.UnsignedInt,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _ImageBlitRectNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.UnsignedInt,
    );
typedef _ImageBlit2xNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Image>,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _ImageTransparentNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Image>, ffi.Int, ffi.Int);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_image_new' => ffi.Pointer.fromFunction<_ImageNewNative>(
      _fakeImageNew,
    ).cast<T>(),
    'TCOD_image_from_console' =>
      ffi.Pointer.fromFunction<_ImageFromConsoleNative>(
        _fakeImageFromConsole,
      ).cast<T>(),
    'TCOD_image_refresh_console' =>
      ffi.Pointer.fromFunction<_ImageRefreshConsoleNative>(
        _fakeImageRefreshConsole,
      ).cast<T>(),
    'TCOD_image_clear' => ffi.Pointer.fromFunction<_ImageColorNative>(
      _fakeImageClear,
    ).cast<T>(),
    'TCOD_image_invert' => ffi.Pointer.fromFunction<_ImageVoidNative>(
      _fakeImageInvert,
    ).cast<T>(),
    'TCOD_image_hflip' => ffi.Pointer.fromFunction<_ImageVoidNative>(
      _fakeImageHFlip,
    ).cast<T>(),
    'TCOD_image_rotate90' => ffi.Pointer.fromFunction<_ImageRotateNative>(
      _fakeImageRotate,
    ).cast<T>(),
    'TCOD_image_vflip' => ffi.Pointer.fromFunction<_ImageVoidNative>(
      _fakeImageVFlip,
    ).cast<T>(),
    'TCOD_image_scale' => ffi.Pointer.fromFunction<_ImageScaleNative>(
      _fakeImageScale,
    ).cast<T>(),
    'TCOD_image_load' => ffi.Pointer.fromFunction<_ImageLoadNative>(
      _fakeImageLoad,
    ).cast<T>(),
    'TCOD_image_save' => ffi.Pointer.fromFunction<_ImageSaveNative>(
      _fakeImageSave,
      -1,
    ).cast<T>(),
    'TCOD_image_get_size' => ffi.Pointer.fromFunction<_ImageGetSizeNative>(
      _fakeImageGetSize,
    ).cast<T>(),
    'TCOD_image_get_pixel' => ffi.Pointer.fromFunction<_ImageGetPixelNative>(
      _fakeImageGetPixel,
    ).cast<T>(),
    'TCOD_image_get_mipmap_pixel' =>
      ffi.Pointer.fromFunction<_ImageGetMipmapPixelNative>(
        _fakeImageGetMipmapPixel,
      ).cast<T>(),
    'TCOD_image_get_alpha' => ffi.Pointer.fromFunction<_ImageGetAlphaNative>(
      _fakeImageGetAlpha,
      0,
    ).cast<T>(),
    'TCOD_image_put_pixel' => ffi.Pointer.fromFunction<_ImagePutPixelNative>(
      _fakeImagePutPixel,
    ).cast<T>(),
    'TCOD_image_delete' => ffi.Pointer.fromFunction<_ImageVoidNative>(
      _fakeImageDelete,
    ).cast<T>(),
    'TCOD_image_set_key_color' => ffi.Pointer.fromFunction<_ImageColorNative>(
      _fakeImageSetKeyColor,
    ).cast<T>(),
    'TCOD_image_is_pixel_transparent' =>
      ffi.Pointer.fromFunction<_ImageTransparentNative>(
        _fakeImageTransparent,
        false,
      ).cast<T>(),
    'TCOD_image_blit' => ffi.Pointer.fromFunction<_ImageBlitNative>(
      _fakeImageBlit,
    ).cast<T>(),
    'TCOD_image_blit_rect' => ffi.Pointer.fromFunction<_ImageBlitRectNative>(
      _fakeImageBlitRect,
    ).cast<T>(),
    'TCOD_image_blit_2x' => ffi.Pointer.fromFunction<_ImageBlit2xNative>(
      _fakeImageBlit2x,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Image> _createdImagePointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Image> _loadedImagePointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
int? _capturedFromConsoleAddress;
({int imageAddress, int consoleAddress})? _capturedRefreshArgs;
({int imageAddress, TcodColor color})? _capturedClearArgs;
int? _capturedInvertAddress;
int? _capturedHFlipAddress;
({int imageAddress, int rotations})? _capturedRotateArgs;
int? _capturedVFlipAddress;
({int imageAddress, int width, int height})? _capturedScaleArgs;
String? _capturedLoadPath;
({int imageAddress, String path})? _capturedSaveArgs;
({int width, int height}) _nextSize = (width: 0, height: 0);
({int imageAddress, int x, int y})? _capturedGetPixelArgs;
({int imageAddress, double left, double top, double right, double bottom})?
_capturedMipmapArgs;
({int imageAddress, int x, int y})? _capturedGetAlphaArgs;
({int imageAddress, int x, int y, TcodColor color})? _capturedPutPixelArgs;
({int imageAddress, TcodColor color})? _capturedKeyColorArgs;
({int imageAddress, int x, int y})? _capturedTransparentArgs;
({
  int imageAddress,
  int consoleAddress,
  double x,
  double y,
  int backgroundFlag,
  double scaleX,
  double scaleY,
  double angle,
})?
_capturedBlitArgs;
({
  int imageAddress,
  int consoleAddress,
  int x,
  int y,
  int width,
  int height,
  int backgroundFlag,
})?
_capturedBlitRectArgs;
({
  int imageAddress,
  int consoleAddress,
  int x,
  int y,
  int sourceX,
  int sourceY,
  int width,
  int height,
})?
_capturedBlit2xArgs;
TcodColor _nextPixel = const TcodColor(r: 0, g: 0, b: 0);
TcodColor _nextMipmapPixel = const TcodColor(r: 0, g: 0, b: 0);
int _nextAlpha = 0;
bool _nextTransparent = false;
int _nextSaveResult = 0;
String? _nextSaveErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodImageNativeCalls', () {
    test('createImage routes to TCOD_image_new', () {
      _createdImagePointer = ffi.Pointer<bindings.TCOD_Image>.fromAddress(
        0xD01,
      );
      final calls = TcodImageNativeCalls(_fakeBindings);

      final image = calls.createImage(width: 4, height: 3);

      expect(image.address, 0xD01);
      expect(_capturedCreateArgs, (width: 4, height: 3));
    });

    test('loadImage marshals the file path', () {
      _loadedImagePointer = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD02);
      final calls = TcodImageNativeCalls(_fakeBindings);

      final image = calls.loadImage('fixtures/tile.png');

      expect(image.address, 0xD02);
      expect(_capturedLoadPath, 'fixtures/tile.png');
    });

    test('save routes the path and converts native errors', () {
      _nextSaveErrorMessage = 'Could not write image.';
      _nextSaveResult = bindings.TCOD_Error.TCOD_E_ERROR.value;
      final calls = TcodImageNativeCalls(_fakeBindings);
      final image = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD03);

      expect(
        () => calls.save(image, 'out.png'),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_image_save',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not write image.',
              ),
        ),
      );
      expect(_capturedSaveArgs, (imageAddress: 0xD03, path: 'out.png'));
    });

    test('fromConsole and refreshConsole route native console pointers', () {
      _createdImagePointer = ffi.Pointer<bindings.TCOD_Image>.fromAddress(
        0xD04,
      );
      final calls = TcodImageNativeCalls(_fakeBindings);
      final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC01);
      final image = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD05);

      final captured = calls.fromConsole(console);
      calls.refreshConsole(image, console);

      expect(captured.address, 0xD04);
      expect(_capturedFromConsoleAddress, 0xC01);
      expect(_capturedRefreshArgs, (
        imageAddress: 0xD05,
        consoleAddress: 0xC01,
      ));
    });

    test('size reads width and height out-pointers', () {
      _nextSize = (width: 12, height: 7);
      final calls = TcodImageNativeCalls(_fakeBindings);

      final size = calls.size(
        ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD06),
      );

      expect(size, (width: 12, height: 7));
    });

    test('pixel methods convert RGB colors and coordinates', () {
      _nextPixel = const TcodColor(r: 10, g: 20, b: 30);
      _nextMipmapPixel = const TcodColor(r: 40, g: 50, b: 60);
      _nextAlpha = 127;
      _nextTransparent = true;
      final calls = TcodImageNativeCalls(_fakeBindings);
      final image = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD07);

      expect(calls.getPixel(image, 1, 2), const TcodColor(r: 10, g: 20, b: 30));
      expect(
        calls.getMipmapPixel(
          image,
          left: 0.5,
          top: 1.5,
          right: 2.5,
          bottom: 3.5,
        ),
        const TcodColor(r: 40, g: 50, b: 60),
      );
      expect(calls.getAlpha(image, 3, 4), 127);
      calls.putPixel(image, 5, 6, const TcodColor(r: 70, g: 80, b: 90));
      calls.setKeyColor(image, const TcodColor(r: 1, g: 2, b: 3));
      expect(calls.isPixelTransparent(image, 7, 8), isTrue);

      expect(_capturedGetPixelArgs, (imageAddress: 0xD07, x: 1, y: 2));
      expect(_capturedMipmapArgs, (
        imageAddress: 0xD07,
        left: 0.5,
        top: 1.5,
        right: 2.5,
        bottom: 3.5,
      ));
      expect(_capturedGetAlphaArgs, (imageAddress: 0xD07, x: 3, y: 4));
      expect(_capturedPutPixelArgs, (
        imageAddress: 0xD07,
        x: 5,
        y: 6,
        color: const TcodColor(r: 70, g: 80, b: 90),
      ));
      expect(_capturedKeyColorArgs, (
        imageAddress: 0xD07,
        color: const TcodColor(r: 1, g: 2, b: 3),
      ));
      expect(_capturedTransparentArgs, (imageAddress: 0xD07, x: 7, y: 8));
    });

    test('transform and blit methods route arguments', () {
      final calls = TcodImageNativeCalls(_fakeBindings);
      final image = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD08);
      final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC02);

      calls.clear(image, const TcodColor(r: 1, g: 2, b: 3));
      calls.invert(image);
      calls.flipHorizontal(image);
      calls.rotate90(image, 3);
      calls.flipVertical(image);
      calls.scale(image, width: 8, height: 9);
      calls.blit(
        image,
        console,
        x: 1.25,
        y: 2.5,
        backgroundFlag: TcodBackgroundFlag.add,
        scaleX: 1.5,
        scaleY: 2,
        angle: 0.75,
      );
      calls.blitRect(
        image,
        console,
        x: 2,
        y: 3,
        width: -1,
        height: -1,
        backgroundFlag: TcodBackgroundFlag.multiply,
      );
      calls.blit2x(
        image,
        console,
        x: 4,
        y: 5,
        sourceX: 6,
        sourceY: 7,
        width: 8,
        height: 9,
      );

      expect(_capturedClearArgs, (
        imageAddress: 0xD08,
        color: const TcodColor(r: 1, g: 2, b: 3),
      ));
      expect(_capturedInvertAddress, 0xD08);
      expect(_capturedHFlipAddress, 0xD08);
      expect(_capturedRotateArgs, (imageAddress: 0xD08, rotations: 3));
      expect(_capturedVFlipAddress, 0xD08);
      expect(_capturedScaleArgs, (imageAddress: 0xD08, width: 8, height: 9));
      expect(_capturedBlitArgs, (
        imageAddress: 0xD08,
        consoleAddress: 0xC02,
        x: 1.25,
        y: 2.5,
        backgroundFlag: TcodBackgroundFlag.add.value,
        scaleX: 1.5,
        scaleY: 2,
        angle: 0.75,
      ));
      expect(_capturedBlitRectArgs, (
        imageAddress: 0xD08,
        consoleAddress: 0xC02,
        x: 2,
        y: 3,
        width: -1,
        height: -1,
        backgroundFlag: TcodBackgroundFlag.multiply.value,
      ));
      expect(_capturedBlit2xArgs, (
        imageAddress: 0xD08,
        consoleAddress: 0xC02,
        x: 4,
        y: 5,
        sourceX: 6,
        sourceY: 7,
        width: 8,
        height: 9,
      ));
    });

    test('blit2x rejects null image and console pointers', () {
      final calls = TcodImageNativeCalls(_fakeBindings);
      final image = ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD0A);
      final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC03);

      expect(
        () => calls.blit2x(
          ffi.nullptr,
          console,
          x: 0,
          y: 0,
          sourceX: 0,
          sourceY: 0,
          width: -1,
          height: -1,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.blit2x(
          image,
          ffi.nullptr,
          x: 0,
          y: 0,
          sourceX: 0,
          sourceY: 0,
          width: -1,
          height: -1,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('deleteImage routes to TCOD_image_delete', () {
      final calls = TcodImageNativeCalls(_fakeBindings);

      calls.deleteImage(ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xD09));

      expect(_deletedImageAddress, 0xD09);
    });
  });
}

int? _deletedImageAddress;

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
}

ffi.Pointer<bindings.TCOD_Image> _fakeImageNew(int width, int height) {
  _capturedCreateArgs = (width: width, height: height);
  return _createdImagePointer;
}

ffi.Pointer<bindings.TCOD_Image> _fakeImageFromConsole(
  ffi.Pointer<bindings.TCOD_Console> console,
) {
  _capturedFromConsoleAddress = console.address;
  return _createdImagePointer;
}

void _fakeImageRefreshConsole(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
) {
  _capturedRefreshArgs = (
    imageAddress: image.address,
    consoleAddress: console.address,
  );
}

void _fakeImageClear(
  ffi.Pointer<bindings.TCOD_Image> image,
  bindings.TCOD_color_t color,
) {
  _capturedClearArgs = (imageAddress: image.address, color: _fromColor(color));
}

void _fakeImageInvert(ffi.Pointer<bindings.TCOD_Image> image) {
  _capturedInvertAddress = image.address;
}

void _fakeImageHFlip(ffi.Pointer<bindings.TCOD_Image> image) {
  _capturedHFlipAddress = image.address;
}

void _fakeImageRotate(ffi.Pointer<bindings.TCOD_Image> image, int rotations) {
  _capturedRotateArgs = (imageAddress: image.address, rotations: rotations);
}

void _fakeImageVFlip(ffi.Pointer<bindings.TCOD_Image> image) {
  _capturedVFlipAddress = image.address;
}

void _fakeImageScale(
  ffi.Pointer<bindings.TCOD_Image> image,
  int width,
  int height,
) {
  _capturedScaleArgs = (
    imageAddress: image.address,
    width: width,
    height: height,
  );
}

ffi.Pointer<bindings.TCOD_Image> _fakeImageLoad(ffi.Pointer<ffi.Char> path) {
  _capturedLoadPath = path.cast<pkg_ffi.Utf8>().toDartString();
  return _loadedImagePointer;
}

int _fakeImageSave(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<ffi.Char> path,
) {
  _capturedSaveArgs = (
    imageAddress: image.address,
    path: path.cast<pkg_ffi.Utf8>().toDartString(),
  );
  final saveErrorMessage = _nextSaveErrorMessage;
  if (_nextSaveResult != 0 && saveErrorMessage != null) {
    _setFakeErrorMessage(saveErrorMessage);
  }
  return _nextSaveResult;
}

void _fakeImageGetSize(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<ffi.Int> width,
  ffi.Pointer<ffi.Int> height,
) {
  width.value = _nextSize.width;
  height.value = _nextSize.height;
}

bindings.TCOD_color_t _fakeImageGetPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
) {
  _capturedGetPixelArgs = (imageAddress: image.address, x: x, y: y);
  return _toColor(_nextPixel);
}

bindings.TCOD_color_t _fakeImageGetMipmapPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  double left,
  double top,
  double right,
  double bottom,
) {
  _capturedMipmapArgs = (
    imageAddress: image.address,
    left: left,
    top: top,
    right: right,
    bottom: bottom,
  );
  return _toColor(_nextMipmapPixel);
}

int _fakeImageGetAlpha(ffi.Pointer<bindings.TCOD_Image> image, int x, int y) {
  _capturedGetAlphaArgs = (imageAddress: image.address, x: x, y: y);
  return _nextAlpha;
}

void _fakeImagePutPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
  bindings.TCOD_color_t color,
) {
  _capturedPutPixelArgs = (
    imageAddress: image.address,
    x: x,
    y: y,
    color: _fromColor(color),
  );
}

void _fakeImageDelete(ffi.Pointer<bindings.TCOD_Image> image) {
  _deletedImageAddress = image.address;
}

void _fakeImageSetKeyColor(
  ffi.Pointer<bindings.TCOD_Image> image,
  bindings.TCOD_color_t color,
) {
  _capturedKeyColorArgs = (
    imageAddress: image.address,
    color: _fromColor(color),
  );
}

bool _fakeImageTransparent(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
) {
  _capturedTransparentArgs = (imageAddress: image.address, x: x, y: y);
  return _nextTransparent;
}

void _fakeImageBlit(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
  double x,
  double y,
  int backgroundFlag,
  double scaleX,
  double scaleY,
  double angle,
) {
  _capturedBlitArgs = (
    imageAddress: image.address,
    consoleAddress: console.address,
    x: x,
    y: y,
    backgroundFlag: backgroundFlag,
    scaleX: scaleX,
    scaleY: scaleY,
    angle: angle,
  );
}

void _fakeImageBlitRect(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  int backgroundFlag,
) {
  _capturedBlitRectArgs = (
    imageAddress: image.address,
    consoleAddress: console.address,
    x: x,
    y: y,
    width: width,
    height: height,
    backgroundFlag: backgroundFlag,
  );
}

void _fakeImageBlit2x(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int sourceX,
  int sourceY,
  int width,
  int height,
) {
  _capturedBlit2xArgs = (
    imageAddress: image.address,
    consoleAddress: console.address,
    x: x,
    y: y,
    sourceX: sourceX,
    sourceY: sourceY,
    width: width,
    height: height,
  );
}

bindings.TCOD_color_t _toColor(TcodColor color) {
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = color.r
    ..g = color.g
    ..b = color.b;
}

TcodColor _fromColor(bindings.TCOD_color_t color) {
  return TcodColor(r: color.r, g: color.g, b: color.b);
}

void _setFakeErrorMessage(String message) {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
  }
  _fakeErrorPointer = message
      .toNativeUtf8(allocator: pkg_ffi.calloc)
      .cast<ffi.Char>();
}

void _resetFakeState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }
  _createdImagePointer = ffi.nullptr;
  _loadedImagePointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _capturedFromConsoleAddress = null;
  _capturedRefreshArgs = null;
  _capturedClearArgs = null;
  _capturedInvertAddress = null;
  _capturedHFlipAddress = null;
  _capturedRotateArgs = null;
  _capturedVFlipAddress = null;
  _capturedScaleArgs = null;
  _capturedLoadPath = null;
  _capturedSaveArgs = null;
  _nextSize = (width: 0, height: 0);
  _capturedGetPixelArgs = null;
  _capturedMipmapArgs = null;
  _capturedGetAlphaArgs = null;
  _capturedPutPixelArgs = null;
  _capturedKeyColorArgs = null;
  _capturedTransparentArgs = null;
  _capturedBlitArgs = null;
  _capturedBlitRectArgs = null;
  _capturedBlit2xArgs = null;
  _nextPixel = const TcodColor(r: 0, g: 0, b: 0);
  _nextMipmapPixel = const TcodColor(r: 0, g: 0, b: 0);
  _nextAlpha = 0;
  _nextTransparent = false;
  _nextSaveResult = 0;
  _nextSaveErrorMessage = null;
  _deletedImageAddress = null;
}
