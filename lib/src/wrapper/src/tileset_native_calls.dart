import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:ffi/ffi.dart' as pkg_ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/color.dart';
import '../../runtime/src/tcod_exception.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for tileset load/delete calls.
final class TcodTilesetNativeCalls {
  TcodTilesetNativeCalls(this._bindingsLibrary);

  factory TcodTilesetNativeCalls.forDefaultRuntime() {
    return TcodTilesetNativeCalls(tcodDefaultBindings());
  }

  factory TcodTilesetNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodTilesetNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  // Each tileset retains its native calls through the delete callback.
  // libtcod copies the pixels before returning, so one staging buffer suffices.
  ffi.Pointer<ffi.Uint8> _tileBuffer = ffi.nullptr;
  int _tileCapacity = 0;

  ffi.Pointer<bindings.TCOD_Tileset> createTileset({
    required int tileWidth,
    required int tileHeight,
  }) {
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_tileset_new(tileWidth, tileHeight),
      operation: 'create tileset',
      nativeSymbol: 'TCOD_tileset_new',
      fallbackMessage: 'Tileset creation returned NULL.',
    );
  }

  ffi.Pointer<bindings.TCOD_Tileset> loadTilesheet({
    required String path,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    return withNativeAllocationScope((scope) {
      final pathPointer = scope.allocateUtf8(path);
      final charmapPointer = _marshalCharmap(charmap, scope);

      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_tileset_load(
          pathPointer,
          columns,
          rows,
          charmap.length,
          charmapPointer,
        ),
        operation: 'load tileset',
        nativeSymbol: 'TCOD_tileset_load',
        fallbackMessage: 'Tileset PNG load returned NULL.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_Tileset> loadTilesheetFromMemory({
    required Uint8List bytes,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    return withNativeAllocationScope((scope) {
      final bytesPointer = _marshalBytes(bytes, scope);
      final charmapPointer = _marshalCharmap(charmap, scope);

      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_tileset_load_mem(
          bytes.length,
          bytesPointer,
          columns,
          rows,
          charmap.length,
          charmapPointer,
        ),
        operation: 'load tileset from memory',
        nativeSymbol: 'TCOD_tileset_load_mem',
        fallbackMessage: 'Tileset memory PNG load returned NULL.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_Tileset> loadRaw({
    required int width,
    required int height,
    required List<TcodColor> pixels,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    return withNativeAllocationScope((scope) {
      final pixelsPointer = _marshalRgbaPixels(pixels, scope);
      final charmapPointer = _marshalCharmap(charmap, scope);

      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_tileset_load_raw(
          width,
          height,
          pixelsPointer,
          columns,
          rows,
          charmap.length,
          charmapPointer,
        ),
        operation: 'load raw tileset',
        nativeSymbol: 'TCOD_tileset_load_raw',
        fallbackMessage: 'Raw tileset load returned NULL.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_Tileset> loadBdfFromMemory({
    required Uint8List bytes,
  }) {
    return withNativeAllocationScope((scope) {
      // The BDF parser uses strtol. Terminate the buffer even when the file
      // ends inside a number, while passing only the original byte count.
      final buffer = scope.allocateArray<ffi.Uint8>(bytes.length + 1);
      buffer.asTypedList(bytes.length).setAll(0, bytes);
      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_load_bdf_memory(
          bytes.length,
          buffer.cast<ffi.UnsignedChar>(),
        ),
        operation: 'load BDF tileset',
        nativeSymbol: 'TCOD_load_bdf_memory',
        fallbackMessage: 'BDF tileset load returned NULL.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_Tileset> loadTrueType({
    required String path,
    required int tileWidth,
    required int tileHeight,
  }) {
    return withNativeAllocationScope((scope) {
      final pathPointer = scope.allocateUtf8(path);

      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_load_truetype_font_(
          pathPointer,
          tileWidth,
          tileHeight,
        ),
        operation: 'load TrueType tileset',
        nativeSymbol: 'TCOD_load_truetype_font_',
        fallbackMessage: 'TrueType tileset load returned NULL.',
      );
    });
  }

  void deleteTileset(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
    requireNonNullPointer(
      tileset,
      operation: 'delete tileset',
      nativeSymbol: 'TCOD_tileset_delete',
    );
    if (_tileBuffer != ffi.nullptr) {
      pkg_ffi.malloc.free(_tileBuffer);
      _tileBuffer = ffi.nullptr;
      _tileCapacity = 0;
    }
    _bindingsLibrary.TCOD_tileset_delete(tileset);
  }

  ({int width, int height, Uint8List pixels}) renderToRgba(
    ffi.Pointer<bindings.TCOD_Tileset> tileset,
    ffi.Pointer<bindings.TCOD_Console> console, {
    required int width,
    required int height,
  }) {
    const operation = 'render console to RGBA';
    // libtcod calculates pixel offsets with signed C ints.
    const maxSurfaceBytes = 0x7fffffff;
    if (width <= 0 || height <= 0 || width > maxSurfaceBytes ~/ 4 ~/ height) {
      throw RangeError(
        'RGBA surface dimensions out of range: ${width}x$height.',
      );
    }

    return withNativeAllocationScope((scope) {
      final surfaceOut = scope.allocateOutPointer<bindings.SDL_Surface>();
      // libtcod 2.3.4 assumes surface allocation succeeds. Supply a checked
      // surface in the same format so that libtcod can reuse it.
      final format = Endian.host == Endian.little
          ? bindings.SDL_PixelFormat.SDL_PIXELFORMAT_ABGR8888
          : bindings.SDL_PixelFormat.SDL_PIXELFORMAT_RGBA8888;
      surfaceOut.value = _bindingsLibrary.SDL_CreateSurface(
        width,
        height,
        format,
      );
      if (surfaceOut.value == ffi.nullptr) {
        final error = _bindingsLibrary.SDL_GetError();
        throw TcodNativeException(
          operation: operation,
          nativeSymbol: 'SDL_CreateSurface',
          nativeMessage: error == ffi.nullptr
              ? null
              : error.cast<pkg_ffi.Utf8>().toDartString(),
          fallbackMessage: 'SDL could not allocate the RGBA surface.',
        );
      }

      try {
        callAndRequireSuccess(
          _bindingsLibrary,
          () => _bindingsLibrary.TCOD_tileset_render_to_surface(
            tileset,
            console,
            ffi.nullptr,
            surfaceOut,
          ),
          operation: operation,
          nativeSymbol: 'TCOD_tileset_render_to_surface',
        );
        final surface = surfaceOut.value.ref;
        final rowBytes = width * 4;
        final pixels = Uint8List(rowBytes * height);
        final nativePixels = surface.pixels.cast<ffi.Uint8>();
        for (var y = 0; y < height; y++) {
          final row = (nativePixels + y * surface.pitch).asTypedList(rowBytes);
          pixels.setRange(y * rowBytes, (y + 1) * rowBytes, row);
        }
        return (width: width, height: height, pixels: pixels);
      } finally {
        _bindingsLibrary.SDL_DestroySurface(surfaceOut.value);
      }
    });
  }

  int getTileWidth(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
    requireNonNullPointer(
      tileset,
      operation: 'get tileset tile width',
      nativeSymbol: 'TCOD_tileset_get_tile_width_',
    );
    return _bindingsLibrary.TCOD_tileset_get_tile_width_(tileset);
  }

  int getTileHeight(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
    requireNonNullPointer(
      tileset,
      operation: 'get tileset tile height',
      nativeSymbol: 'TCOD_tileset_get_tile_height_',
    );
    return _bindingsLibrary.TCOD_tileset_get_tile_height_(tileset);
  }

  bool getTileInto(
    ffi.Pointer<bindings.TCOD_Tileset> tileset,
    int codePoint,
    List<TcodColor> out,
  ) {
    requireNonNullPointer(
      tileset,
      operation: 'get tileset tile',
      nativeSymbol: 'TCOD_tileset_get_tile_',
    );
    return withNativeAllocationScope((scope) {
      final buffer = scope.allocateArray<bindings.TCOD_ColorRGBA>(out.length);
      clearNativeError(_bindingsLibrary);
      final error = _bindingsLibrary.TCOD_tileset_get_tile_(
        tileset,
        codePoint,
        buffer,
      );
      if (error == bindings.TCOD_Error.TCOD_E_OK ||
          error == bindings.TCOD_Error.TCOD_E_WARN) {
        for (var index = 0; index < out.length; index++) {
          out[index] = _fromNativeRgba(buffer[index]);
        }
        return true;
      }
      // With a non-null tileset, libtcod reports an unassigned code point
      // as TCOD_E_INVALID_ARGUMENT, even when it supplies an error message.
      if (error == bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT) {
        clearNativeError(_bindingsLibrary);
        return false;
      }
      final nativeMessage = readNativeErrorMessage(_bindingsLibrary);
      if (nativeMessage == null) {
        return false;
      }
      throw TcodNativeException(
        operation: 'get tileset tile',
        nativeSymbol: 'TCOD_tileset_get_tile_',
        errorCode: error.value,
        nativeMessage: nativeMessage,
        fallbackMessage: 'Native libtcod call returned ${error.name}.',
      );
    });
  }

  ffi.Pointer<bindings.TCOD_ColorRGBA> getTile(
    ffi.Pointer<bindings.TCOD_Tileset> tileset,
    int codePoint,
  ) {
    requireNonNullPointer(
      tileset,
      operation: 'get tileset tile pointer',
      nativeSymbol: 'TCOD_tileset_get_tile',
    );
    return _bindingsLibrary.TCOD_tileset_get_tile(tileset, codePoint);
  }

  void setTile(
    ffi.Pointer<bindings.TCOD_Tileset> tileset,
    int codePoint,
    Uint8List rgba,
  ) {
    requireNonNullPointer(
      tileset,
      operation: 'set tileset tile',
      nativeSymbol: 'TCOD_tileset_set_tile_',
    );
    if (_tileCapacity < rgba.length) {
      final buffer = pkg_ffi.malloc<ffi.Uint8>(rgba.length);
      if (_tileBuffer != ffi.nullptr) pkg_ffi.malloc.free(_tileBuffer);
      _tileBuffer = buffer;
      _tileCapacity = rgba.length;
    }
    _tileBuffer.asTypedList(rgba.length).setAll(0, rgba);
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_tileset_set_tile_(
        tileset,
        codePoint,
        _tileBuffer.cast(),
      ),
      operation: 'set tileset tile',
      nativeSymbol: 'TCOD_tileset_set_tile_',
    );
  }

  void assignTile(
    ffi.Pointer<bindings.TCOD_Tileset> tileset, {
    required int tileId,
    required int codePoint,
  }) {
    requireNonNullPointer(
      tileset,
      operation: 'assign tileset tile',
      nativeSymbol: 'TCOD_tileset_assign_tile',
    );
    callAndRequireNonNegativeResult(
      _bindingsLibrary,
      () =>
          _bindingsLibrary.TCOD_tileset_assign_tile(tileset, tileId, codePoint),
      operation: 'assign tileset tile',
      nativeSymbol: 'TCOD_tileset_assign_tile',
    );
  }

  ffi.Pointer<bindings.TCOD_Tileset> getDefaultTileset() {
    return _bindingsLibrary.TCOD_get_default_tileset();
  }

  void setDefaultTileset(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
    _bindingsLibrary.TCOD_set_default_tileset(tileset);
  }

  ffi.Pointer<ffi.UnsignedChar> _marshalBytes(
    Uint8List bytes,
    NativeAllocationScope scope,
  ) {
    if (bytes.isEmpty) {
      return ffi.nullptr;
    }

    final nativeBytes = scope.allocateArray<ffi.Uint8>(bytes.length);
    for (var index = 0; index < bytes.length; index++) {
      nativeBytes[index] = bytes[index];
    }
    return nativeBytes.cast<ffi.UnsignedChar>();
  }

  ffi.Pointer<ffi.Int> _marshalCharmap(
    List<int> charmap,
    NativeAllocationScope scope,
  ) {
    if (charmap.isEmpty) {
      return ffi.nullptr;
    }

    final nativeCharmap = scope.allocateArray<ffi.Int>(charmap.length);
    for (var index = 0; index < charmap.length; index++) {
      nativeCharmap[index] = charmap[index];
    }
    return nativeCharmap;
  }

  ffi.Pointer<bindings.TCOD_ColorRGBA> _marshalRgbaPixels(
    List<TcodColor> pixels,
    NativeAllocationScope scope,
  ) {
    if (pixels.isEmpty) {
      return ffi.nullptr;
    }

    final nativePixels = scope.allocateArray<bindings.TCOD_ColorRGBA>(
      pixels.length,
    );
    for (var index = 0; index < pixels.length; index++) {
      final pixel = pixels[index];
      requireValidTcodColor(pixel, 'pixels[$index]');
      _writeNativeRgba(nativePixels[index], pixel);
    }
    return nativePixels;
  }
}

void _writeNativeRgba(bindings.TCOD_ColorRGBA native, TcodColor color) {
  native
    ..r = color.r
    ..g = color.g
    ..b = color.b
    ..a = color.a;
}

TcodColor _fromNativeRgba(bindings.TCOD_ColorRGBA native) {
  return TcodColor(r: native.r, g: native.g, b: native.b, a: native.a);
}
