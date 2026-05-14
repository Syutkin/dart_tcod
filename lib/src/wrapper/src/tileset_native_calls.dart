import 'dart:ffi' as ffi;
import 'dart:typed_data';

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
    required List<TcodRgbaColor> pixels,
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

  ffi.Pointer<bindings.TCOD_Tileset> loadFallbackFont({
    required int tileWidth,
    required int tileHeight,
  }) {
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_tileset_load_fallback_font_(
        tileWidth,
        tileHeight,
      ),
      operation: 'load fallback tileset',
      nativeSymbol: 'TCOD_tileset_load_fallback_font_',
      fallbackMessage: 'Fallback tileset load returned NULL.',
    );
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
    _bindingsLibrary.TCOD_tileset_delete(tileset);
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
    List<TcodRgbaColor> out,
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
    List<TcodRgbaColor> pixels,
  ) {
    requireNonNullPointer(
      tileset,
      operation: 'set tileset tile',
      nativeSymbol: 'TCOD_tileset_set_tile_',
    );
    withNativeAllocationScope((scope) {
      final pixelsPointer = _marshalRgbaPixels(pixels, scope);
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_tileset_set_tile_(
          tileset,
          codePoint,
          pixelsPointer,
        ),
        operation: 'set tileset tile',
        nativeSymbol: 'TCOD_tileset_set_tile_',
      );
    });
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

  void notifyTileChanged(
    ffi.Pointer<bindings.TCOD_Tileset> tileset, {
    required int tileId,
  }) {
    requireNonNullPointer(
      tileset,
      operation: 'notify tileset tile changed',
      nativeSymbol: 'TCOD_tileset_notify_tile_changed',
    );
    _bindingsLibrary.TCOD_tileset_notify_tile_changed(tileset, tileId);
  }

  void reserve(
    ffi.Pointer<bindings.TCOD_Tileset> tileset, {
    required int desired,
  }) {
    requireNonNullPointer(
      tileset,
      operation: 'reserve tileset tiles',
      nativeSymbol: 'TCOD_tileset_reserve',
    );
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_tileset_reserve(tileset, desired),
      operation: 'reserve tileset tiles',
      nativeSymbol: 'TCOD_tileset_reserve',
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
    List<TcodRgbaColor> pixels,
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
      requireValidTcodRgbaColor(pixel, 'pixels[$index]');
      _writeNativeRgba(nativePixels[index], pixel);
    }
    return nativePixels;
  }
}

void _writeNativeRgba(bindings.TCOD_ColorRGBA native, TcodRgbaColor color) {
  native
    ..r = color.r
    ..g = color.g
    ..b = color.b
    ..a = color.a;
}

TcodRgbaColor _fromNativeRgba(bindings.TCOD_ColorRGBA native) {
  return TcodRgbaColor(r: native.r, g: native.g, b: native.b, a: native.a);
}
