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
typedef _TilesetLoadBdfNative =
    ffi.Pointer<bindings.TCOD_Tileset> Function(
      ffi.Int,
      ffi.Pointer<ffi.UnsignedChar>,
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
typedef _TilesetGetTileNative =
    ffi.Pointer<bindings.TCOD_ColorRGBA> Function(
      ffi.Pointer<bindings.TCOD_Tileset>,
      ffi.Int,
    );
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

void main() {
  group('Tileset symbol inventory', () {
    test('safe-core tileset wrapper symbols are available', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_tileset_observer_new',
        'TCOD_tileset_observer_delete',
        'TCOD_tileset_notify_tile_changed',
        'TCOD_tileset_reserve',
        'TCOD_load_bdf',
        'TCOD_tileset_load_truetype_',
        'TCOD_tileset_render_to_surface',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbolName) {
          lookedUpSymbols.add(symbolName);

          return switch (symbolName) {
            'TCOD_tileset_new' => ffi.Pointer.fromFunction<_TilesetNewNative>(
              _fakeTilesetNew,
            ).cast<T>(),
            'TCOD_tileset_load' => ffi.Pointer.fromFunction<_TilesetLoadNative>(
              _fakeTilesetLoad,
            ).cast<T>(),
            'TCOD_tileset_load_mem' =>
              ffi.Pointer.fromFunction<_TilesetLoadMemNative>(
                _fakeTilesetLoadMem,
              ).cast<T>(),
            'TCOD_load_bdf_memory' =>
              ffi.Pointer.fromFunction<_TilesetLoadBdfNative>(
                _fakeTilesetLoadBdf,
              ).cast<T>(),
            'TCOD_tileset_load_raw' =>
              ffi.Pointer.fromFunction<_TilesetLoadRawNative>(
                _fakeTilesetLoadRaw,
              ).cast<T>(),
            'TCOD_tileset_delete' =>
              ffi.Pointer.fromFunction<_TilesetDeleteNative>(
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
            'TCOD_tileset_get_tile_' =>
              ffi.Pointer.fromFunction<_TilesetTileNative>(
                _fakeTilesetTile,
                -1,
              ).cast<T>(),
            'TCOD_tileset_set_tile_' =>
              ffi.Pointer.fromFunction<_TilesetTileNative>(
                _fakeTilesetTile,
                -1,
              ).cast<T>(),
            'TCOD_tileset_assign_tile' =>
              ffi.Pointer.fromFunction<_TilesetAssignNative>(
                _fakeTilesetAssign,
                -1,
              ).cast<T>(),
            'TCOD_tileset_get_tile' =>
              ffi.Pointer.fromFunction<_TilesetGetTileNative>(
                _fakeTilesetGetTile,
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

      final pixels = pkg_ffi.calloc<bindings.TCOD_ColorRGBA>(1);
      addTearDown(() => pkg_ffi.calloc.free(pixels));

      bindingsLibrary.TCOD_tileset_new(8, 8);
      final tileset = bindingsLibrary.TCOD_tileset_load(
        filename,
        16,
        16,
        4,
        charmap,
      );
      bindingsLibrary.TCOD_tileset_load_mem(
        4,
        filename.cast<ffi.UnsignedChar>(),
        16,
        16,
        4,
        charmap,
      );
      bindingsLibrary.TCOD_load_bdf_memory(
        4,
        filename.cast<ffi.UnsignedChar>(),
      );
      bindingsLibrary.TCOD_tileset_load_raw(1, 1, pixels, 1, 1, 1, charmap);
      bindingsLibrary.TCOD_tileset_get_tile_width_(tileset);
      bindingsLibrary.TCOD_tileset_get_tile_height_(tileset);
      bindingsLibrary.TCOD_tileset_get_tile_(tileset, 65, pixels);
      bindingsLibrary.TCOD_tileset_set_tile_(tileset, 65, pixels);
      bindingsLibrary.TCOD_tileset_assign_tile(tileset, 0, 65);
      bindingsLibrary.TCOD_tileset_get_tile(tileset, 65);
      bindingsLibrary.TCOD_tileset_load_fallback_font_(8, 8);
      bindingsLibrary.TCOD_load_truetype_font_(filename, 8, 8);
      bindingsLibrary.TCOD_get_default_tileset();
      bindingsLibrary.TCOD_set_default_tileset(tileset);
      bindingsLibrary.TCOD_tileset_delete(tileset);

      expect(tileset.address, 0x404);
      expect(
        lookedUpSymbols,
        containsAll(<String>[
          'TCOD_tileset_new',
          'TCOD_tileset_load',
          'TCOD_tileset_load_mem',
          'TCOD_tileset_load_raw',
          'TCOD_load_bdf_memory',
          'TCOD_tileset_get_tile_width_',
          'TCOD_tileset_get_tile_height_',
          'TCOD_tileset_get_tile_',
          'TCOD_tileset_set_tile_',
          'TCOD_tileset_assign_tile',
          'TCOD_tileset_get_tile',
          'TCOD_tileset_load_fallback_font_',
          'TCOD_load_truetype_font_',
          'TCOD_get_default_tileset',
          'TCOD_set_default_tileset',
          'TCOD_tileset_delete',
        ]),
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

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetNew(
  int tileWidth,
  int tileHeight,
) {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x405);
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoadMem(
  int length,
  ffi.Pointer<ffi.UnsignedChar> buffer,
  int columns,
  int rows,
  int n,
  ffi.Pointer<ffi.Int> charmap,
) {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x406);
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
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x407);
}

int _fakeTilesetDimension(ffi.Pointer<bindings.TCOD_Tileset> tileset) => 8;

int _fakeTilesetTile(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int codePoint,
  ffi.Pointer<bindings.TCOD_ColorRGBA> pixels,
) {
  return 0;
}

int _fakeTilesetAssign(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int tileId,
  int codePoint,
) {
  return 0;
}

ffi.Pointer<bindings.TCOD_ColorRGBA> _fakeTilesetGetTile(
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
  int codePoint,
) {
  return ffi.Pointer<bindings.TCOD_ColorRGBA>.fromAddress(0x408);
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetFallback(
  int tileWidth,
  int tileHeight,
) {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x409);
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetTrueType(
  ffi.Pointer<ffi.Char> path,
  int tileWidth,
  int tileHeight,
) {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x40A);
}

ffi.Pointer<bindings.TCOD_Tileset> _fakeGetDefaultTileset() {
  return ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0x40B);
}

void _fakeSetDefaultTileset(ffi.Pointer<bindings.TCOD_Tileset> tileset) {}

ffi.Pointer<bindings.TCOD_Tileset> _fakeTilesetLoadBdf(
  int size,
  ffi.Pointer<ffi.UnsignedChar> bytes,
) => ffi.Pointer.fromAddress(0x404);
