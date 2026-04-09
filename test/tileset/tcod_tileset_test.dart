import 'dart:collection';
import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart' as internal;
import 'package:test/test.dart';

void main() {
  group('TcodTileset', () {
    test('is available from the public package entrypoint', () {
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64, 65, 66],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA01),
        deleteNativeTileset: (_) {},
      );

      expect(tileset, isA<TcodTileset>());
      expect(tileset.path, 'terminal.png');
      expect(tileset.columns, 16);
      expect(tileset.rows, 16);
      expect(tileset.charmap, equals(<int>[64, 65, 66]));
    });

    test('test seam preserves metadata and dispose calls cleanup once', () {
      final createdPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0xA02,
      );
      ffi.Pointer<bindings.TCOD_Tileset>? deletedPointer;
      var deleteCalls = 0;

      final tileset = internal.loadTcodTilesetForTest(
        path: 'font.png',
        columns: 8,
        rows: 8,
        charmap: const <int>[1, 2, 3],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => createdPointer,
        deleteNativeTileset: (nativeTileset) {
          deleteCalls++;
          deletedPointer = nativeTileset;
        },
      );

      expect(tileset.path, 'font.png');
      expect(tileset.columns, 8);
      expect(tileset.rows, 8);
      expect(tileset.charmap, equals(<int>[1, 2, 3]));

      tileset.dispose();
      tileset.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, createdPointer.address);
    });

    test('load mapping forwards path grid and charmap to native load', () {
      _CapturedLoadArgs? captured;

      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal8x8.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64, 65, 66, 67],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) {
              captured = _CapturedLoadArgs(
                path: path,
                columns: columns,
                rows: rows,
                charmap: List<int>.of(charmap, growable: false),
              );
              return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
            },
        deleteNativeTileset: (_) {},
      );

      expect(tileset.path, 'terminal8x8.png');
      expect(tileset.columns, 16);
      expect(tileset.rows, 16);
      expect(tileset.charmap, equals(<int>[64, 65, 66, 67]));
      expect(captured, isNotNull);
      expect(captured!.path, 'terminal8x8.png');
      expect(captured!.columns, 16);
      expect(captured!.rows, 16);
      expect(captured!.charmap, equals(<int>[64, 65, 66, 67]));
    });

    test('rejects blank path before native load', () {
      var loadCalls = 0;

      expect(
        () => internal.loadTcodTilesetForTest(
          path: '',
          columns: 16,
          rows: 16,
          charmap: const <int>[1, 2, 3],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                loadCalls++;
                return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
              },
          deleteNativeTileset: (_) {},
        ),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'path')
              .having((error) => error.invalidValue, 'value', ''),
        ),
      );
      expect(loadCalls, 0);

      expect(
        () => internal.loadTcodTilesetForTest(
          path: '   ',
          columns: 16,
          rows: 16,
          charmap: const <int>[1, 2, 3],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                loadCalls++;
                return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
              },
          deleteNativeTileset: (_) {},
        ),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'path')
              .having((error) => error.invalidValue, 'value', '   '),
        ),
      );
      expect(loadCalls, 0);
    });

    test('rejects non-positive columns and rows before native load', () {
      var loadCalls = 0;

      expect(
        () => internal.loadTcodTilesetForTest(
          path: 'terminal.png',
          columns: 0,
          rows: 16,
          charmap: const <int>[1, 2, 3],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                loadCalls++;
                return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
              },
          deleteNativeTileset: (_) {},
        ),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'columns')
              .having((error) => error.invalidValue, 'value', 0),
        ),
      );
      expect(loadCalls, 0);

      expect(
        () => internal.loadTcodTilesetForTest(
          path: 'terminal.png',
          columns: 16,
          rows: -1,
          charmap: const <int>[1, 2, 3],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                loadCalls++;
                return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
              },
          deleteNativeTileset: (_) {},
        ),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'rows')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );
      expect(loadCalls, 0);
    });

    test('rejects empty charmap before native load', () {
      var loadCalls = 0;

      expect(
        () => internal.loadTcodTilesetForTest(
          path: 'terminal.png',
          columns: 16,
          rows: 16,
          charmap: const <int>[],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                loadCalls++;
                return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA03);
              },
          deleteNativeTileset: (_) {},
        ),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'charmap')
              .having((error) => error.invalidValue, 'value', isEmpty),
        ),
      );
      expect(loadCalls, 0);
    });

    test('charmap metadata is isolated from external mutation', () {
      final inputCharmap = <int>[10, 11, 12];

      final tileset = internal.loadTcodTilesetForTest(
        path: 'isolated.png',
        columns: 4,
        rows: 4,
        charmap: inputCharmap,
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA04),
        deleteNativeTileset: (_) {},
      );

      inputCharmap[0] = 99;

      expect(tileset.charmap, equals(<int>[10, 11, 12]));
      expect(tileset.charmap, isA<UnmodifiableListView<int>>());
      expect(() => tileset.charmap.add(13), throwsUnsupportedError);
      expect(tileset.charmap, equals(<int>[10, 11, 12]));
    });

    test('native load failures are propagated unchanged', () {
      expect(
        () => internal.loadTcodTilesetForTest(
          path: 'broken.png',
          columns: 16,
          rows: 16,
          charmap: const <int>[1, 2, 3],
          loadNativeTileset:
              ({
                required String path,
                required int columns,
                required int rows,
                required List<int> charmap,
              }) {
                throw TcodNativeException(
                  operation: 'load tileset',
                  nativeSymbol: 'TCOD_tileset_load',
                  nativeMessage: 'Could not load PNG.',
                );
              },
          deleteNativeTileset: (_) {},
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
                'Could not load PNG.',
              ),
        ),
      );
    });

    test('internal handle helper returns the live native pointer', () {
      final tileset = internal.loadTcodTilesetForTest(
        path: 'helper.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[0, 1, 2],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA05),
        deleteNativeTileset: (_) {},
      );

      final nativePointer = internal.nativeTilesetHandleForContext(
        tileset,
        operation: 'create',
      );

      expect(nativePointer.address, 0xA05);
    });

    test('internal handle helper throws after dispose', () {
      final tileset = internal.loadTcodTilesetForTest(
        path: 'disposed.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[0, 1, 2],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA06),
        deleteNativeTileset: (_) {},
      );

      tileset.dispose();

      expect(
        () => internal.nativeTilesetHandleForContext(
          tileset,
          operation: 'create',
        ),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodTileset',
              )
              .having((error) => error.operation, 'operation', 'create'),
        ),
      );
    });
  });

  group('TcodTilesetCharmap', () {
    test('predefined charmap constants are public and immutable', () {
      final tcod = TcodTilesetCharmap.tcod;
      final cp437 = TcodTilesetCharmap.cp437;

      expect(tcod.length, 256);
      expect(cp437.length, 256);
      expect(tcod, isA<List<int>>());
      expect(cp437, isA<List<int>>());
      expect(() => tcod.add(1), throwsUnsupportedError);
      expect(() => cp437.add(1), throwsUnsupportedError);
    });

    test('predefined charmap values match upstream sentinel entries', () {
      expect(TcodTilesetCharmap.tcod[0], 0x20);
      expect(TcodTilesetCharmap.tcod[43], 0x2591);
      expect(TcodTilesetCharmap.tcod[64], 0x2191);
      expect(TcodTilesetCharmap.tcod[255], 0x00);

      expect(TcodTilesetCharmap.cp437[0], 0x0000);
      expect(TcodTilesetCharmap.cp437[1], 0x263A);
      expect(TcodTilesetCharmap.cp437[127], 0x2302);
      expect(TcodTilesetCharmap.cp437[255], 0x00A0);
    });
  });
}

final class _CapturedLoadArgs {
  const _CapturedLoadArgs({
    required this.path,
    required this.columns,
    required this.rows,
    required this.charmap,
  });

  final String path;
  final int columns;
  final int rows;
  final List<int> charmap;
}
