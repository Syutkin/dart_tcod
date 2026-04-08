import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import '../../console/src/tcod_console.dart';
import '../../tileset/src/tcod_tileset.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_context_options.dart';
import 'tcod_renderer_type.dart';

typedef CreateNativeContextCallback =
    ffi.Pointer<bindings.TCOD_Context> Function({
      required int columns,
      required int rows,
      required bindings.TCOD_renderer_t rendererType,
      required bool vsync,
      required int sdlWindowFlags,
      required String windowTitle,
      required List<String> argv,
      required int windowX,
      required int windowY,
      required bool windowXyDefined,
      required int pixelWidth,
      required int pixelHeight,
      required ffi.Pointer<bindings.TCOD_Console>? console,
      required ffi.Pointer<bindings.TCOD_Tileset>? tileset,
    });
typedef DeleteNativeContextCallback =
    void Function(ffi.Pointer<bindings.TCOD_Context> nativeContext);
typedef PresentNativeConsoleCallback = void Function(TcodConsole console);

/// Safe owner for a native libtcod rendering context.
final class TcodContext extends OwnedNativeResource {
  TcodContext._(
    this.options,
    this._nativeContext,
    this._deleteNativeContext,
    this._presentNativeConsole,
  );

  factory TcodContext.create(
    TcodLibrary library, {
    required TcodContextOptions options,
    TcodTileset? tileset,
  }) {
    final nativeCalls = TcodContextNativeCalls.fromLibrary(library);
    return _createTcodContext(
      nativeCalls: nativeCalls,
      options: options,
      tileset: tileset,
      createNativeContext:
          ({
            required int columns,
            required int rows,
            required bindings.TCOD_renderer_t rendererType,
            required bool vsync,
            required int sdlWindowFlags,
            required String windowTitle,
            required List<String> argv,
            required int windowX,
            required int windowY,
            required bool windowXyDefined,
            required int pixelWidth,
            required int pixelHeight,
            required ffi.Pointer<bindings.TCOD_Console>? console,
            required ffi.Pointer<bindings.TCOD_Tileset>? tileset,
          }) {
            return nativeCalls.createContext(
              columns: columns,
              rows: rows,
              rendererType: rendererType,
              vsync: vsync,
              sdlWindowFlags: sdlWindowFlags,
              windowTitle: windowTitle,
              argv: argv,
              windowX: windowX,
              windowY: windowY,
              windowXyDefined: windowXyDefined,
              pixelWidth: pixelWidth,
              pixelHeight: pixelHeight,
              console: console,
              tileset: tileset,
            );
          },
      deleteNativeContext: nativeCalls.deleteContext,
    );
  }

  final TcodContextOptions options;
  ffi.Pointer<bindings.TCOD_Context> _nativeContext;
  final DeleteNativeContextCallback _deleteNativeContext;
  final PresentNativeConsoleCallback _presentNativeConsole;

  void present(TcodConsole console) {
    ensureNotDisposed('present');
    _presentNativeConsole(console);
  }

  @override
  void disposeResource() {
    final nativeContext = _nativeContext;
    _nativeContext = ffi.nullptr;
    _deleteNativeContext(nativeContext);
  }
}

TcodContext createTcodContextForTest({
  required TcodContextOptions options,
  required CreateNativeContextCallback createNativeContext,
  required DeleteNativeContextCallback deleteNativeContext,
  PresentNativeConsoleCallback presentNativeConsole = _noopPresentNativeConsole,
  TcodTileset? tileset,
}) {
  return _createTcodContext(
    options: options,
    tileset: tileset,
    createNativeContext: createNativeContext,
    deleteNativeContext: deleteNativeContext,
    presentNativeConsole: presentNativeConsole,
  );
}

TcodContext _createTcodContext({
  TcodContextNativeCalls? nativeCalls,
  required TcodContextOptions options,
  TcodTileset? tileset,
  required CreateNativeContextCallback createNativeContext,
  required DeleteNativeContextCallback deleteNativeContext,
  PresentNativeConsoleCallback? presentNativeConsole,
}) {
  final windowPosition = options.windowPosition;
  final pixelSize = options.pixelSize;
  final nativeContext = createNativeContext(
    columns: options.columns,
    rows: options.rows,
    rendererType: _mapRendererType(options.renderer),
    vsync: options.vsync,
    sdlWindowFlags: 0,
    windowTitle: options.windowTitle,
    argv: const <String>[],
    windowX: windowPosition?.x ?? 0,
    windowY: windowPosition?.y ?? 0,
    windowXyDefined: windowPosition != null,
    pixelWidth: pixelSize?.width ?? 0,
    pixelHeight: pixelSize?.height ?? 0,
    console: null,
    tileset: tileset == null
        ? null
        : nativeTilesetHandleForContext(tileset, operation: 'create'),
  );
  final presentCallback =
      presentNativeConsole ??
      (console) => nativeCalls!.present(
        context: nativeContext,
        console: nativeConsoleHandleForContext(console, operation: 'present'),
      );
  return TcodContext._(
    options,
    nativeContext,
    deleteNativeContext,
    presentCallback,
  );
}

void _noopPresentNativeConsole(TcodConsole console) {}

bindings.TCOD_renderer_t _mapRendererType(TcodRendererType renderer) {
  return switch (renderer) {
    TcodRendererType.glsl => bindings.TCOD_renderer_t.TCOD_RENDERER_GLSL,
    TcodRendererType.opengl => bindings.TCOD_renderer_t.TCOD_RENDERER_OPENGL,
    TcodRendererType.sdl => bindings.TCOD_renderer_t.TCOD_RENDERER_SDL,
    TcodRendererType.sdl2 => bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
    TcodRendererType.opengl2 => bindings.TCOD_renderer_t.TCOD_RENDERER_OPENGL2,
    TcodRendererType.xterm => bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM,
  };
}
