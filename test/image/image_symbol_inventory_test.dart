import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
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

void main() {
  group('P11-06 image symbol inventory', () {
    test('uses the selected image symbols', () {
      final lookedUpSymbols = <String>[];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);
        return switch (symbolName) {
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
            _fakeImageColor,
          ).cast<T>(),
          'TCOD_image_invert' => ffi.Pointer.fromFunction<_ImageVoidNative>(
            _fakeImageVoid,
          ).cast<T>(),
          'TCOD_image_hflip' => ffi.Pointer.fromFunction<_ImageVoidNative>(
            _fakeImageVoid,
          ).cast<T>(),
          'TCOD_image_rotate90' => ffi.Pointer.fromFunction<_ImageRotateNative>(
            _fakeImageRotate,
          ).cast<T>(),
          'TCOD_image_vflip' => ffi.Pointer.fromFunction<_ImageVoidNative>(
            _fakeImageVoid,
          ).cast<T>(),
          'TCOD_image_scale' => ffi.Pointer.fromFunction<_ImageScaleNative>(
            _fakeImageScale,
          ).cast<T>(),
          'TCOD_image_load' => ffi.Pointer.fromFunction<_ImageLoadNative>(
            _fakeImageLoad,
          ).cast<T>(),
          'TCOD_image_save' => ffi.Pointer.fromFunction<_ImageSaveNative>(
            _fakeImageSave,
            0,
          ).cast<T>(),
          'TCOD_image_get_size' =>
            ffi.Pointer.fromFunction<_ImageGetSizeNative>(
              _fakeImageGetSize,
            ).cast<T>(),
          'TCOD_image_get_pixel' =>
            ffi.Pointer.fromFunction<_ImageGetPixelNative>(
              _fakeImageGetPixel,
            ).cast<T>(),
          'TCOD_image_get_mipmap_pixel' =>
            ffi.Pointer.fromFunction<_ImageGetMipmapPixelNative>(
              _fakeImageGetMipmapPixel,
            ).cast<T>(),
          'TCOD_image_get_alpha' =>
            ffi.Pointer.fromFunction<_ImageGetAlphaNative>(
              _fakeImageGetAlpha,
              0,
            ).cast<T>(),
          'TCOD_image_put_pixel' =>
            ffi.Pointer.fromFunction<_ImagePutPixelNative>(
              _fakeImagePutPixel,
            ).cast<T>(),
          'TCOD_image_delete' => ffi.Pointer.fromFunction<_ImageVoidNative>(
            _fakeImageVoid,
          ).cast<T>(),
          'TCOD_image_set_key_color' =>
            ffi.Pointer.fromFunction<_ImageColorNative>(
              _fakeImageColor,
            ).cast<T>(),
          'TCOD_image_is_pixel_transparent' =>
            ffi.Pointer.fromFunction<_ImageTransparentNative>(
              _fakeImageTransparent,
              false,
            ).cast<T>(),
          'TCOD_image_blit' => ffi.Pointer.fromFunction<_ImageBlitNative>(
            _fakeImageBlit,
          ).cast<T>(),
          'TCOD_image_blit_rect' =>
            ffi.Pointer.fromFunction<_ImageBlitRectNative>(
              _fakeImageBlitRect,
            ).cast<T>(),
          'TCOD_image_blit_2x' => ffi.Pointer.fromFunction<_ImageBlit2xNative>(
            _fakeImageBlit2x,
          ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });

      final image = bindingsLibrary.TCOD_image_new(3, 2);
      final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xB01);
      final path = 'image.png'.toNativeUtf8().cast<ffi.Char>();
      final width = pkg_ffi.calloc<ffi.Int>();
      final height = pkg_ffi.calloc<ffi.Int>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(path.cast<ffi.Void>())
          ..free(width)
          ..free(height);
      });

      bindingsLibrary.TCOD_image_from_console(console);
      bindingsLibrary.TCOD_image_refresh_console(image, console);
      bindingsLibrary.TCOD_image_clear(image, _color(1, 2, 3));
      bindingsLibrary.TCOD_image_invert(image);
      bindingsLibrary.TCOD_image_hflip(image);
      bindingsLibrary.TCOD_image_rotate90(image, 1);
      bindingsLibrary.TCOD_image_vflip(image);
      bindingsLibrary.TCOD_image_scale(image, 6, 4);
      bindingsLibrary.TCOD_image_load(path);
      bindingsLibrary.TCOD_image_save(image, path);
      bindingsLibrary.TCOD_image_get_size(image, width, height);
      bindingsLibrary.TCOD_image_get_pixel(image, 1, 1);
      bindingsLibrary.TCOD_image_get_mipmap_pixel(image, 0, 0, 1, 1);
      bindingsLibrary.TCOD_image_get_alpha(image, 1, 1);
      bindingsLibrary.TCOD_image_put_pixel(image, 1, 1, _color(4, 5, 6));
      bindingsLibrary.TCOD_image_set_key_color(image, _color(7, 8, 9));
      bindingsLibrary.TCOD_image_is_pixel_transparent(image, 1, 1);
      bindingsLibrary.TCOD_image_blit(
        image,
        console,
        1,
        2,
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
        1,
        1,
        0,
      );
      bindingsLibrary.TCOD_image_blit_rect(
        image,
        console,
        0,
        0,
        -1,
        -1,
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
      );
      bindingsLibrary.TCOD_image_blit_2x(image, console, 0, 0, 0, 0, -1, -1);
      bindingsLibrary.TCOD_image_delete(image);

      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_image_new',
          'TCOD_image_from_console',
          'TCOD_image_refresh_console',
          'TCOD_image_clear',
          'TCOD_image_invert',
          'TCOD_image_hflip',
          'TCOD_image_rotate90',
          'TCOD_image_vflip',
          'TCOD_image_scale',
          'TCOD_image_load',
          'TCOD_image_save',
          'TCOD_image_get_size',
          'TCOD_image_get_pixel',
          'TCOD_image_get_mipmap_pixel',
          'TCOD_image_get_alpha',
          'TCOD_image_put_pixel',
          'TCOD_image_set_key_color',
          'TCOD_image_is_pixel_transparent',
          'TCOD_image_blit',
          'TCOD_image_blit_rect',
          'TCOD_image_blit_2x',
          'TCOD_image_delete',
        ]),
      );
    });
  });
}

