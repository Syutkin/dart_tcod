import 'dart:collection';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import '../../bindings/tcod.g.dart' as bindings;
import '../../color/color.dart';
import '../../console/src/tcod_console.dart';
import '../../image/src/tcod_rgba_image.dart';
import '../../runtime/src/tcod_exception.dart';
import '../../wrapper/wrapper.dart';
import 'fallback_font.dart';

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
      required List<TcodColor> pixels,
      required int columns,
      required int rows,
      required List<int> charmap,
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
      Uint8List out,
    );
typedef SetNativeTilesetTileCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
      int codePoint,
      Uint8List rgba,
    );
typedef AssignNativeTilesetTileCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Tileset> nativeTileset, {
      required int tileId,
      required int codePoint,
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
    );
  }

  /// Load a PNG font as a tilesheet and return a [TcodTileset].
  ///
  /// [spacing] is the gap between adjacent tiles and [margin] is the border
  /// on each edge, both in non-negative pixels. With padding, the remaining
  /// image must divide into whole tiles or a [FormatException] is thrown.
  factory TcodTileset.loadTilesheet({
    required String path,
    required int columns,
    required int rows,
    required List<int> charmap,
    int spacing = 0,
    int margin = 0,
  }) {
    if (spacing != 0 || margin != 0) {
      _requireNonBlankPath(path);
      return _loadPaddedTileset(
        path: path,
        decode: () => TcodRgbaImage.load(path),
        columns: columns,
        rows: rows,
        charmap: charmap,
        spacing: spacing,
        margin: margin,
      );
    }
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
    );
  }

  /// Load a PNG tilesheet from in-memory [bytes].
  ///
  /// [spacing] is the gap between adjacent tiles and [margin] is the border
  /// on each edge, both in non-negative pixels. With padding, the remaining
  /// image must divide into whole tiles or a [FormatException] is thrown.
  factory TcodTileset.loadTilesheetFromMemory({
    required Uint8List bytes,
    required int columns,
    required int rows,
    required List<int> charmap,
    int spacing = 0,
    int margin = 0,
  }) {
    if (spacing != 0 || margin != 0) {
      _requireNonEmptyBytes(bytes);
      return _loadPaddedTileset(
        decode: () => TcodRgbaImage.fromBytes(bytes),
        columns: columns,
        rows: rows,
        charmap: charmap,
        spacing: spacing,
        margin: margin,
      );
    }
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
    );
  }

  /// Load a tileset from row-major raw RGBA [pixels].
  factory TcodTileset.loadRaw({
    required int width,
    required int height,
    required List<TcodColor> pixels,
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
    );
  }

  /// Try [path], then [family], then the platform monospace font.
  ///
  /// Relative paths use the working directory. If no font loads, create an
  /// empty tileset with the requested tile dimensions.
  /// Dispose the returned tileset when finished.
  factory TcodTileset.loadFallbackFont({
    required int tileWidth,
    required int tileHeight,
    String? family,
    String? path,
  }) {
    _requirePositiveGridDimension(tileWidth, 'tileWidth');
    _requirePositiveGridDimension(tileHeight, 'tileHeight');
    for (final file in fallbackFontPaths(path: path, family: family)) {
      try {
        return TcodTileset.loadTrueType(
          path: file,
          tileWidth: tileWidth,
          tileHeight: tileHeight,
        );
      } on FileSystemException {
        continue;
      } on TcodNativeException {
        // A matched file may be unreadable or use an unsupported format.
        continue;
      }
    }
    return TcodTileset.create(tileWidth: tileWidth, tileHeight: tileHeight);
  }

  /// Load a BDF font file as an owned tileset.
  ///
  /// File access errors are reported as [FileSystemException].
  factory TcodTileset.loadBdf({required String path}) {
    _requireNonBlankPath(path);
    final file = File(path).openSync();
    final Uint8List bytes;
    try {
      final length = file.lengthSync();
      _requireBdfLength(length);
      bytes = file.readSync(length);
    } finally {
      file.closeSync();
    }
    return _loadBdfTcodTileset(bytes, path: path);
  }

  /// Load BDF font [bytes] as an owned tileset.
  ///
  /// The font supplies the tile dimensions and glyph code points.
  factory TcodTileset.loadBdfFromMemory({required Uint8List bytes}) =>
      _loadBdfTcodTileset(bytes);

  /// Load a TrueType font file as a tileset.
  ///
  /// Throws [FileSystemException] for empty files and non-regular files.
  factory TcodTileset.loadTrueType({
    required String path,
    required int tileWidth,
    required int tileHeight,
  }) {
    _requireNonBlankPath(path);
    _requirePositiveGridDimension(tileWidth, 'tileWidth');
    _requirePositiveGridDimension(tileHeight, 'tileHeight');
    // libtcod can pass a zero-length buffer to stb_truetype for directories
    // and empty files. Leave missing paths to libtcod for its diagnostics.
    final stat = FileStat.statSync(path);
    if (stat.type != FileSystemEntityType.notFound) {
      if (stat.type != FileSystemEntityType.file) {
        throw FileSystemException('Expected a regular font file', path);
      }
      if (stat.size == 0) {
        throw FileSystemException('Font file is empty', path);
      }
    }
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

  /// Return the immutable character map used for this tileset, if any.
  List<int>? get charmap {
    final charmap = _charmap;
    return charmap == null ? null : UnmodifiableListView<int>(charmap);
  }

  /// Render [console] in software without opening a window.
  ///
  /// The result contains pixel dimensions and a Dart-owned buffer. Pixels
  /// are packed as four bytes (R, G, B, A) per pixel, left to right and top to
  /// bottom. The buffer remains usable after the tileset and console are
  /// disposed.
  ({int width, int height, Uint8List pixels}) renderToRgba(
    TcodConsole console,
  ) {
    const operation = 'renderToRgba';
    ensureNotDisposed(operation);
    final nativeConsole = nativeConsoleHandleForOperation(
      console,
      operation: operation,
    );
    return TcodTilesetNativeCalls.forDefaultRuntime().renderToRgba(
      _nativeTileset,
      nativeConsole,
      width: console.width * tileWidth,
      height: console.height * tileHeight,
    );
  }

  /// Return a copied row-major RGBA tile for [codePoint], or `null`.
  List<TcodColor>? getTile(int codePoint) {
    final pixels = List<TcodColor>.filled(
      _tilePixelCount,
      const TcodColor(r: 0, g: 0, b: 0, a: 0),
    );
    return getTileInto(codePoint, pixels) ? pixels : null;
  }

  /// Copy the tile into a packed, row-major RGBA buffer, or return `null`
  /// if libtcod reports a missing tile. The copy survives [dispose].
  Uint8List? getTileBytes(int codePoint) {
    ensureNotDisposed('getTileBytes');
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    final bytes = Uint8List(_tilePixelCount * 4);
    return _getNativeTile(_nativeTileset, codePoint, bytes) ? bytes : null;
  }

  /// Fill [out] with the row-major RGBA tile for [codePoint].
  ///
  /// Returns `false` if this tileset has no tile for [codePoint].
  bool getTileInto(int codePoint, List<TcodColor> out) {
    final nativeTileset = nativeTilesetHandleForContext(
      this,
      operation: 'getTileInto',
    );
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    _requireTilePixelBufferLength(out, 'out', expected: _tilePixelCount);
    final rgba = _packedTile;
    if (!_getNativeTile(nativeTileset, codePoint, rgba)) return false;
    for (var i = 0; i < _tilePixelCount; i++) {
      final offset = i * 4;
      out[i] = TcodColor(
        r: rgba[offset],
        g: rgba[offset + 1],
        b: rgba[offset + 2],
        a: rgba[offset + 3],
      );
    }
    return true;
  }

  // Reuse the packed pixels for colors and masks. RGBA input skips this copy.
  late final Uint8List _packedTile = Uint8List(_tilePixelCount * 4);

  /// Set the tile for [codePoint] from row-major RGBA [pixels].
  void setTile(int codePoint, List<TcodColor> pixels) {
    ensureNotDisposed('setTile');
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    _requireTilePixelBufferLength(pixels, 'pixels', expected: _tilePixelCount);
    final rgba = _packedTile;
    for (var i = 0; i < _tilePixelCount; i++) {
      final color = pixels[i];
      // Any bit outside the low byte indicates an invalid channel.
      if ((color.r | color.g | color.b | color.a) >>> 8 != 0) {
        requireValidTcodColor(color, 'pixels[$i]');
      }
      final offset = i * 4;
      rgba[offset] = color.r;
      rgba[offset + 1] = color.g;
      rgba[offset + 2] = color.b;
      rgba[offset + 3] = color.a;
    }
    _setNativeTile(_nativeTileset, codePoint, rgba);
  }

  /// Copy one row-major tile from [bytes].
  ///
  /// One byte per pixel supplies alpha for white glyphs. Four bytes per pixel
  /// supply red, green, blue and alpha in that order. Other lengths throw
  /// [ArgumentError]. The caller can reuse [bytes] immediately after the call.
  void setTileBytes(int codePoint, Uint8List bytes) {
    ensureNotDisposed('setTileBytes');
    _requireNonNegativeCodePoint(codePoint, 'codePoint');
    final count = _tilePixelCount;
    if (bytes.length == count * 4) {
      _setNativeTile(_nativeTileset, codePoint, bytes);
      return;
    }
    if (bytes.length != count) {
      throw ArgumentError.value(
        bytes.length,
        'bytes.length',
        'expected $count alpha bytes or ${count * 4} RGBA bytes',
      );
    }
    final rgba = _packedTile;
    rgba.fillRange(0, rgba.length, 255);
    for (var i = 0; i < count; i++) {
      rgba[i * 4 + 3] = bytes[i];
    }
    _setNativeTile(_nativeTileset, codePoint, rgba);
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
}) {
  final tileset = _getDefaultTcodTileset(
    getDefaultNativeTileset: getDefaultNativeTileset,
    deleteNativeTileset: deleteNativeTileset,
    getNativeTileWidth: getNativeTileWidth,
    getNativeTileHeight: getNativeTileHeight,
    getNativeTile: getNativeTile,
    setNativeTile: setNativeTile,
    assignNativeTile: assignNativeTile,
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
  );
}

