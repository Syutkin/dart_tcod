import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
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

  void deleteTileset(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
    requireNonNullPointer(
      tileset,
      operation: 'delete tileset',
      nativeSymbol: 'TCOD_tileset_delete',
    );
    _bindingsLibrary.TCOD_tileset_delete(tileset);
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
}
