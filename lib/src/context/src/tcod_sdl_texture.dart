part of 'tcod_context.dart';

void _disposeAtlases(Set<SdlAtlasNative> atlases) {
  for (final atlas in atlases) {
    atlas.dispose();
  }
  atlases.clear();
}

/// A tileset uploaded to one SDL renderer. Share it across console textures.
///
/// Dispose on the renderer thread. The context also disposes any remaining
/// atlases before destroying its renderer.
final class TcodSdlAtlas {
  TcodSdlAtlas._(
    this._context,
    this._native,
    this._tileWidth,
    this._tileHeight,
  );

  /// Create an atlas. libtcod retains a native reference to [tileset].
  factory TcodSdlAtlas.create({
    required TcodSdlRenderer renderer,
    required TcodTileset tileset,
  }) => _createAtlas(renderer, tileset, tcodDefaultBindings);

  final TcodContext _context;
  final SdlAtlasNative _native;
  final int _tileWidth;
  final int _tileHeight;

  /// Release the atlas and all its textures. Safe to call repeatedly.
  void dispose() {
    _context._atlases.remove(_native);
    _native.dispose();
  }
}

TcodSdlAtlas _createAtlas(
  TcodSdlRenderer renderer,
  TcodTileset tileset,
  bindings.TcodBindings Function() loadBindings,
) {
  final context = renderer._context;
  context.ensureNotDisposed('create SDL atlas');
  final handle = nativeTilesetHandleForContext(
    tileset,
    operation: 'create SDL atlas',
  );
  final native = SdlAtlasNative(loadBindings(), renderer._renderer, handle);
  context._atlases.add(native);
  return TcodSdlAtlas._(context, native, tileset.tileWidth, tileset.tileHeight);
}

TcodSdlAtlas createTcodSdlAtlasForTest(
  TcodSdlRenderer renderer,
  TcodTileset tileset,
  bindings.TcodBindings api,
) => _createAtlas(renderer, tileset, () => api);

/// An SDL render target bound to a single console and atlas.
///
/// Call [render] before sampling it. The source console is borrowed.
final class TcodSdlTexture {
  TcodSdlTexture._(this._atlas, this._console, this._native);

  /// Allocate a texture. With [cached] enabled, libtcod redraws changed cells.
  factory TcodSdlTexture.create({
    required TcodSdlAtlas atlas,
    required TcodConsole console,
    bool cached = true,
  }) {
    final handle = nativeConsoleHandleForOperation(
      console,
      operation: 'create SDL texture',
    );
    return TcodSdlTexture._(
      atlas,
      console,
      atlas._native.createTexture(handle, cached: cached),
    );
  }

  final TcodSdlAtlas _atlas;
  final TcodConsole _console;
  final SdlTextureNative _native;

  /// Width in pixels.
  int get width => _console.width * _atlas._tileWidth;

  /// Height in pixels.
  int get height => _console.height * _atlas._tileHeight;

  /// Borrowed SDL_Texture address. Never destroy it or use it after disposal
  /// of this texture, its atlas or its context.
  int get address => _native.address;

  /// Update this texture without presenting a frame.
  void render() {
    _native.render(
      nativeConsoleHandleForOperation(
        _console,
        operation: 'render SDL texture',
      ),
    );
  }

  /// Force a full redraw on the next [render], e.g. after SDL resets targets.
  /// Does nothing for uncached textures.
  void invalidateCache() => _native.invalidateCache();

  /// Release the texture and cache, leaving the console and atlas alive.
  void dispose() => _native.dispose();
}
