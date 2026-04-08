import 'dart:ffi' as ffi;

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
typedef _TilesetDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Tileset>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Tileset> _createdTilesetPointer = ffi.nullptr;
({String path, int columns, int rows, int n})? _capturedLoadArgs;
List<int> _capturedCharmap = <int>[];
ffi.Pointer<bindings.TCOD_Tileset>? _deletedTileset;
String? _nextTilesetLoadErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodTilesetNativeCalls', () {
    test('loadTilesetPng marshals path and charmap before loading', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x901,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadTilesetPng(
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

    test('loadTilesetPng passes n zero and null charmap for an empty list', () {
      _createdTilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x902,
      );
      final calls = TcodTilesetNativeCalls(_fakeBindings);

      final tileset = calls.loadTilesetPng(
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
      'loadTilesetPng converts a null pointer return into TcodNativeException',
      () {
        _nextTilesetLoadErrorMessage = 'Could not load tileset PNG.';
        final calls = TcodTilesetNativeCalls(_fakeBindings);

        expect(
          () => calls.loadTilesetPng(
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
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_tileset_load' => ffi.Pointer.fromFunction<_TilesetLoadNative>(
      _fakeTilesetLoad,
    ).cast<T>(),
    'TCOD_tileset_delete' => ffi.Pointer.fromFunction<_TilesetDeleteNative>(
      _fakeTilesetDelete,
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

void _fakeTilesetDelete(ffi.Pointer<bindings.TCOD_Tileset> tileset) {
  _deletedTileset = tileset;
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
  _capturedCharmap = <int>[];
  _deletedTileset = null;
  _nextTilesetLoadErrorMessage = null;
}