TcodTileset _loadPaddedTileset({
  String? path,
  required TcodRgbaImage Function() decode,
  required int columns,
  required int rows,
  required List<int> charmap,
  required int spacing,
  required int margin,
}) {
  _requirePositiveGridDimension(columns, 'columns');
  _requirePositiveGridDimension(rows, 'rows');
  _requireNonEmptyCharmap(charmap);
  RangeError.checkNotNegative(spacing, 'spacing');
  RangeError.checkNotNegative(margin, 'margin');

  final image = decode();
  int packedSize(int size, int count) {
    // Check that each tile has at least one pixel before multiplying gaps.
    final inner = size - 2 * margin;
    if (margin <= size ~/ 2 &&
        inner >= count &&
        (count == 1 || spacing <= (inner - count) ~/ (count - 1))) {
      final packed = inner - (count - 1) * spacing;
      if (packed % count == 0) return packed;
    }
    throw FormatException(
      'Image ${image.width}x${image.height} does not fit a ${columns}x$rows '
      'grid with spacing $spacing and margin $margin.',
    );
  }

  final width = packedSize(image.width, columns);
  final height = packedSize(image.height, rows);
  final tileWidth = width ~/ columns;
  final tileHeight = height ~/ rows;
  // libtcod expects scanlines across the full sheet, including every column.
  final pixels = <TcodColor>[
    for (var y = 0; y < height; y++)
      for (var x = 0; x < width; x++)
        image.getPixel(
          margin + x + (x ~/ tileWidth) * spacing,
          margin + y + (y ~/ tileHeight) * spacing,
        ),
  ];

  final nativeCalls = TcodTilesetNativeCalls.forDefaultRuntime();
  return _loadRawTcodTileset(
    path: path,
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
  );
}

