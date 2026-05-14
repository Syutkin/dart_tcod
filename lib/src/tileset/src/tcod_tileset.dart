import 'dart:collection';
import 'dart:ffi' as ffi;
import 'dart:typed_data';

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/color.dart';
import '../../wrapper/wrapper.dart';

typedef CreateNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required int tileWidth,
      required int tileHeight,
    });
typedef LoadNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required String path,
      required int columns,
      required int rows,
      required List<int> charmap,
    });
typedef LoadMemoryNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required Uint8List bytes,
      required int columns,
      required int rows,
      required List<int> charmap,
    });
typedef LoadRawNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required int width,
      required int height,
      required List<TcodRgbaColor> pixels,
      required int columns,
      required int rows,
      required List<int> charmap,
    });
typedef LoadFallbackNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required int tileWidth,
      required int tileHeight,
    });
typedef LoadTrueTypeNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function({
      required String path,
      required int tileWidth,
      required int tileHeight,
    });
typedef DeleteNativeTilesetCallback =
    void Function(ffi.Pointer<bindings.TCOD_Tileset> nativeTileset);
typedef GetNativeTilesetDimensionCallback =
    int Function(ffi.Pointer<bindings.TCOD_Tileset> nativeTileset);
typedef GetNativeTilesetTileCallback =
    bool Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
      int codePoint,
      List<TcodRgbaColor> out,
    );
typedef SetNativeTilesetTileCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
      int codePoint,
      List<TcodRgbaColor> pixels,
    );
typedef AssignNativeTilesetTileCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
      required int tileId,
      required int codePoint,
    });
typedef NotifyNativeTilesetTileChangedCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
      required int tileId,
    });
typedef ReserveNativeTilesetCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
      required int desired,
    });
typedef GetDefaultNativeTilesetCallback =
    ffi.Pointer<bindings.TCOD_Tileset> Function();
typedef SetDefaultNativeTilesetCallback =
    void Function(ffi.Pointer<bindings.TCOD_Tileset> nativeTileset);

/// Safe owner for a native libtcod tileset.
final class TcodTileset extends OwnedNativeResource {
  TcodTileset._(
    this.path,
    this.columns,
    this.rows,
    List<int>? charmap,
    this.tileWidth,
    this.tileHeight,
    this._nativeTileset,
    this._deleteNativeTileset,
    this._getNativeTile,
    this._setNativeTile,
    this._assignNativeTile,
    this._notifyNativeTileChanged,
    this._reserveNativeTileset,
  ) : _charmap = charmap == null ? null : List<int>.unmodifiable(charmap);