ffi.Pointer<ffi.Char> _fakeGetError() => ffi.nullptr;

void _fakeClearError() {}

ffi.Pointer<bindings.TCOD_Image> _fakeImageNew(int width, int height) {
  return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA01);
}

ffi.Pointer<bindings.TCOD_Image> _fakeImageFromConsole(
  ffi.Pointer<bindings.TCOD_Console> console,
) {
  return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA02);
}

void _fakeImageRefreshConsole(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
) {}

void _fakeImageColor(
  ffi.Pointer<bindings.TCOD_Image> image,
  bindings.TCOD_color_t color,
) {}

void _fakeImageVoid(ffi.Pointer<bindings.TCOD_Image> image) {}

void _fakeImageRotate(ffi.Pointer<bindings.TCOD_Image> image, int rotations) {}

void _fakeImageScale(
  ffi.Pointer<bindings.TCOD_Image> image,
  int width,
  int height,
) {}

ffi.Pointer<bindings.TCOD_Image> _fakeImageLoad(ffi.Pointer<ffi.Char> path) {
  return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA03);
}

int _fakeImageSave(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<ffi.Char> path,
) {
  return 0;
}

void _fakeImageGetSize(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<ffi.Int> width,
  ffi.Pointer<ffi.Int> height,
) {
  width.value = 3;
  height.value = 2;
}

bindings.TCOD_color_t _fakeImageGetPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
) {
  return _color(10, 11, 12);
}

bindings.TCOD_color_t _fakeImageGetMipmapPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  double left,
  double top,
  double right,
  double bottom,
) {
  return _color(13, 14, 15);
}

int _fakeImageGetAlpha(ffi.Pointer<bindings.TCOD_Image> image, int x, int y) {
  return 255;
}

void _fakeImagePutPixel(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
  bindings.TCOD_color_t color,
) {}

bool _fakeImageTransparent(
  ffi.Pointer<bindings.TCOD_Image> image,
  int x,
  int y,
) {
  return true;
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
) {}

void _fakeImageBlitRect(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  int backgroundFlag,
) {}

void _fakeImageBlit2x(
  ffi.Pointer<bindings.TCOD_Image> image,
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int sourceX,
  int sourceY,
  int width,
  int height,
) {}

bindings.TCOD_color_t _color(int r, int g, int b) {
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = r
    ..g = g
    ..b = b;
}
