import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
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

void main() {
  group('P5-04 tileset symbol inventory', () {
    test('only the minimal tileset loading symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_tileset_load_mem',
        'TCOD_tileset_load_raw',
        'TCOD_tileset_new',
        'TCOD_tileset_assign_tile',
        'TCOD_tileset_get_tile_width_',
        'TCOD_tileset_get_tile_height_',
        'TCOD_tileset_get_tile',
        'TCOD_tileset_get_tile_',
        'TCOD_tileset_set_tile_',
        'TCOD_tileset_observer_new',
        'TCOD_tileset_observer_delete',
        'TCOD_tileset_notify_tile_changed',
        'TCOD_tileset_reserve',
        'TCOD_tileset_load_fallback_font_',
        'TCOD_load_bdf',
        'TCOD_load_bdf_memory',
        'TCOD_load_truetype_font_',
        'TCOD_tileset_load_truetype_',
        'TCOD_get_default_tileset',
        'TCOD_set_default_tileset',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbolName) {
          lookedUpSymbols.add(symbolName);

          return switch (symbolName) {
            'TCOD_tileset_load' => ffi.Pointer.fromFunction<_TilesetLoadNative>(
              _fakeTilesetLoad,
            ).cast<T>(),
            'TCOD_tileset_delete' =>
              ffi.Pointer.fromFunction<_TilesetDeleteNative>(
                _fakeTilesetDelete,
              ).cast<T>(),
            _ => throw UnsupportedError(
              'Unexpected symbol lookup: $symbolName',
            ),
          };
        },
      );

      final filename = 'terminal8x8.png'
          .toNativeUtf8(allocator: pkg_ffi.calloc)
          .cast<ffi.Char>();
      final charmap = pkg_ffi.calloc<ffi.Int>(4);
      addTearDown(() {
        pkg_ffi.calloc.free(charmap);
        pkg_ffi.calloc.free(filename.cast<ffi.Void>());
      });
      charmap[0] = 64;
      charmap[1] = 65;
      charmap[2] = 66;
      charmap[3] = 67;

      final tileset = bindingsLibrary.TCOD_tileset_load(
        filename,
        16,
        16,
        4,
        charmap,
      );
      bindingsLibrary.TCOD_tileset_delete(tileset);

      expect(tileset.address, 0x404);
      expect(
        lookedUpSymbols,
        equals(<String>['TCOD_tileset_load', 'TCOD_tileset_delete']),
      );
      expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
    });
  });
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoad(
  ffi.Pointer<ffi.Char> filename,
  int columns,
  int rows,
  int n,
  ffi.Pointer<ffi.Int> charmap,
) {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x404);
}

void _fakeTilesetDelete(ffi.Pointer<bindings.TCOD_Tileset> tileset) {}