  /// Create a blank tileset with fixed tile pixel dimensions.
  factory TcodTileset.create({
    required int tileWidth,
    required int tileHeight,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _createBlankTcodTileset(
      tileWidth: tileWidth,
      tileHeight: tileHeight,
      createNativeTileset: nativeCalls.createTileset,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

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
      loadNativeTileset: nativeCalls.loadTilesheet,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Load a PNG tilesheet from in-memory [bytes].
  factory TcodTileset.loadTilesheetFromMemory({
    required Uint8List bytes,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _loadMemoryTcodTileset(
      bytes: bytes,
      columns: columns,
      rows: rows,
      charmap: charmap,
      loadNativeTileset: nativeCalls.loadTilesheetFromMemory,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Load a tileset from row-major raw RGBA [pixels].
  factory TcodTileset.loadRaw({
    required int width,
    required int height,
    required List<TcodRgbaColor> pixels,
    required int columns,
    required int rows,
    required List<int> charmap,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _loadRawTcodTileset(
      width: width,
      height: height,
      pixels: pixels,
      columns: columns,
      rows: rows,
      charmap: charmap,
      loadNativeTileset: nativeCalls.loadRaw,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Load the platform fallback font as a tileset.
  factory TcodTileset.loadFallbackFont({
    required int tileWidth,
    required int tileHeight,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _loadFallbackTcodTileset(
      tileWidth: tileWidth,
      tileHeight: tileHeight,
      loadNativeTileset: nativeCalls.loadFallbackFont,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Load a TrueType font file as a tileset.
  factory TcodTileset.loadTrueType({
    required String path,
    required int tileWidth,
    required int tileHeight,
  }) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _loadTrueTypeTcodTileset(
      path: path,
      tileWidth: tileWidth,
      tileHeight: tileHeight,
      loadNativeTileset: nativeCalls.loadTrueType,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Return a new owned wrapper for libtcod's global default tileset.
  static TcodTileset? get defaultTileset {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    return _getDefaultTcodTileset(
      getDefaultNativeTileset: nativeCalls.getDefaultTileset,
      deleteNativeTileset: nativeCalls.deleteTileset,
      getNativeTileWidth: nativeCalls.getTileWidth,
      getNativeTileHeight: nativeCalls.getTileHeight,
      getNativeTile: nativeCalls.getTileInto,
      setNativeTile: nativeCalls.setTile,
      assignNativeTile: nativeCalls.assignTile,
      notifyNativeTileChanged: nativeCalls.notifyTileChanged,
      reserveNativeTileset: nativeCalls.reserve,
    );
  }

  /// Set libtcod's global default tileset, borrowing [tileset].
  static void setDefaultTileset(TcodTileset? tileset) {
    final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
    _setDefaultTcodTileset(
      tileset,
      setDefaultNativeTileset: nativeCalls.setDefaultTileset,
    );
  }

  /// Filesystem path used to load this tileset, if any.
  final String? path;

  /// Source tilesheet columns, if this tileset was loaded from a sheet.
  final int? columns;

  /// Source tilesheet rows, if this tileset was loaded from a sheet.
  final int? rows;

  final List<int>? _charmap;

  /// Pixel width of one tile.
  final int tileWidth;

  /// Pixel height of one tile.
  final int tileHeight;

  ffi.Pointer<bindings.TCOD_Tileset> _nativeTileset;
  final DeleteNativeTilesetCallback _deleteNativeTileset;
  final GetNativeTilesetTileCallback _getNativeTile;
  final SetNativeTilesetTileCallback _setNativeTile;
  final AssignNativeTilesetTileCallback _assignNativeTile;
  final NotifyNativeTilesetTileChangedCallback _notifyNativeTileChanged;
  final ReserveNativeTilesetCallback _reserveNativeTileset;

  /// Return the immutable character map used for this tileset, if any.
  List<int>? get charmap {
    final charmap = _charmap;
    return charmap == null ? null : UnmodifiableListView<int>(charmap);
  }

  /// Return a copied row-major RGBA tile for [codePoint], or `null`.
  List<TcodRgbaColor>? getTile(int codePoint) {
    final pixels = List<TcodRgbaColor>.filled(
      _tilePixelCount,
      const TcodRgbaColor(r: 0, g: 0, b: 0, a: 0),
    );
    return getTileInto(codePoint, pixels) ? pixels : null;
  }

  /// Fill [out] with the row-major RGBA tile for [codePoint].
  ///
  /// Returns `false` if this tileset has no tile for [codePoint].
  bool getTileInto(int codePoint, List<TcodRgbaColor> out) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'getTileInto',
    );
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    _requireTilePixelBufferLength(out, 'out', expected: _tilePixelCount);
    return _getNativeTile(nativeTileset, codePoint, out);
  }

  /// Set the tile for [codePoint] from row-major RGBA [pixels].
  void setTile(int codePoint, List<TcodRgbaColor> pixels) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'setTile',
    );
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    _requireTilePixelBufferLength(pixels, 'pixels', expected: _tilePixelCount);
    for (var index = 0; index < pixels.length; index++) {
      requireValidTcodRgbaColor(pixels[index], 'pixels[$index]');
    }
    _setNativeTile(nativeTileset, codePoint, pixels);
  }

  /// Assign [codePoint] to an existing tile index [tileId].
  void assignTile({required int tileId, required int codePoint}) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'assignTile',
    );
    _requireNonNegativeTileId(tileId);
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    _assignNativeTile(nativeTileset, tileId: tileId, codePoint: codePoint);
  }

  /// Notify libtcod that cached data for [tileId] should be refreshed.
  void notifyTileChanged({required int tileId}) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'notifyTileChanged',
    );
    _requireNonNegativeTileId(tileId);
    _notifyNativeTileChanged(nativeTileset, tileId: tileId);
  }

  /// Reserve space for at least [desired] tiles in this tileset.
  void reserve(int desired) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'reserve',
    );
    _requireNonNegativeDesiredTileCount(desired);
    _reserveNativeTileset(nativeTileset, desired: desired);
  }

  @override
  void disposeResource() {
    final nativeTileset = _nativeTileset;
    _nativeTileset = ffi.nullptr;
    _deleteNativeTileset(nativeTileset);
  }

  int get _tilePixelCount => tileWidth * tileHeight;
}

TcodTileset createTcodTilesetForTest({
  required int tileWidth,
  required int tileHeight,
  required CreateNativeTilesetCallback createNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  GetNativeTilesetDimensionCallback getNativeTileWidth =
      _unsupportedGetNativeTileWidth,
  GetNativeTilesetDimensionCallback getNativeTileHeight =
      _unsupportedGetNativeTileHeight,
  GetNativeTilesetTileCallback getNativeTile = _unsupportedGetNativeTile,
  SetNativeTilesetTileCallback setNativeTile = _unsupportedSetNativeTile,
  AssignNativeTilesetTileCallback assignNativeTile =
      _unsupportedAssignNativeTile,
  NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged =
      _unsupportedNotifyNativeTileChanged,
  ReserveNativeTilesetCallback reserveNativeTileset =
      _unsupportedReserveNativeTileset,
}) {
  return _createBlankTcodTileset(
    tileWidth: tileWidth,
    tileHeight: tileHeight,
    createNativeTileset: createNativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset loadTcodTilesetForTest({
  required String path,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  GetNativeTilesetDimensionCallback getNativeTileWidth =
      _defaultTestNativeTileWidth,
  GetNativeTilesetDimensionCallback getNativeTileHeight =
      _defaultTestNativeTileHeight,
  GetNativeTilesetTileCallback getNativeTile = _unsupportedGetNativeTile,
  SetNativeTilesetTileCallback setNativeTile = _unsupportedSetNativeTile,
  AssignNativeTilesetTileCallback assignNativeTile =
      _unsupportedAssignNativeTile,
  NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged =
      _unsupportedNotifyNativeTileChanged,
  ReserveNativeTilesetCallback reserveNativeTileset =
      _unsupportedReserveNativeTileset,
}) {
  return _loadTcodTileset(
    path: path,
    columns: columns,
    rows: rows,
    charmap: charmap,
    loadNativeTileset: loadNativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset getDefaultTcodTilesetForTest({
  required GetDefaultNativeTilesetCallback getDefaultNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  GetNativeTilesetDimensionCallback getNativeTileWidth =
      _defaultTestNativeTileWidth,
  GetNativeTilesetDimensionCallback getNativeTileHeight =
      _defaultTestNativeTileHeight,
  GetNativeTilesetTileCallback getNativeTile = _unsupportedGetNativeTile,
  SetNativeTilesetTileCallback setNativeTile = _unsupportedSetNativeTile,
  AssignNativeTilesetTileCallback assignNativeTile =
      _unsupportedAssignNativeTile,
  NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged =
      _unsupportedNotifyNativeTileChanged,
  ReserveNativeTilesetCallback reserveNativeTileset =
      _unsupportedReserveNativeTileset,
}) {
  final tileset = _getDefaultTcodTileset(
    getDefaultNativeTileset: getDefaultNativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
  if (tileset == null) {
    throw StateError('Default tileset is not configured for this test.');
  }
  return tileset;
}

void setDefaultTcodTilesetForTest(
  TcodTileset? tileset, {
  required SetDefaultNativeTilesetCallback setDefaultNativeTileset,
}) {
  _setDefaultTcodTileset(
    tileset,
    setDefaultNativeTileset: setDefaultNativeTileset,
  );
}

TcodTileset _createBlankTcodTileset({
  required int tileWidth,
  required int tileHeight,
  required CreateNativeTilesetCallback createNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  _requirePositiveGridDimension(tileWidth, 'tileWidth');
  _requirePositiveGridDimension(tileHeight, 'tileHeight');
  final nativeTileset = createNativeTileset(
    tileWidth: tileWidth,
    tileHeight: tileHeight,
  );
  return _wrapNativeTileset(
    path: null,
    columns: null,
    rows: null,
    charmap: null,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: (_) => tileWidth,
    getNativeTileHeight: (_) => tileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset _loadTcodTileset({
  required String path,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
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
  return _wrapNativeTileset(
    path: path,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset _loadMemoryTcodTileset({
  required Uint8List bytes,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadMemoryNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  _requireNonEmptyBytes(bytes);
  _requirePositiveGridDimension(columns, 'columns');
  _requirePositiveGridDimension(rows, 'rows');
  _requireNonEmptyCharmap(charmap);
  final nativeCharmap = List<int>.of(charmap, growable: false);
  final nativeBytes = Uint8List.fromList(bytes);
  final nativeTileset = loadNativeTileset(
    bytes: nativeBytes,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
  );
  return _wrapNativeTileset(
    path: null,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset _loadRawTcodTileset({
  required int width,
  required int height,
  required List<TcodRgbaColor> pixels,
  required int columns,
  required int rows,
  required List<int> charmap,
  required LoadRawNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  _requirePositiveGridDimension(width, 'width');
  _requirePositiveGridDimension(height, 'height');
  _requirePositiveGridDimension(columns, 'columns');
  _requirePositiveGridDimension(rows, 'rows');
  _requireNonEmptyCharmap(charmap);
  _requireExactLength(pixels.length, width * height, 'pixels.length');
  for (var index = 0; index < pixels.length; index++) {
    requireValidTcodRgbaColor(pixels[index], 'pixels[$index]');
  }
  final nativeCharmap = List<int>.of(charmap, growable: false);
  final nativePixels = List<TcodRgbaColor>.of(pixels, growable: false);
  final nativeTileset = loadNativeTileset(
    width: width,
    height: height,
    pixels: nativePixels,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
  );
  return _wrapNativeTileset(
    path: null,
    columns: columns,
    rows: rows,
    charmap: nativeCharmap,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset _loadFallbackTcodTileset({
  required int tileWidth,
  required int tileHeight,
  required LoadFallbackNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  _requirePositiveGridDimension(tileWidth, 'tileWidth');
  _requirePositiveGridDimension(tileHeight, 'tileHeight');
  final nativeTileset = loadNativeTileset(
    tileWidth: tileWidth,
    tileHeight: tileHeight,
  );
  return _wrapNativeTileset(
    path: null,
    columns: null,
    rows: null,
    charmap: null,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset _loadTrueTypeTcodTileset({
  required String path,
  required int tileWidth,
  required int tileHeight,
  required LoadTrueTypeNativeTilesetCallback loadNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  _requireNonBlankPath(path);
  _requirePositiveGridDimension(tileWidth, 'tileWidth');
  _requirePositiveGridDimension(tileHeight, 'tileHeight');
  final nativeTileset = loadNativeTileset(
    path: path,
    tileWidth: tileWidth,
    tileHeight: tileHeight,
  );
  return _wrapNativeTileset(
    path: path,
    columns: null,
    rows: null,
    charmap: null,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

TcodTileset? _getDefaultTcodTileset({
  required GetDefaultNativeTilesetCallback getDefaultNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  final nativeTileset = getDefaultNativeTileset();
  if (nativeTileset == ffi.nullptr) {
    return null;
  }
  return _wrapNativeTileset(
    path: null,
    columns: null,
    rows: null,
    charmap: null,
    nativeTileset: nativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
    notifyNativeTileChanged: notifyNativeTileChanged,
    reserveNativeTileset: reserveNativeTileset,
  );
}

void _setDefaultTcodTileset(
  TcodTileset? tileset, {
  required SetDefaultNativeTilesetCallback setDefaultNativeTileset,
}) {
  final nativeTileset = tileset == null
      ? ffi.nullptr
      : nativeTilesetHandleForContext(tileset, operation: 'setDefaultTileset');
  setDefaultNativeTileset(nativeTileset);
}

TcodTileset _wrapNativeTileset({
  required String? path,
  required int? columns,
  required int? rows,
  required List<int>? charmap,
  required ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
  required NotifyNativeTilesetTileChangedCallback notifyNativeTileChanged,
  required ReserveNativeTilesetCallback reserveNativeTileset,
}) {
  final tileWidth = getNativeTileWidth(nativeTileset);
  final tileHeight = getNativeTileHeight(nativeTileset);
  _requirePositiveGridDimension(tileWidth, 'tileWidth');
  _requirePositiveGridDimension(tileHeight, 'tileHeight');
  final tileset = TcodTileset._(
    path,
    columns,
    rows,
    charmap,
    tileWidth,
    tileHeight,
    nativeTileset,
    deleteNativeTileset,
    getNativeTile,
    setNativeTile,
    assignNativeTile,
    notifyNativeTileChanged,
    reserveNativeTileset,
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
  for (var index = 0; index < charmap.length; index++) {
    _requireNonNegativeCodePoint(charmap[index], 'charmap[$index]');
  }
}

void _requireNonEmptyBytes(Uint8List bytes) {
  if (bytes.isEmpty) {
    throw ArgumentError.value(bytes, 'bytes', 'must not be empty');
  }
}

void _requireNonNegativeCodePoint(int value, String name) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void _requireNonNegativeTileId(int value) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, 'tileId');
  }
}

void _requireNonNegativeDesiredTileCount(int value) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, 'desired');
  }
}

void _requireTilePixelBufferLength(
  List<TcodRgbaColor> pixels,
  String name, {
  required int expected,
}) {
  _requireExactLength(pixels.length, expected, '$name.length');
}

void _requireExactLength(int actual, int expected, String name) {
  if (actual != expected) {
    throw ArgumentError.value(actual, name, 'must be exactly $expected');
  }
}

int _defaultTestNativeTileWidth(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
) {
  return 8;
}

int _defaultTestNativeTileHeight(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
) {
  return 8;
}

int _unsupportedGetNativeTileWidth(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
) {
  throw StateError('getNativeTileWidth is not configured for this test.');
}

int _unsupportedGetNativeTileHeight(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
) {
  throw StateError('getNativeTileHeight is not configured for this test.');
}

bool _unsupportedGetNativeTile(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
  int codePoint,
  List<TcodRgbaColor> out,
) {
  throw StateError('getNativeTile is not configured for this test.');
}

void _unsupportedSetNativeTile(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
  int codePoint,
  List<TcodRgbaColor> pixels,
) {
  throw StateError('setNativeTile is not configured for this test.');
}

void _unsupportedAssignNativeTile(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
  required int tileId,
  required int codePoint,
}) {
  throw StateError('assignNativeTile is not configured for this test.');
}

void _unsupportedNotifyNativeTileChanged(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
  required int tileId,
}) {
  throw StateError('notifyNativeTileChanged is not configured for this test.');
}

void _unsupportedReserveNativeTileset(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
  required int desired,
}) {
  throw StateError('reserveNativeTileset is not configured for this test.');
}
