// The fake overrides methods named after the native symbols.
// ignore_for_file: non_constant_identifier_names

import 'dart:ffi';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as b;
import 'package:dart_tcod/src/console/src/tcod_console.dart' as consoles;
import 'package:dart_tcod/src/context/src/tcod_context.dart' as contexts;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart' as tilesets;
import 'package:ffi/ffi.dart';
import 'package:test/test.dart';

void main() {
  late _Bindings api;
  late TcodContext context;
  late TcodTileset tileset;
  late TcodConsole console;

  setUp(() {
    api = _Bindings();
    context = contexts.createTcodContextForTest(
      options: TcodContextOptions(columns: 2, rows: 1),
      createNativeContext:
          ({
            required columns,
            required rows,
            required rendererType,
            required vsync,
            required sdlWindowFlags,
            required windowTitle,
            required argv,
            required windowX,
            required windowY,
            required windowXyDefined,
            required pixelWidth,
            required pixelHeight,
            required console,
            required tileset,
          }) => Pointer.fromAddress(1),
      deleteNativeContext: (_) => api.released.add('context'),
      getNativeSdlRenderer: () => Pointer.fromAddress(2),
    );
    tileset = tilesets.createTcodTilesetForTest(
      tileWidth: 8,
      tileHeight: 12,
      createNativeTileset: ({required tileWidth, required tileHeight}) =>
          Pointer.fromAddress(3),
      deleteNativeTileset: (_) {},
    );
    console = consoles.createTcodConsoleForTest(
      width: 2,
      height: 1,
      createNativeConsole: ({required width, required height}) =>
          Pointer.fromAddress(4),
      deleteNativeConsole: (_) {},
    );
    addTearDown(tileset.dispose);
    addTearDown(console.dispose);
    addTearDown(context.dispose);
  });

  TcodSdlAtlas createAtlas() =>
      contexts.createTcodSdlAtlasForTest(context.sdlRenderer!, tileset, api);
  final disposed = throwsA(isA<TcodDisposedException>());

  test(
    'shares an atlas and keeps the cache and texture stable across frames',
    () {
      final atlas = createAtlas();
      final texture = TcodSdlTexture.create(atlas: atlas, console: console);
      final second = TcodSdlTexture.create(
        atlas: atlas,
        console: console,
        cached: false,
      );
      expect((texture.width, texture.height), (16, 12));
      expect(texture.address, 6);
      expect(second.address, 7);
      texture.render();
      expect(api.lastCache.ref.tiles[0].ch, 0);
      texture.invalidateCache();
      expect(api.lastCache.ref.tiles[0].ch, -1);
      expect(api.lastCache.ref.tiles[1].ch, -1);
      texture.render();
      second.invalidateCache();
      second.render();
      expect(api.lastCache, nullptr);
      expect(api.frames, [6, 6, 7]);
      expect(api.setups, 2);
      texture.dispose();
      texture.dispose();
      expect(texture.render, disposed);
      expect(texture.invalidateCache, disposed);
      expect(() => texture.address, disposed);
      second.render();
      atlas.dispose();
      atlas.dispose();
      expect(second.render, disposed);
      expect(
        () => TcodSdlTexture.create(atlas: atlas, console: console),
        disposed,
      );
      expect(api.released, ['cache', 'texture6', 'texture7', 'atlas']);
    },
  );

  test(
    'context releases dependent resources before the renderer exactly once',
    () {
      final renderer = context.sdlRenderer!;
      final atlas = createAtlas();
      final texture = TcodSdlTexture.create(atlas: atlas, console: console);
      context.dispose();
      expect(
        () => TcodSdlAtlas.create(renderer: renderer, tileset: tileset),
        disposed,
      );
      expect(texture.render, disposed);
      expect(() => texture.address, disposed);
      texture.dispose();
      atlas.dispose();
      expect(api.released, ['cache', 'texture6', 'atlas', 'context']);
    },
  );

  test('rejects disposed inputs before native access', () {
    final atlas = createAtlas();
    tileset.dispose();
    expect(createAtlas, disposed);
    final texture = TcodSdlTexture.create(atlas: atlas, console: console);
    console.dispose();
    expect(texture.render, disposed);
    expect(
      () => TcodSdlTexture.create(atlas: atlas, console: console),
      disposed,
    );
    expect(api.frames, isEmpty);
    expect(api.setups, 1);
  });

  test('discards an atlas with no backing SDL texture', () {
    api.missingAtlasTexture = true;
    expect(createAtlas, throwsA(isA<TcodNativeException>()));
    context.dispose();
    expect(api.released, ['atlas', 'context']);
  });

  test('reports native errors and cleans up partially allocated targets', () {
    api.fail = true;
    expect(createAtlas, throwsA(isA<TcodNativeException>()));
    api.fail = false;
    final atlas = createAtlas();
    api.fail = true;
    expect(
      () => TcodSdlTexture.create(atlas: atlas, console: console),
      throwsA(
        isA<TcodNativeException>().having(
          (e) => e.nativeSymbol,
          'symbol',
          'TCOD_sdl2_render_texture_setup',
        ),
      ),
    );
    expect(api.released, ['cache', 'texture6']);
    api.fail = false;
    final texture = TcodSdlTexture.create(atlas: atlas, console: console);
    api.fail = true;
    expect(
      texture.render,
      throwsA(
        isA<TcodNativeException>().having(
          (e) => e.nativeSymbol,
          'symbol',
          'TCOD_sdl2_render_texture',
        ),
      ),
    );
    atlas.dispose();
    expect(api.released, ['cache', 'texture6', 'cache', 'texture7', 'atlas']);
  });
}

