import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as b;
import '../../runtime/src/tcod_exception.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'owned_native_resource.dart';

/// Native resources retained by the context's cleanup callback. These must
/// never reference the Dart context, renderer or their public wrappers.
final class SdlAtlasNative extends OwnedNativeResource {
  SdlAtlasNative(
    this._api,
    ffi.Pointer<b.SDL_Renderer> renderer,
    ffi.Pointer<b.TCOD_Tileset> tileset,
  ) : _atlas = callAndRequirePointer(
        _api,
        () => _api.TCOD_sdl2_atlas_new(renderer, tileset),
        operation: 'create SDL atlas',
        nativeSymbol: 'TCOD_sdl2_atlas_new',
      ) {
    // libtcod 2.3.4 can return an atlas even when SDL_CreateTexture failed.
    if (_atlas.ref.texture == ffi.nullptr) {
      _api.TCOD_sdl2_atlas_delete(_atlas);
      throw TcodNativeException(
        operation: 'create SDL atlas',
        nativeSymbol: 'TCOD_sdl2_atlas_new',
        fallbackMessage: 'Could not allocate the SDL atlas texture.',
      );
    }
  }

  final b.TcodBindings _api;
  final ffi.Pointer<b.TCOD_TilesetAtlasSDL2> _atlas;
  final _textures = <SdlTextureNative>{};

  @override
  String get resourceType => 'TcodSdlAtlas';

  SdlTextureNative createTexture(
    ffi.Pointer<b.TCOD_Console> console, {
    required bool cached,
  }) {
    ensureNotDisposed('createTexture');
    return withNativeAllocationScope((scope) {
      final target = scope.allocateOutPointer<b.SDL_Texture>();
      final cache = cached ? scope.allocateOutPointer<b.TCOD_Console>() : null;
      try {
        callAndRequireSuccess(
          _api,
          () => _api.TCOD_sdl2_render_texture_setup(
            _atlas,
            console,
            cache ?? ffi.nullptr,
            target,
          ),
          operation: 'prepare SDL texture',
          nativeSymbol: 'TCOD_sdl2_render_texture_setup',
        );
        final pointer = requirePointer(
          _api,
          target.value,
          operation: 'prepare SDL texture',
          nativeSymbol: 'TCOD_sdl2_render_texture_setup',
        );
        final texture = SdlTextureNative._(
          this,
          pointer,
          cache?.value ?? ffi.nullptr,
        );
        _textures.add(texture);
        return texture;
      } catch (_) {
        // libtcod may allocate the texture before cache creation fails.
        if (cache != null && cache.value != ffi.nullptr) {
          _api.TCOD_console_delete(cache.value);
        }
        if (target.value != ffi.nullptr) _api.SDL_DestroyTexture(target.value);
        rethrow;
      }
    });
  }

  @override
  void disposeResource() {
    while (_textures.isNotEmpty) {
      _textures.first.dispose();
    }
    _api.TCOD_sdl2_atlas_delete(_atlas);
  }
}

final class SdlTextureNative extends OwnedNativeResource {
  SdlTextureNative._(this._owner, this._target, this._cache);

  final SdlAtlasNative _owner;
  final ffi.Pointer<b.SDL_Texture> _target;
  final ffi.Pointer<b.TCOD_Console> _cache;

  @override
  String get resourceType => 'TcodSdlTexture';

  int get address {
    ensureNotDisposed('address');
    return _target.address;
  }

  void render(ffi.Pointer<b.TCOD_Console> console) {
    ensureNotDisposed('render');
    final api = _owner._api;
    callAndRequireSuccess(
      api,
      () =>
          api.TCOD_sdl2_render_texture(_owner._atlas, console, _cache, _target),
      operation: 'render SDL texture',
      nativeSymbol: 'TCOD_sdl2_render_texture',
    );
  }

  void invalidateCache() {
    ensureNotDisposed('invalidateCache');
    if (_cache == ffi.nullptr) return;
    // Match libtcod's setup_cache_console sentinel, including for blank tiles.
    final cache = _cache.ref;
    for (var i = 0; i < cache.elements; i++) {
      cache.tiles[i].ch = -1;
    }
  }

  @override
  void disposeResource() {
    _owner._textures.remove(this);
    if (_cache != ffi.nullptr) _owner._api.TCOD_console_delete(_cache);
    _owner._api.SDL_DestroyTexture(_target);
  }
}
