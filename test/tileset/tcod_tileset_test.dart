import 'dart:collection';
import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/color/src/tcod_color.dart'
    show createUncheckedTcodColorForTest;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart' as internal;
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

void main() {
  group('TcodTileset', () {
    test('rejects negative padding before opening or decoding the PNG', () {
      expect(
        () => TcodTileset.loadTilesheet(
          path: 'missing.png',
          columns: 1,
          rows: 1,
          charmap: const [65],
          spacing: -1,
        ),
        throwsRangeError,
      );
      expect(
        () => TcodTileset.loadTilesheetFromMemory(
          bytes: Uint8List(1),
          columns: 1,
          rows: 1,
          charmap: const [65],
          margin: -1,
        ),
        throwsRangeError,
      );
    });

    test('rejects partial or empty tiles after removing padding', () {
      final bytes = img.encodePng(img.Image(width: 8, height: 6));
      TcodTileset load({int spacing = 0, int margin = 0, int rows = 2}) =>
          TcodTileset.loadTilesheetFromMemory(
            bytes: bytes,
            columns: 2,
            rows: rows,
            charmap: const [65],
            spacing: spacing,
            margin: margin,
          );
      expect(() => load(spacing: 1), throwsFormatException);
      expect(() => load(margin: 1, rows: 3), throwsFormatException);
      expect(() => load(margin: 3), throwsFormatException);
      expect(() => load(spacing: 6), throwsFormatException);
      expect(() => load(spacing: 2, rows: 0), throwsRangeError);
    });

    test('rejects a blank BDF path and empty BDF data', () {
      expect(() => TcodTileset.loadBdf(path: '   '), throwsArgumentError);
      expect(
        () => TcodTileset.loadBdfFromMemory(bytes: Uint8List(0)),
        throwsRangeError,
      );
    });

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

    test('create configures tile dimensions without source metadata', () {
      ({int tileWidth, int tileHeight})? captured;

      final tileset = internal.createTcodTilesetForTest(
        tileWidth: 10,
        tileHeight: 12,
        createNativeTileset:
            ({required int tileWidth, required int tileHeight}) {
              captured = (tileWidth: tileWidth, tileHeight: tileHeight);
              return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA20);
            },
        deleteNativeTileset: (_) {},
      );

      expect(captured, (tileWidth: 10, tileHeight: 12));
      expect(tileset.tileWidth, 10);
      expect(tileset.tileHeight, 12);
      expect(tileset.path, isNull);
      expect(tileset.columns, isNull);
      expect(tileset.rows, isNull);
      expect(tileset.charmap, isNull);
    });

    test('load preserves native tile dimensions', () {
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal8x8.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA21),
        deleteNativeTileset: (_) {},
        getNativeTileWidth: (_) => 8,
        getNativeTileHeight: (_) => 10,
      );

      expect(tileset.tileWidth, 8);
      expect(tileset.tileHeight, 10);
    });

    test('tile methods validate and route native callbacks', () {
      final calls = <String>[];
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA22),
        deleteNativeTileset: (_) {},
        getNativeTileWidth: (_) => 2,
        getNativeTileHeight: (_) => 2,
        getNativeTile: (nativeTileset, codePoint, out) {
          calls.add('get:${nativeTileset.address}:$codePoint:${out.length}');
          for (var i = 0; i < out.length; i++) {
            out[i] = i + 1;
          }
          return true;
        },
        setNativeTile: (nativeTileset, codePoint, pixels) {
          calls.add('set:${nativeTileset.address}:$codePoint');
          expect(pixels, [for (var i = 1; i <= 16; i++) i]);
        },
        assignNativeTile:
            (nativeTileset, {required int tileId, required int codePoint}) {
              calls.add('assign:${nativeTileset.address}:$tileId:$codePoint');
            },
      );

      final out = List<TcodColor>.filled(
        4,
        const TcodColor(r: 0, g: 0, b: 0, a: 0),
      );

      expect(tileset.getTileInto(65, out), isTrue);
      expect(out.first, const TcodColor(r: 1, g: 2, b: 3, a: 4));
      expect(
        tileset.getTile(65),
        equals(<TcodColor>[
          const TcodColor(r: 1, g: 2, b: 3, a: 4),
          const TcodColor(r: 5, g: 6, b: 7, a: 8),
          const TcodColor(r: 9, g: 10, b: 11, a: 12),
          const TcodColor(r: 13, g: 14, b: 15, a: 16),
        ]),
      );
      expect(tileset.getTileBytes(65), [for (var i = 1; i <= 16; i++) i]);
      tileset.setTile(66, out);
      tileset.assignTile(tileId: 3, codePoint: 67);

      expect(calls, <String>[
        'get:2594:65:16',
        'get:2594:65:16',
        'get:2594:65:16',

        'set:2594:66',
        'assign:2594:3:67',
      ]);
    });

    test('setTileBytes accepts RGBA and white alpha masks in row order', () {
      final writes = <List<int>>[];
      final tileset = internal.createTcodTilesetForTest(
        tileWidth: 2,
        tileHeight: 2,
        createNativeTileset: ({required tileWidth, required tileHeight}) =>
            ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xB01),
        deleteNativeTileset: (_) {},
        getNativeTileWidth: (_) => 2,
        getNativeTileHeight: (_) => 2,
        setNativeTile: (_, code, rgba) {
          expect(code, 0x416);
          writes.add(rgba.toList());
        },
      );
      addTearDown(tileset.dispose);
      final bytes = Uint8List.fromList(List.generate(18, (i) => i));
      tileset.setTileBytes(0x416, Uint8List.sublistView(bytes, 1, 17));
      tileset.setTileBytes(0x416, Uint8List.fromList([0, 1, 127, 255]));
      expect(writes, [
        bytes.sublist(1, 17),
        [
          for (final a in [0, 1, 127, 255]) ...[255, 255, 255, a],
        ],
      ]);
    });

    test('getTile returns null when native tile is missing', () {
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA23),
        deleteNativeTileset: (_) {},
        getNativeTileWidth: (_) => 1,
        getNativeTileHeight: (_) => 1,
        getNativeTile: (_, _, _) => false,
      );

      expect(tileset.getTile(65), isNull);
      expect(tileset.getTileBytes(65), isNull);
    });

    test('tile methods reject invalid inputs before native callbacks', () {
      var nativeCalls = 0;
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA24),
        deleteNativeTileset: (_) {},
        getNativeTileWidth: (_) => 2,
        getNativeTileHeight: (_) => 2,
        getNativeTile: (_, _, _) {
          nativeCalls++;
          return true;
        },
        setNativeTile: (_, _, _) {
          nativeCalls++;
        },
        assignNativeTile: (_, {required int tileId, required int codePoint}) {
          nativeCalls++;
        },
      );

      expect(
        () => tileset.getTileInto(
          -1,
          List<TcodColor>.filled(4, const TcodColor(r: 0, g: 0, b: 0)),
        ),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => tileset.setTile(65, const <TcodColor>[]),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => tileset.assignTile(tileId: -1, codePoint: 65),
        throwsA(isA<RangeError>()),
      );
      for (final length in [0, 3, 5, 12, 15, 17]) {
        expect(
          () => tileset.setTileBytes(65, Uint8List(length)),
          throwsArgumentError,
        );
      }
      expect(() => tileset.getTileBytes(-1), throwsRangeError);
      expect(() => tileset.setTileBytes(-1, Uint8List(4)), throwsRangeError);
      for (final value in [-1, 256]) {
        final invalid = createUncheckedTcodColorForTest(
          r: 1,
          g: 2,
          b: 3,
          a: value,
        );
        expect(
          () => tileset.setTile(65, [
            TcodColor.white,
            invalid,
            TcodColor.black,
            TcodColor.black,
          ]),
          throwsA(
            isA<RangeError>().having((e) => e.name, 'name', 'pixels[1].a'),
          ),
        );
      }
      tileset.dispose();
      expect(
        () => tileset.getTileBytes(65),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => tileset.setTileBytes(65, Uint8List(4)),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => tileset.setTile(65, const []),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(nativeCalls, 0);
    });

    test('default tileset getter wraps an owned native reference', () {
      ffi.Pointer<bindings.TCOD_Tileset>? deletedPointer;
      final tileset = internal.getDefaultTcodTilesetForTest(
        getDefaultNativeTileset: () =>
            ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA25),
        deleteNativeTileset: (nativeTileset) {
          deletedPointer = nativeTileset;
        },
        getNativeTileWidth: (_) => 9,
        getNativeTileHeight: (_) => 11,
      );

      expect(tileset.tileWidth, 9);
      expect(tileset.tileHeight, 11);
      expect(tileset.path, isNull);

      tileset.dispose();
      expect(deletedPointer?.address, 0xA25);
    });

    test('setDefaultTileset borrows a live tileset or clears default', () {
      final calls = <int>[];
      final tileset = internal.loadTcodTilesetForTest(
        path: 'terminal.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[64],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA26),
        deleteNativeTileset: (_) {},
      );

      internal.setDefaultTcodTilesetForTest(
        tileset,
        setDefaultNativeTileset: (nativeTileset) {
          calls.add(nativeTileset.address);
        },
      );
      internal.setDefaultTcodTilesetForTest(
        null,
        setDefaultNativeTileset: (nativeTileset) {
          calls.add(nativeTileset.address);
        },
      );

      expect(calls, <int>[0xA26, 0]);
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
      expect(() => tileset.charmap!.add(13), throwsUnsupportedError);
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
