import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _TilesetLoadNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(
      ffi.Pointer<ffi.Char>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
    );
typedef _TilesetNewNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(ffi.Int, ffi.Int);
typedef _TilesetLoadMemNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(
      ffi.Size,
      ffi.Pointer<ffi.UnsignedChar>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
    );
typedef _TilesetLoadRawNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(
      ffi.Int,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_ColorRGBA>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
    );
typedef _TilesetDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Tileset>);
typedef _TilesetDimensionNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Tileset>);
typedef _TilesetTileNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Tileset>,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_ColorRGBA>,
    );
typedef _TilesetAssignNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Tileset>, ffi.Int, ffi.Int);
typedef _TilesetNotifyNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Tileset>, ffi.Int);
typedef _TilesetReserveNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Tileset>, ffi.Int);
typedef _TilesetFallbackNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(ffi.Int, ffi.Int);
typedef _TilesetTrueTypeNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(
      ffi.Pointer<ffi.Char>,
      ffi.Int,
      ffi.Int,
    );
typedef _TilesetGetDefaultNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function();
typedef _TilesetSetDefaultNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Tileset>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Tileset> _createdTilesetPointer = ffi.nullptr;
({String path, int columns, int rows, int n})? _capturedLoadArgs;
({int tileWidth, int tileHeight})? _capturedCreateArgs;
({int length, int columns, int rows, int n})? _capturedLoadMemArgs;
({int width, int height, int columns, int rows, int n})? _capturedLoadRawArgs;
({String path, int tileWidth, int tileHeight})? _capturedTrueTypeArgs;
({int tileId, int codePoint})? _capturedAssignArgs;
({int address, int tileId})? _capturedNotifyArgs;
({int address, int desired})? _capturedReserveArgs;
List<int> _capturedCharmap = <int>[];
List<int> _capturedBytes = <int>[];
List<TcodRgbaColor> _capturedPixels = <TcodRgbaColor>[];
ffi.Pointer<bindings.TCOD_Tileset>? _deletedTileset;
ffi.Pointer<bindings.TCOD_Tileset>? _defaultTileset;
ffi.Pointer<bindings.TCOD_Tileset>? _setDefaultTileset;
String? _nextTilesetLoadErrorMessage;
String? _nextTilesetTileErrorMessage;
String? _nextTilesetReserveErrorMessage;
int _nextTileResult = 0;
int _nextAssignResult = 0;
int _nextReserveResult = bindings.TCOD_Error.TCOD_E_OK.value;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodTilesetNativeCalls', () {
    test('loadTilesheet marshals path and charmap before loading', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x901,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadTilesheet(
        path: 'terminal8x8.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64, 65, 66, 67],
      );

      expect(tileset.address, 0x901);
      expect(_capturedLoadArgs, isNotNull);
      expect(_capturedLoadArgs!.path, 'terminal8x8.png');
      expect(_capturedLoadArgs!.columns, 16);
      expect(_capturedLoadArgs!.rows, 16);
      expect(_capturedLoadArgs!.n, 4);
      expect(_capturedCharmap, equals(<int>[64, 65, 66, 67]));
    });

    test('loadTilesheet passes n zero and null charmap for an empty list', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x902,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadTilesheet(
        path: 'empty.png',
        columns: 8,
        rows: 8,
        charmap: const <int>[],
      );

      expect(tileset.address, 0x902);
      expect(_capturedLoadArgs!.path, 'empty.png');
      expect(_capturedLoadArgs!.n, 0);
      expect(_capturedCharmap, isEmpty);
    });

    test(
      'loadTilesheet converts a null pointer return into TcodNativeException',
      () {
        _nextTilesetLoadErrorMessage = 'Could not load tileset PNG.';
        final calls = TcodTilesetNativeCalls(_fakeBindings);

        expect(
          () => calls.loadTilesheet(
            path: 'missing.png',
            columns: 16,
            rows: 16,
            charmap: const <int>[1, 2, 3],
          ),
          throwsA(
            isA<TcodNativeException>()
                .having((error) => error.operation, 'operation', 'load tileset')
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_tileset_load',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not load tileset PNG.',
                ),
          ),
        );
      },
    );

    test('deleteTileset routes to TCOD_tileset_delete', () {
      final calls = TcodTilesetNativeCalls(_fakeBindings);
      final tilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x903,
      );

      calls.deleteTileset(tilesetPointer);

      expect(_deletedTileset?.address, tilesetPointer.address);
    });

    test('createTileset routes dimensions to TCOD_tileset_new', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x904,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.createTileset(tileWidth: 10, tileHeight: 12);

      expect(tileset.address, 0x904);
      expect(_capturedCreateArgs, (tileWidth: 10, tileHeight: 12));
    });

    test('loadTilesheetFromMemory marshals bytes and charmap', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x905,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadTilesheetFromMemory(
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
        columns: 4,
        rows: 5,
        charmap: const <int>[65, 66],
      );

      expect(tileset.address, 0x905);
      expect(_capturedLoadMemArgs, (length: 3, columns: 4, rows: 5, n: 2));
      expect(_capturedBytes, <int>[1, 2, 3]);
      expect(_capturedCharmap, <int>[65, 66]);
    });

    test('loadRaw marshals row-major RGBA pixels', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x906,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadRaw(
        width: 2,
        height: 1,
        pixels: const <TcodRgbaColor>[
          TcodRgbaColor(r: 1, g: 2, b: 3, a: 4),
          TcodRgbaColor(r: 5, g: 6, b: 7, a: 8),
        ],
        columns: 2,
        rows: 1,
        charmap: const <int>[65, 66],
      );

      expect(tileset.address, 0x906);
      expect(_capturedLoadRawArgs, (
        width: 2,
        height: 1,
        columns: 2,
        rows: 1,
        n: 2,
      ));
      expect(_capturedPixels, <TcodRgbaColor>[
        const TcodRgbaColor(r: 1, g: 2, b: 3, a: 4),
        const TcodRgbaColor(r: 5, g: 6, b: 7, a: 8),
      ]);
    });

    test('loadFallbackFont and loadTrueType return owned pointers', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x907,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      expect(
        calls.loadFallbackFont(tileWidth: 8, tileHeight: 10).address,
        0x907,
      );
      expect(_capturedCreateArgs, (tileWidth: 8, tileHeight: 10));

      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x908,
      );
      expect(
        calls
            .loadTrueType(path: 'font.ttf', tileWidth: 9, tileHeight: 11)
            .address,
        0x908,
      );
      expect(_capturedTrueTypeArgs, (
        path: 'font.ttf',
        tileWidth: 9,
        tileHeight: 11,
      ));
    });

    test('getTileInto copies native RGBA pixels into output list', () {
      final calls = TcodTilesetNativeCalls(_fakeBindings);
      final out = List<TcodRgbaColor>.filled(
        2,
        const TcodRgbaColor(r: 0, g: 0, b: 0, a: 0),
      );

      final found = calls.getTileInto(
        ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x909),
        65,
        out,
      );

      expect(found, isTrue);
      expect(out, <TcodRgbaColor>[
        const TcodRgbaColor(r: 1, g: 2, b: 3, a: 4),
        const TcodRgbaColor(r: 5, g: 6, b: 7, a: 8),
      ]);
    });

    test(
      'getTileInto returns false for missing tiles without native message',
      () {
        _nextTileResult = -1;
        final calls = TcodTilesetNativeCalls(_fakeBindings);
        final out = List<TcodRgbaColor>.filled(
          1,
          const TcodRgbaColor(r: 0, g: 0, b: 0),
        );

        expect(
          calls.getTileInto(
            ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90A),
            65,
            out,
          ),
          isFalse,
        );
      },
    );

    test('getTileInto propagates native error messages', () {
      _nextTileResult = -1;
      _nextTilesetTileErrorMessage = 'Could not read tile.';
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      expect(
        () => calls.getTileInto(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90B),
          65,
          List<TcodRgbaColor>.filled(1, const TcodRgbaColor(r: 0, g: 0, b: 0)),
        ),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeMessage,
            'nativeMessage',
            'Could not read tile.',
          ),
        ),
      );
    });

    test(
      'setTile, assignTile, notifyTileChanged, and reserve route native calls',
      () {
        final calls = TcodTilesetNativeCalls(_fakeBindings);

        calls.setTile(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90C),
          66,
          const <TcodRgbaColor>[TcodRgbaColor(r: 9, g: 8, b: 7, a: 6)],
        );
        calls.assignTile(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90C),
          tileId: 3,
          codePoint: 66,
        );
        calls.notifyTileChanged(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90C),
          tileId: 3,
        );
        calls.reserve(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90C),
          desired: 32,
        );

        expect(_capturedPixels, <TcodRgbaColor>[
          const TcodRgbaColor(r: 9, g: 8, b: 7, a: 6),
        ]);
        expect(_capturedAssignArgs, (tileId: 3, codePoint: 66));
        expect(_capturedNotifyArgs, (address: 0x90C, tileId: 3));
        expect(_capturedReserveArgs, (address: 0x90C, desired: 32));
      },
    );

    test('assignTile converts negative results to TcodNativeException', () {
      _nextAssignResult = -1;
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      expect(
        () => calls.assignTile(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90D),
          tileId: 1,
          codePoint: 65,
        ),
        throwsA(isA<TcodNativeException>()),
      );
    });

    test('reserve converts native errors to TcodNativeException', () {
      _nextReserveResult = bindings.TCOD_Error.TCOD_E_ERROR.value;
      _nextTilesetReserveErrorMessage = 'Could not reserve tiles.';
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      expect(
        () => calls.reserve(
          ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90D),
          desired: 12,
        ),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'reserve tileset tiles',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_tileset_reserve',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not reserve tiles.',
              ),
        ),
      );
    });

    test('default tileset calls route through global native functions', () {
      _defaultTileset = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90E);
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      expect(calls.getDefaultTileset().address, 0x90E);
      calls.setDefaultTileset(
        ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x90F),
      );

      expect(_setDefaultTileset?.address, 0x90F);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_tileset_new' => ffi.Pointer.fromFunction<_TilesetNewNative>(
      _fakeTilesetNew,
    ).cast<T>(),
    'TCOD_tileset_load' => ffi.Pointer.fromFunction<_TilesetLoadNative>(
      _fakeTilesetLoad,
    ).cast<T>(),
    'TCOD_tileset_load_mem' => ffi.Pointer.fromFunction<_TilesetLoadMemNative>(
      _fakeTilesetLoadMem,
    ).cast<T>(),
    'TCOD_tileset_load_raw' => ffi.Pointer.fromFunction<_TilesetLoadRawNative>(
      _fakeTilesetLoadRaw,
    ).cast<T>(),
    'TCOD_tileset_delete' => ffi.Pointer.fromFunction<_TilesetDeleteNative>(
      _fakeTilesetDelete,
    ).cast<T>(),
    'TCOD_tileset_get_tile_width_' =>
      ffi.Pointer.fromFunction<_TilesetDimensionNative>(
        _fakeTilesetDimension,
        0,
      ).cast<T>(),
    'TCOD_tileset_get_tile_height_' =>
      ffi.Pointer.fromFunction<_TilesetDimensionNative>(
        _fakeTilesetDimension,
        0,
      ).cast<T>(),
    'TCOD_tileset_get_tile_' => ffi.Pointer.fromFunction<_TilesetTileNative>(
      _fakeTilesetGetTile,
      -1,
    ).cast<T>(),
    'TCOD_tileset_set_tile_' => ffi.Pointer.fromFunction<_TilesetTileNative>(
      _fakeTilesetSetTile,
      -1,
    ).cast<T>(),
    'TCOD_tileset_assign_tile' =>
      ffi.Pointer.fromFunction<_TilesetAssignNative>(
        _fakeTilesetAssignTile,
        -1,
      ).cast<T>(),
    'TCOD_tileset_notify_tile_changed' =>
      ffi.Pointer.fromFunction<_TilesetNotifyNative>(
        _fakeTilesetNotifyTileChanged,
      ).cast<T>(),
    'TCOD_tileset_reserve' => ffi.Pointer.fromFunction<_TilesetReserveNative>(
      _fakeTilesetReserve,
      -1,
    ).cast<T>(),
    'TCOD_tileset_load_fallback_font_' =>
      ffi.Pointer.fromFunction<_TilesetFallbackNative>(
        _fakeTilesetFallback,
      ).cast<T>(),
    'TCOD_load_truetype_font_' =>
      ffi.Pointer.fromFunction<_TilesetTrueTypeNative>(
        _fakeTilesetTrueType,
      ).cast<T>(),
    'TCOD_get_default_tileset' =>
      ffi.Pointer.fromFunction<_TilesetGetDefaultNative>(
        _fakeGetDefaultTileset,
      ).cast<T>(),
    'TCOD_set_default_tileset' =>
      ffi.Pointer.fromFunction<_TilesetSetDefaultNative>(
        _fakeSetDefaultTileset,
      ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetNew(
  int tileWidth,
  int tileHeight,
) {
  _capturedCreateArgs = (tileWidth: tileWidth, tileHeight: tileHeight);
  return _createdTilesetPointer;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoad(
  ffi.Pointer<ffi.Char> filename,
  int columns,
  int rows,
  int n,
  ffi.Pointer<ffi.Int> charmap,
) {
  _capturedLoadArgs = (
    path: filename.cast<pkg_ffi.Utf8>().toDartString(),
    columns: columns,
    rows: rows,
    n: n,
  );
  _capturedCharmap = <int>[
    for (var index = 0; index < n; index++) charmap[index],
  ];
  if (_nextTilesetLoadErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdTilesetPointer;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoadMem(
  int length,
  ffi.Pointer<ffi.UnsignedChar> buffer,
  int columns,
  int rows,
  int n,
  ffi.Pointer<ffi.Int> charmap,
) {
  _capturedLoadMemArgs = (length: length, columns: columns, rows: rows, n: n);
  _capturedBytes = <int>[
    for (var index = 0; index < length; index++) buffer[index],
  ];
  _capturedCharmap = <int>[
    for (var index = 0; index < n; index++) charmap[index],
  ];
  return _createdTilesetPointer;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoadRaw(
  int width,
  int height,
  ffi.Pointer<bindings.TCOD_ColorRGBA> pixels,
  int columns,
  int rows,
  int n,
  ffi.Pointer<ffi.Int> charmap,
) {
  _capturedLoadRawArgs = (
    width: width,
    height: height,
    columns: columns,
    rows: rows,
    n: n,
  );
  _capturedPixels = <TcodRgbaColor>[
    for (var index = 0; index < width * height; index++)
      TcodRgbaColor(
        r: pixels[index].r,
        g: pixels[index].g,
        b: pixels[index].b,
        a: pixels[index].a,
      ),
  ];
  _capturedCharmap = <int>[
    for (var index = 0; index < n; index++) charmap[index],
  ];
  return _createdTilesetPointer;
}

void _fakeTilesetDelete(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
  _deletedTileset = tileset;
}

int _fakeTilesetDimension(ffi.Pointer<bindings.TCOD_Tileset> tileset) => 8;

int _fakeTilesetGetTile(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int codePoint,
  ffi.Pointer<bindings.TCOD_ColorRGBA> buffer,
) {
  if (_nextTilesetTileErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  if (_nextTileResult < 0) {
    return _nextTileResult;
  }
  buffer[0]
    ..r = 1
    ..g = 2
    ..b = 3
    ..a = 4;
  if (buffer.address != 0) {
    buffer[1]
      ..r = 5
      ..g = 6
      ..b = 7
      ..a = 8;
  }
  return _nextTileResult;
}

int _fakeTilesetSetTile(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int codePoint,
  ffi.Pointer<bindings.TCOD_ColorRGBA> buffer,
) {
  _capturedPixels = <TcodRgbaColor>[
    TcodRgbaColor(
      r: buffer[0].r,
      g: buffer[0].g,
      b: buffer[0].b,
      a: buffer[0].a,
    ),
  ];
  return _nextTileResult;
}

int _fakeTilesetAssignTile(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int tileId,
  int codePoint,
) {
  _capturedAssignArgs = (tileId: tileId, codePoint: codePoint);
  return _nextAssignResult;
}

void _fakeTilesetNotifyTileChanged(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int tileId,
) {
  _capturedNotifyArgs = (address: tileset.address, tileId: tileId);
}

int _fakeTilesetReserve(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int desired,
) {
  if (_nextTilesetReserveErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  _capturedReserveArgs = (address: tileset.address, desired: desired);
  return _nextReserveResult;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetFallback(
  int tileWidth,
  int tileHeight,
) {
  _capturedCreateArgs = (tileWidth: tileWidth, tileHeight: tileHeight);
  return _createdTilesetPointer;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetTrueType(
  ffi.Pointer<ffi.Char> path,
  int tileWidth,
  int tileHeight,
) {
  _capturedTrueTypeArgs = (
    path: path.cast<pkg_ffi.Utf8>().toDartString(),
    tileWidth: tileWidth,
    tileHeight: tileHeight,
  );
  return _createdTilesetPointer;
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeGetDefaultTileset() {
  return _defaultTileset ?? ffi.nullptr;
}

void _fakeSetDefaultTileset(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
  _setDefaultTileset = tileset;
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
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

  _createdTilesetPointer = ffi.nullptr;
  _capturedLoadArgs = null;
  _capturedCreateArgs = null;
  _capturedLoadMemArgs = null;
  _capturedLoadRawArgs = null;
  _capturedTrueTypeArgs = null;
  _capturedAssignArgs = null;
  _capturedNotifyArgs = null;
  _capturedReserveArgs = null;
  _capturedCharmap = <int>[];
  _capturedBytes = <int>[];
  _capturedPixels = <TcodRgbaColor>[];
  _deletedTileset = null;
  _defaultTileset = null;
  _setDefaultTileset = null;
  _nextTilesetLoadErrorMessage = null;
  _nextTilesetTileErrorMessage = null;
  _nextTilesetReserveErrorMessage = null;
  _nextTileResult = 0;
  _nextAssignResult = 0;
  _nextReserveResult = bindings.TCOD_Error.TCOD_E_OK.value;
}