final class _Bindings extends b.TcodBindings {
  _Bindings()
    : super.fromLookup(
        <T extends NativeType>(String name) => throw StateError(name),
      );

  bool fail = false;
  bool missingAtlasTexture = false;
  late Pointer<b.TCOD_TilesetAtlasSDL2> activeAtlas;
  int setups = 0;
  final released = <String>[];
  final frames = <int>[];
  Pointer<b.TCOD_Console> lastCache = nullptr;

  @override
  void TCOD_clear_error() {}
  @override
  Pointer<Char> TCOD_get_error() => nullptr;

  @override
  Pointer<b.TCOD_TilesetAtlasSDL2> TCOD_sdl2_atlas_new(
    Pointer<b.SDL_Renderer> renderer,
    Pointer<b.TCOD_Tileset> tileset,
  ) {
    expect((renderer.address, tileset.address), (2, 3));
    if (fail) return nullptr;
    activeAtlas = calloc<b.TCOD_TilesetAtlasSDL2>();
    if (!missingAtlasTexture) activeAtlas.ref.texture = Pointer.fromAddress(5);
    return activeAtlas;
  }

  @override
  void TCOD_sdl2_atlas_delete(Pointer<b.TCOD_TilesetAtlasSDL2> atlas) {
    expect(atlas, activeAtlas);
    calloc.free(atlas);
    released.add('atlas');
  }

  @override
  b.TCOD_Error TCOD_sdl2_render_texture_setup(
    Pointer<b.TCOD_TilesetAtlasSDL2> atlas,
    Pointer<b.TCOD_Console> console,
    Pointer<Pointer<b.TCOD_Console>> cache,
    Pointer<Pointer<b.SDL_Texture>> target,
  ) {
    expect((atlas, console.address), (activeAtlas, 4));
    expect(target.value, nullptr);
    target.value = Pointer.fromAddress(5 + ++setups);
    if (cache != nullptr) {
      cache.value = calloc<b.TCOD_Console>();
      cache.value.ref
        ..elements = 2
        ..tiles = calloc<b.TCOD_ConsoleTile>(2);
    }
    return fail ? b.TCOD_Error.TCOD_E_ERROR : b.TCOD_Error.TCOD_E_OK;
  }

  @override
  b.TCOD_Error TCOD_sdl2_render_texture(
    Pointer<b.TCOD_TilesetAtlasSDL2> atlas,
    Pointer<b.TCOD_Console> console,
    Pointer<b.TCOD_Console> cache,
    Pointer<b.SDL_Texture> target,
  ) {
    expect((atlas, console.address), (activeAtlas, 4));
    frames.add(target.address);
    lastCache = cache;
    return fail ? b.TCOD_Error.TCOD_E_ERROR : b.TCOD_Error.TCOD_E_OK;
  }

  @override
  void TCOD_console_delete(Pointer<b.TCOD_Console> cache) {
    released.add('cache');
    calloc.free(cache.ref.tiles);
    calloc.free(cache);
  }

  @override
  void SDL_DestroyTexture(Pointer<b.SDL_Texture> texture) =>
      released.add('texture${texture.address}');
}
