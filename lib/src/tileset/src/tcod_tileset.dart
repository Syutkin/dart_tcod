import 'dart:collection';
import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import '../../wrapper/wrapper.dart';

typedef LoadNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required String path,
      required int columns,
      required int rows,
      required List<int> charmap,
    });
typedef DeleteNativeTilesetCallback =
    void Function(ffi.Pointer<bindings.TCOD_Tileset> nativeTileset);

/// Safe owner for a native libtcod tileset.
final class TcodTileset extends OwnedNativeResource {
  TcodTileset._(
    this.path,
    this.columns,
    this.rows,
    List<int> charmap,
    this._nativeTileset,
    this._deleteNativeTileset,
  ) : _charmap = List<int>.unmodifiable(charmap);

  factory TcodTileset.loadTilesheet(
    TcodLibrary library, {
    required String path,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.fromLibrary(library);
    return _loadTcodTileset(
      path: path,
      columns: columns,
      rows: rows,
      charmap: charmap,
      loadNativeTileset:
          ({
            required String path,
            required int columns,
            required int rows,
            required List<int> charmap,
          }) {
            return nativeCalls.loadTilesheet(
              path: path,
              columns: columns,
              rows: rows,
              charmap: charmap,
            );
          },
      deleteNativeTileset: nativeCalls.deleteTileset,
    );
  }

  final String path;
  final int columns;
  final int rows;
  final List<int> _charmap;
  ffi.Pointer<bindings.TCOD_Tileset> _nativeTileset;
  final DeleteNativeTilesetCallback _deleteNativeTileset;

  List<int> get charmap => UnmodifiableListView<int>(_charmap);

  @override
  void disposeResource() {
    final nativeTileset = _nativeTileset;
    _nativeTileset = ffi.nullptr;
    _deleteNativeTileset(nativeTileset);
  }
}

TcodTileset loadTcodTilesetForTest({
  required String path,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
}) {
  return _loadTcodTileset(
    path: path,
    columns: columns,
    rows: rows,
    charmap: charmap,
    loadNativeTileset: loadNativeTileset,
    deleteNativeTileset: deleteNativeTileset,
  );
}

TcodTileset _loadTcodTileset({
  required String path,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
}) {
  final nativeCharmap = List<int>.of(charmap, growable: false);
  final nativeTileset = loadNativeTileset(
    path: path,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
  );
  return TcodTileset._(
    path,
    columns,
    rows,
    nativeCharmap,
    nativeTileset,
    deleteNativeTileset,
  );
}

ffi.Pointer<bindings.TCOD_Tileset> nativeTilesetHandleForContext(
  TcodTileset tileset, {
  required String operation,
}) {
  tileset.ensureNotDisposed(operation);
  return tileset._nativeTileset;
}
