import 'dart:ffi';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as b;
import 'package:ffi/ffi.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  test(
    'SDL atlas renders cached and uncached RGBA layers into separate targets',
    () {
      final host = resolveSmokeEnvironment().host;
      final path = packagedSdlLibraryPath(host);
      TcodRuntime.configure(
        libraryPath: host.packagedLibraryPath,
        sdlLibraryPath: path,
      );
      final sdl = DynamicLibrary.open(path);
      final tileset = TcodTileset.create(tileWidth: 2, tileHeight: 1);
      addTearDown(tileset.dispose);
      tileset.setTile(65, const [TcodColor.white, TcodColor.transparent]);
      final context = TcodContext.create(
        tileset: tileset,
        options: TcodContextOptions(
          columns: 8,
          rows: 8,
          hidden: true,
          vsync: false,
        ),
      );
      addTearDown(context.dispose);
      final renderer = context.sdlRenderer!;
      final atlas = TcodSdlAtlas.create(renderer: renderer, tileset: tileset);
      addTearDown(atlas.dispose);
      final console = TcodConsole.create(width: 2, height: 1);
      addTearDown(console.dispose);
      final layer = TcodSdlTexture.create(atlas: atlas, console: console);
      addTearDown(layer.dispose);
      final other = TcodSdlTexture.create(
        atlas: atlas,
        console: console,
        cached: false,
      );
      addTearDown(other.dispose);
      expect((layer.width, layer.height), (4, 1));
      expect(layer.address, isNot(other.address));

      const tile = TcodConsoleTile(
        codePoint: 65,
        foreground: TcodColor.red,
        background: TcodColor.transparent,
      );
      console.tilesRgb[0][0] = tile;
      console.tilesRgb[1][0] = tile.copyWith(foreground: TcodColor.blue);
      layer.render();
      other.render();
      List<int> read(TcodSdlTexture texture, int x) =>
          _readPixel(sdl, renderer.address, texture.address, x);
      expect(read(layer, 0), [255, 0, 0, 255]);
      expect(read(layer, 1), [0, 0, 0, 0]);
      expect(read(layer, 2), [0, 0, 255, 255]);
      console.tilesRgb[0][0] = tile.copyWith(
        foreground: TcodColor.red.withAlpha(128),
      );
      layer.render();
      expect(read(layer, 0), [128, 0, 0, 128]);
      expect(read(other, 0), [255, 0, 0, 255]);
      expect(read(layer, 2), [0, 0, 255, 255]);
      // Simulate a reset by erasing the texture without changing the console.
      final target = sdl
          .lookupFunction<
            Bool Function(Pointer<Void>, Pointer<Void>),
            bool Function(Pointer<Void>, Pointer<Void>)
          >('SDL_SetRenderTarget');
      final clear = sdl
          .lookupFunction<
            Bool Function(Pointer<Void>),
            bool Function(Pointer<Void>)
          >('SDL_RenderClear');
      final r = Pointer<Void>.fromAddress(renderer.address);
      expect(target(r, Pointer.fromAddress(layer.address)), isTrue);
      try {
        expect(clear(r), isTrue);
      } finally {
        expect(target(r, nullptr), isTrue);
      }
      expect(read(layer, 0), read(layer, 2));
      layer.invalidateCache();
      layer.render();
      expect(read(layer, 0), [128, 0, 0, 128]);
      expect(read(layer, 2), [0, 0, 255, 255]);
      context.dispose();
      expect(layer.render, throwsA(isA<TcodDisposedException>()));
      expect(() => other.address, throwsA(isA<TcodDisposedException>()));
    },
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
  );
}

// Read back through SDL itself so that this checks the actual GPU texture.
List<int> _readPixel(DynamicLibrary sdl, int renderer, int texture, int x) {
  final setTarget = sdl
      .lookupFunction<
        Bool Function(Pointer<Void>, Pointer<Void>),
        bool Function(Pointer<Void>, Pointer<Void>)
      >('SDL_SetRenderTarget');
  final read = sdl
      .lookupFunction<
        Pointer<b.SDL_Surface> Function(Pointer<Void>, Pointer<Void>),
        Pointer<b.SDL_Surface> Function(Pointer<Void>, Pointer<Void>)
      >('SDL_RenderReadPixels');
  final pixel = sdl
      .lookupFunction<
        Bool Function(
          Pointer<b.SDL_Surface>,
          Int32,
          Int32,
          Pointer<Uint8>,
          Pointer<Uint8>,
          Pointer<Uint8>,
          Pointer<Uint8>,
        ),
        bool Function(
          Pointer<b.SDL_Surface>,
          int,
          int,
          Pointer<Uint8>,
          Pointer<Uint8>,
          Pointer<Uint8>,
          Pointer<Uint8>,
        )
      >('SDL_ReadSurfacePixel');
  final r = Pointer<Void>.fromAddress(renderer);
  expect(setTarget(r, Pointer<Void>.fromAddress(texture)), isTrue);
  try {
    final surface = read(r, nullptr);
    expect(surface, isNot(nullptr));
    final rgba = calloc<Uint8>(4);
    try {
      expect(pixel(surface, x, 0, rgba, rgba + 1, rgba + 2, rgba + 3), isTrue);
      return rgba.asTypedList(4).toList();
    } finally {
      calloc.free(rgba);
      b.TcodBindings(sdl).SDL_DestroySurface(surface);
    }
  } finally {
    expect(setTarget(r, nullptr), isTrue);
  }
}
