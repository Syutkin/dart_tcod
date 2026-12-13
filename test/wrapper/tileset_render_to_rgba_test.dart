// The fake overrides methods named after the native symbols.
// ignore_for_file: non_constant_identifier_names

import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('TcodTilesetNativeCalls.renderToRgba', () {
    late _RenderBindings native;
    late TcodTilesetNativeCalls calls;
    final tileset = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(1);
    final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(2);

    setUp(() {
      native = _RenderBindings();
      calls = TcodTilesetNativeCalls(native);
      addTearDown(native.dispose);
    });

    test('copies packed rows from a surface with padding and frees it', () {
      final result = calls.renderToRgba(tileset, console, width: 1, height: 2);

      expect((result.width, result.height), (1, 2));
      expect(result.pixels, [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(native.renderCalls, 1);
      expect(native.destroyCalls, 1);
    });

    test('reports allocation failure before calling libtcod', () {
      native.failCreateSurface = true;
      expect(
        () => calls.renderToRgba(tileset, console, width: 1, height: 2),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'symbol',
                'SDL_CreateSurface',
              )
              .having(
                (error) => error.nativeMessage,
                'message',
                'simulated failure',
              ),
        ),
      );
      expect(native.renderCalls, 0);
      expect(native.destroyCalls, 0);
    });

    test('destroys the surface if libtcod returns an error', () {
      native.failRender = true;
      expect(
        () => calls.renderToRgba(tileset, console, width: 1, height: 2),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'symbol',
            'TCOD_tileset_render_to_surface',
          ),
        ),
      );
      expect(native.destroyCalls, 1);
    });

    test('rejects dimensions that would overflow native byte offsets', () {
      expect(
        () => calls.renderToRgba(tileset, console, width: 1 << 29, height: 1),
        throwsRangeError,
      );
      expect(native.renderCalls, 0);
    });
  });
}

final class _RenderBindings extends bindings.TcodBindings {
  _RenderBindings()
    : super.fromLookup(<T extends ffi.NativeType>(String symbol) {
        throw StateError(symbol);
      });

  final _message = 'simulated failure'.toNativeUtf8().cast<ffi.Char>();
  bool failCreateSurface = false;
  bool failRender = false;
  int renderCalls = 0;
  int destroyCalls = 0;

  @override
  ffi.Pointer<bindings.SDL_Surface> SDL_CreateSurface(
    int width,
    int height,
    bindings.SDL_PixelFormat format,
  ) {
    if (failCreateSurface) return ffi.nullptr;
    final surface = pkg_ffi.calloc<bindings.SDL_Surface>();
    final pixels = pkg_ffi.calloc<ffi.Uint8>(12);
    pixels.asTypedList(12).setAll(0, [1, 2, 3, 4, 0, 0, 5, 6, 7, 8, 0, 0]);
    surface.ref
      ..w = width
      ..h = height
      ..format = format
      ..pitch = 6
      ..pixels = pixels.cast();
    return surface;
  }

  @override
  void SDL_DestroySurface(ffi.Pointer<bindings.SDL_Surface> surface) {
    destroyCalls++;
    pkg_ffi.calloc.free(surface.ref.pixels);
    pkg_ffi.calloc.free(surface);
  }

  @override
  ffi.Pointer<ffi.Char> SDL_GetError() => _message;

  @override
  void TCOD_clear_error() {}

  @override
  ffi.Pointer<ffi.Char> TCOD_get_error() => _message;

  @override
  bindings.TCOD_Error TCOD_tileset_render_to_surface(
    ffi.Pointer<bindings.TCOD_Tileset> tileset,
    ffi.Pointer<bindings.TCOD_Console> console,
    ffi.Pointer<ffi.Pointer<bindings.TCOD_Console>> cache,
    ffi.Pointer<ffi.Pointer<bindings.SDL_Surface>> surfaceOut,
  ) {
    expect(cache, ffi.nullptr);
    renderCalls++;
    return failRender
        ? bindings.TCOD_Error.TCOD_E_ERROR
        : bindings.TCOD_Error.TCOD_E_OK;
  }

  void dispose() => pkg_ffi.malloc.free(_message);
}
