import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/src/tcod_color.dart';
import '../../console/src/tcod_console_options.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for libtcod image calls.
final class TcodImageNativeCalls {
  TcodImageNativeCalls(this._bindingsLibrary);

  factory TcodImageNativeCalls.forDefaultRuntime() {
    return TcodImageNativeCalls(tcodDefaultBindings());
  }

  factory TcodImageNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodImageNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Image> createImage({
    required int width,
    required int height,
  }) {
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_image_new(width, height),
      operation: 'create image',
      nativeSymbol: 'TCOD_image_new',
      fallbackMessage: 'Image allocation returned NULL.',
    );
  }

  ffi.Pointer<bindings.TCOD_Image> loadImage(String path) {
    return withNativeAllocationScope((scope) {
      final pathPointer = scope.allocateUtf8(path);
      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_image_load(pathPointer),
        operation: 'load image',
        nativeSymbol: 'TCOD_image_load',
        fallbackMessage: 'Image loading returned NULL.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_Image> fromConsole(
    ffi.Pointer<bindings.TCOD_Console> console,
  ) {
    requireNonNullPointer(
      console,
      operation: 'create image from console',
      nativeSymbol: 'TCOD_image_from_console',
    );
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_image_from_console(console),
      operation: 'create image from console',
      nativeSymbol: 'TCOD_image_from_console',
      fallbackMessage: 'Console image capture returned NULL.',
    );
  }

  void refreshConsole(
    ffi.Pointer<bindings.TCOD_Image> image,
    ffi.Pointer<bindings.TCOD_Console> console,
  ) {
    requireNonNullPointer(
      image,
      operation: 'refresh image from console',
      nativeSymbol: 'TCOD_image_refresh_console',
    );
    requireNonNullPointer(
      console,
      operation: 'refresh image from console',
      nativeSymbol: 'TCOD_image_refresh_console',
    );
    _bindingsLibrary.TCOD_image_refresh_console(image, console);
  }

  void deleteImage(ffi.Pointer<bindings.TCOD_Image> image) {
    requireNonNullPointer(
      image,
      operation: 'delete image',
      nativeSymbol: 'TCOD_image_delete',
    );
    _bindingsLibrary.TCOD_image_delete(image);
  }

  void clear(ffi.Pointer<bindings.TCOD_Image> image, TcodColor color) {
    requireNonNullPointer(
      image,
      operation: 'clear image',
      nativeSymbol: 'TCOD_image_clear',
    );
    _bindingsLibrary.TCOD_image_clear(image, _toNativeColor(color, 'color'));
  }

  void invert(ffi.Pointer<bindings.TCOD_Image> image) {
    requireNonNullPointer(
      image,
      operation: 'invert image',
      nativeSymbol: 'TCOD_image_invert',
    );
    _bindingsLibrary.TCOD_image_invert(image);
  }

  void flipHorizontal(ffi.Pointer<bindings.TCOD_Image> image) {
    requireNonNullPointer(
      image,
      operation: 'flip image horizontally',
      nativeSymbol: 'TCOD_image_hflip',
    );
    _bindingsLibrary.TCOD_image_hflip(image);
  }

  void rotate90(ffi.Pointer<bindings.TCOD_Image> image, int rotations) {
    requireNonNullPointer(
      image,
      operation: 'rotate image',
      nativeSymbol: 'TCOD_image_rotate90',
    );
    _bindingsLibrary.TCOD_image_rotate90(image, rotations);
  }

  void flipVertical(ffi.Pointer<bindings.TCOD_Image> image) {
    requireNonNullPointer(
      image,
      operation: 'flip image vertically',
      nativeSymbol: 'TCOD_image_vflip',
    );
    _bindingsLibrary.TCOD_image_vflip(image);
  }

  void scale(
    ffi.Pointer<bindings.TCOD_Image> image, {
    required int width,
    required int height,
  }) {
    requireNonNullPointer(
      image,
      operation: 'scale image',
      nativeSymbol: 'TCOD_image_scale',
    );
    _bindingsLibrary.TCOD_image_scale(image, width, height);
  }

  void save(ffi.Pointer<bindings.TCOD_Image> image, String path) {
    requireNonNullPointer(
      image,
      operation: 'save image',
      nativeSymbol: 'TCOD_image_save',
    );
    withNativeAllocationScope((scope) {
      final pathPointer = scope.allocateUtf8(path);
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_image_save(image, pathPointer),
        operation: 'save image',
        nativeSymbol: 'TCOD_image_save',
      );
    });
  }

  ({int width, int height}) size(ffi.Pointer<bindings.TCOD_Image> image) {
    requireNonNullPointer(
      image,
      operation: 'get image size',
      nativeSymbol: 'TCOD_image_get_size',
    );
    return withNativeAllocationScope((scope) {
      final widthPointer = scope.allocate<ffi.Int>();
      final heightPointer = scope.allocate<ffi.Int>();
      _bindingsLibrary.TCOD_image_get_size(image, widthPointer, heightPointer);
      return (width: widthPointer.value, height: heightPointer.value);
    });
  }

  TcodColor getPixel(ffi.Pointer<bindings.TCOD_Image> image, int x, int y) {
    requireNonNullPointer(
      image,
      operation: 'get image pixel',
      nativeSymbol: 'TCOD_image_get_pixel',
    );
    return _fromNativeColor(_bindingsLibrary.TCOD_image_get_pixel(image, x, y));
  }

  TcodColor getMipmapPixel(
    ffi.Pointer<bindings.TCOD_Image> image, {
    required double left,
    required double top,
    required double right,
    required double bottom,
  }) {
    requireNonNullPointer(
      image,
      operation: 'get image mipmap pixel',
      nativeSymbol: 'TCOD_image_get_mipmap_pixel',
    );
    return _fromNativeColor(
      _bindingsLibrary.TCOD_image_get_mipmap_pixel(
        image,
        left,
        top,
        right,
        bottom,
      ),
    );
  }

  int getAlpha(ffi.Pointer<bindings.TCOD_Image> image, int x, int y) {
    requireNonNullPointer(
      image,
      operation: 'get image alpha',
      nativeSymbol: 'TCOD_image_get_alpha',
    );
    return _bindingsLibrary.TCOD_image_get_alpha(image, x, y);
  }

  void putPixel(
    ffi.Pointer<bindings.TCOD_Image> image,
    int x,
    int y,
    TcodColor color,
  ) {
    requireNonNullPointer(
      image,
      operation: 'put image pixel',
      nativeSymbol: 'TCOD_image_put_pixel',
    );
    _bindingsLibrary.TCOD_image_put_pixel(
      image,
      x,
      y,
      _toNativeColor(color, 'color'),
    );
  }

  void setKeyColor(ffi.Pointer<bindings.TCOD_Image> image, TcodColor color) {
    requireNonNullPointer(
      image,
      operation: 'set image key color',
      nativeSymbol: 'TCOD_image_set_key_color',
    );
    _bindingsLibrary.TCOD_image_set_key_color(
      image,
      _toNativeColor(color, 'color'),
    );
  }

  bool isPixelTransparent(
    ffi.Pointer<bindings.TCOD_Image> image,
    int x,
    int y,
  ) {
    requireNonNullPointer(
      image,
      operation: 'check image pixel transparency',
      nativeSymbol: 'TCOD_image_is_pixel_transparent',
    );
    return _bindingsLibrary.TCOD_image_is_pixel_transparent(image, x, y);
  }

  void blit(
    ffi.Pointer<bindings.TCOD_Image> image,
    ffi.Pointer<bindings.TCOD_Console> console, {
    required double x,
    required double y,
    required TcodBackgroundFlag backgroundFlag,
    required double scaleX,
    required double scaleY,
    required double angle,
  }) {
    requireNonNullPointer(
      image,
      operation: 'blit image',
      nativeSymbol: 'TCOD_image_blit',
    );
    requireNonNullPointer(
      console,
      operation: 'blit image',
      nativeSymbol: 'TCOD_image_blit',
    );
    _bindingsLibrary.TCOD_image_blit(
      image,
      console,
      x,
      y,
      backgroundFlag.nativeValue,
      scaleX,
      scaleY,
      angle,
    );
  }

  void blitRect(
    ffi.Pointer<bindings.TCOD_Image> image,
    ffi.Pointer<bindings.TCOD_Console> console, {
    required int x,
    required int y,
    required int width,
    required int height,
    required TcodBackgroundFlag backgroundFlag,
  }) {
    requireNonNullPointer(
      image,
      operation: 'blit image rect',
      nativeSymbol: 'TCOD_image_blit_rect',
    );
    requireNonNullPointer(
      console,
      operation: 'blit image rect',
      nativeSymbol: 'TCOD_image_blit_rect',
    );
    _bindingsLibrary.TCOD_image_blit_rect(
      image,
      console,
      x,
      y,
      width,
      height,
      backgroundFlag.nativeValue,
    );
  }

  void blit2x(
    ffi.Pointer<bindings.TCOD_Image> image,
    ffi.Pointer<bindings.TCOD_Console> console, {
    required int x,
    required int y,
    required int sourceX,
    required int sourceY,
    required int width,
    required int height,
  }) {
    requireNonNullPointer(
      image,
      operation: 'blit image 2x',
      nativeSymbol: 'TCOD_image_blit_2x',
    );
    requireNonNullPointer(
      console,
      operation: 'blit image 2x',
      nativeSymbol: 'TCOD_image_blit_2x',
    );
    _bindingsLibrary.TCOD_image_blit_2x(
      image,
      console,
      x,
      y,
      sourceX,
      sourceY,
      width,
      height,
    );
  }
}

bindings.TCOD_color_t _toNativeColor(TcodColor color, String name) {
  requireValidTcodColor(color, name);
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = color.r
    ..g = color.g
    ..b = color.b;
}

TcodColor _fromNativeColor(bindings.TCOD_color_t color) {
  return TcodColor(r: color.r, g: color.g, b: color.b);
}
