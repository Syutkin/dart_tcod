import 'dart:collection';
import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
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

  /// Load a PNG font as a tilesheet and return a [TcodTileset].
  factory TcodTileset.loadTilesheet({
    required String path,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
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

  /// Return the immutable character map used for this tileset.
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
  _requireNonBlankPath(path);
  _requirePositiveGridDimension(columns, 'columns');
  _requirePositiveGridDimension(rows, 'rows');
  _requireNonEmptyCharmap(charmap);

  final nativeCharmap = List<int>.of(charmap, growable: false);
  final nativeTileset = loadNativeTileset(
    path: path,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
  );
  final tileset = TcodTileset._(
    path,
    columns,
    rows,
    nativeCharmap,
    nativeTileset,
    deleteNativeTileset,
  );
  tileset.registerNativeFinalizer(nativeTileset, deleteNativeTileset);
  return tileset;
}

ffi.Pointer<bindings.TCOD_Tileset> nativeTilesetHandleForContext(
  TcodTileset tileset, {
  required String operation,
}) {
  tileset.ensureNotDisposed(operation);
  return tileset._nativeTileset;
}

void _requireNonBlankPath(String path) {
  if (path.trim().isEmpty) {
    throw ArgumentError.value(path, 'path', 'must not be empty');
  }
}

void _requirePositiveGridDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void _requireNonEmptyCharmap(List<int> charmap) {
  if (charmap.isEmpty) {
    throw ArgumentError.value(charmap, 'charmap', 'must not be empty');
  }
}