TcodTileset _loadRawTcodTileset({
  String? path,
  required int width,
  required int height,
  required List<TcodColor> pixels,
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
}) {
  _requirePositiveGridDimension(width, 'width');
  _requirePositiveGridDimension(height, 'height');
  _requirePositiveGridDimension(columns, 'columns');
  _requirePositiveGridDimension(rows, 'rows');
  _requireNonEmptyCharmap(charmap);
  _requireExactLength(pixels.length, width * height, 'pixels.length');
  for (var index = 0; index < pixels.length; index++) {
    requireValidTcodColor(pixels[index], 'pixels[$index]');
  }
  final nativeCharmap = List<int>.of(charmap, growable: false);
  final nativePixels = List<TcodColor>.of(pixels, growable: false);
  final nativeTileset = loadNativeTileset(
    width: width,
    height: height,
    pixels: nativePixels,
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
}) {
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
  );
}

TcodTileset _loadBdfTcodTileset(Uint8List bytes, {String? path}) {
  _requireBdfLength(bytes.length);
  final calls = TcodTilesetNativeCalls.forDefaultRuntime();
  final nativeTileset = calls.loadBdfFromMemory(bytes: bytes);
  try {
    return _wrapNativeTileset(
      path: path,
      columns: null,
      rows: null,
      charmap: null,
      nativeTileset: nativeTileset,
      deleteNativeTileset: calls.deleteTileset,
      getNativeTileWidth: calls.getTileWidth,
      getNativeTileHeight: calls.getTileHeight,
      getNativeTile: calls.getTileInto,
      setNativeTile: calls.setTile,
      assignNativeTile: calls.assignTile,
    );
  } catch (_) {
    calls.deleteTileset(nativeTileset);
    rethrow;
  }
}

void _requireBdfLength(int length) {
  // The native BDF parser takes a signed C int byte count.
  if (length <= 0 || length > 0x7fffffff) {
    throw RangeError.range(length, 1, 0x7fffffff, 'bytes.length');
  }
}

TcodTileset? _getDefaultTcodTileset({
  required GetDefaultNativeTilesetCallback getDefaultNativeTileset,
  required DeleteNativeTilesetCallback deleteNativeTileset,
  required GetNativeTilesetDimensionCallback getNativeTileWidth,
  required GetNativeTilesetDimensionCallback getNativeTileHeight,
  required GetNativeTilesetTileCallback getNativeTile,
  required SetNativeTilesetTileCallback setNativeTile,
  required AssignNativeTilesetTileCallback assignNativeTile,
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

void _requireTilePixelBufferLength(
  List<TcodColor> pixels,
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
  Uint8List out,
) {
  throw StateError('getNativeTile is not configured for this test.');
}

void _unsupportedSetNativeTile(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
  int codePoint,
  Uint8List rgba,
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
