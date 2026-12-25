import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../context/src/tcod_viewport_options.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for context create/delete calls.
final class TcodContextNativeCalls {
  TcodContextNativeCalls(this._bindingsLibrary);

  factory TcodContextNativeCalls.forDefaultRuntime() {
    return TcodContextNativeCalls(tcodDefaultBindings());
  }

  factory TcodContextNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodContextNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Context> createContext({
    required int columns,
    required int rows,
    required bindings.TCOD_renderer_t rendererType,
    required bool vsync,
    required int sdlWindowFlags,
    required String windowTitle,
    List<String> argv = const <String>[],
    int windowX = 0,
    int windowY = 0,
    bool windowXyDefined = false,
    int pixelWidth = 0,
    int pixelHeight = 0,
    ffi.Pointer<bindings.TCOD_Console>? console,
    ffi.Pointer<bindings.TCOD_Tileset>? tileset,
  }) {
    return withNativeAllocationScope((scope) {
      final params = scope.allocate<bindings.TCOD_ContextParams>();
      final out = scope.allocateOutPointer<bindings.TCOD_Context>();
      final titlePointer = scope.allocateUtf8(windowTitle);
      final argvPointer = _marshalArgv(argv, scope);
      final consolePointer = console ?? ffi.nullptr;
      final tilesetPointer = tileset ?? ffi.nullptr;

      params.ref
        ..window_x = windowX
        ..window_y = windowY
        ..pixel_width = pixelWidth
        ..pixel_height = pixelHeight
        ..columns = columns
        ..rows = rows
        ..renderer_type = rendererType.value
        ..tileset = tilesetPointer
        ..vsync = vsync ? 1 : 0
        ..sdl_window_flags = sdlWindowFlags
        ..window_title = titlePointer
        ..argc = argv.length
        ..argv = argvPointer
        ..cli_output = ffi.nullptr
        ..cli_userdata = ffi.nullptr
        ..window_xy_defined = windowXyDefined
        ..console = consolePointer;

      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_new(params, out),
        operation: 'create context',
        nativeSymbol: 'TCOD_context_new',
      );

      return requirePointer(
        _bindingsLibrary,
        out.value,
        operation: 'create context',
        nativeSymbol: 'TCOD_context_new',
        fallbackMessage: 'Context creation returned a NULL context pointer.',
      );
    });
  }

  void deleteContext(ffi.Pointer<bindings.TCOD_Context> context) {
    requireNonNullPointer(
      context,
      operation: 'delete context',
      nativeSymbol: 'TCOD_context_delete',
    );
    _bindingsLibrary.TCOD_context_delete(context);
  }

  void present({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required ffi.Pointer<bindings.TCOD_Console> console,
    TcodViewportOptions? viewport,
  }) {
    requireNonNullPointer(
      context,
      operation: 'present context',
      nativeSymbol: 'TCOD_context_present',
    );
    requireNonNullPointer(
      console,
      operation: 'present context',
      nativeSymbol: 'TCOD_context_present',
    );
    withNativeAllocationScope((scope) {
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_present(
          context,
          console,
          _marshalViewport(viewport, scope),
        ),
        operation: 'present context',
        nativeSymbol: 'TCOD_context_present',
      );
    });
  }

  ({int columns, int rows}) recommendedConsoleSize({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required double magnification,
  }) {
    requireNonNullPointer(
      context,
      operation: 'recommended console size',
      nativeSymbol: 'TCOD_context_recommended_console_size',
    );
    return withNativeAllocationScope((scope) {
      final columns = scope.allocate<ffi.Int>();
      final rows = scope.allocate<ffi.Int>();
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_recommended_console_size(
          context,
          magnification,
          columns,
          rows,
        ),
        operation: 'recommended console size',
        nativeSymbol: 'TCOD_context_recommended_console_size',
      );
      return (columns: columns.value, rows: rows.value);
    });
  }

  bindings.TCOD_renderer_t rendererType(
    ffi.Pointer<bindings.TCOD_Context> context,
  ) {
    requireNonNullPointer(
      context,
      operation: 'get context renderer type',
      nativeSymbol: 'TCOD_context_get_renderer_type',
    );
    return bindings.TCOD_renderer_t.fromValue(
      _bindingsLibrary.TCOD_context_get_renderer_type(context),
    );
  }

  ffi.Pointer<bindings.SDL_Renderer> sdlRenderer(
    ffi.Pointer<bindings.TCOD_Context> context,
  ) {
    requireNonNullPointer(
      context,
      operation: 'get SDL renderer',
      nativeSymbol: 'TCOD_context_get_sdl_renderer',
    );
    return _bindingsLibrary.TCOD_context_get_sdl_renderer(context);
  }

  ({double x, double y}) screenPixelToTileDouble({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required double x,
    required double y,
  }) {
    requireNonNullPointer(
      context,
      operation: 'convert screen pixel to tile',
      nativeSymbol: 'TCOD_context_screen_pixel_to_tile_d',
    );
    return withNativeAllocationScope((scope) {
      final nativeX = scope.allocate<ffi.Double>()..value = x;
      final nativeY = scope.allocate<ffi.Double>()..value = y;
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_screen_pixel_to_tile_d(
          context,
          nativeX,
          nativeY,
        ),
        operation: 'convert screen pixel to tile',
        nativeSymbol: 'TCOD_context_screen_pixel_to_tile_d',
      );
      return (x: nativeX.value, y: nativeY.value);
    });
  }

  ({int x, int y}) screenPixelToTileInt({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required int x,
    required int y,
  }) {
    requireNonNullPointer(
      context,
      operation: 'convert screen pixel to integer tile',
      nativeSymbol: 'TCOD_context_screen_pixel_to_tile_i',
    );
    return withNativeAllocationScope((scope) {
      final nativeX = scope.allocate<ffi.Int>()..value = x;
      final nativeY = scope.allocate<ffi.Int>()..value = y;
      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_screen_pixel_to_tile_i(
          context,
          nativeX,
          nativeY,
        ),
        operation: 'convert screen pixel to integer tile',
        nativeSymbol: 'TCOD_context_screen_pixel_to_tile_i',
      );
      return (x: nativeX.value, y: nativeY.value);
    });
  }

  void saveScreenshot({
    required ffi.Pointer<bindings.TCOD_Context> context,
    String? path,
  }) {
    requireNonNullPointer(
      context,
      operation: 'save context screenshot',
      nativeSymbol: 'TCOD_context_save_screenshot',
    );
    withNativeAllocationScope((scope) {
      final pathPointer = path == null ? ffi.nullptr : scope.allocateUtf8(path);
      callAndRequireSuccess(
        _bindingsLibrary,
        () =>
            _bindingsLibrary.TCOD_context_save_screenshot(context, pathPointer),
        operation: 'save context screenshot',
        nativeSymbol: 'TCOD_context_save_screenshot',
      );
    });
  }

  void changeTileset({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required ffi.Pointer<bindings.TCOD_Tileset> tileset,
  }) {
    requireNonNullPointer(
      context,
      operation: 'change context tileset',
      nativeSymbol: 'TCOD_context_change_tileset',
    );
    requireNonNullPointer(
      tileset,
      operation: 'change context tileset',
      nativeSymbol: 'TCOD_context_change_tileset',
    );
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_context_change_tileset(context, tileset),
      operation: 'change context tileset',
      nativeSymbol: 'TCOD_context_change_tileset',
    );
  }

  bool isWindowFullscreen(ffi.Pointer<bindings.TCOD_Context> context) {
    final flags = windowFlags(context);
    return flags & bindings.SDL_WINDOW_FULLSCREEN != 0;
  }

  void setWindowFullscreen({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required bool fullscreen,
  }) {
    final window = _sdlWindow(
      context,
      operation: 'set fullscreen state',
      nativeSymbol: 'SDL_SetWindowFullscreen',
    );
    callAndRequireTrueResult(
      _bindingsLibrary,
      () => _bindingsLibrary.SDL_SetWindowFullscreen(window, fullscreen),
      operation: 'set fullscreen state',
      nativeSymbol: 'SDL_SetWindowFullscreen',
    );
  }

  bool isWindowResizable(ffi.Pointer<bindings.TCOD_Context> context) {
    final flags = windowFlags(context);
    return flags & bindings.SDL_WINDOW_RESIZABLE != 0;
  }

  void setWindowResizable({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required bool resizable,
  }) {
    final window = _sdlWindow(
      context,
      operation: 'set resizable state',
      nativeSymbol: 'SDL_SetWindowResizable',
    );
    callAndRequireTrueResult(
      _bindingsLibrary,
      () => _bindingsLibrary.SDL_SetWindowResizable(window, resizable),
      operation: 'set resizable state',
      nativeSymbol: 'SDL_SetWindowResizable',
    );
  }

  void setWindowBorderless({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required bool borderless,
  }) {
    final window = _sdlWindow(
      context,
      operation: 'set borderless state',
      nativeSymbol: 'SDL_SetWindowBordered',
    );
    callAndRequireTrueResult(
      _bindingsLibrary,
      () => _bindingsLibrary.SDL_SetWindowBordered(window, !borderless),
      operation: 'set borderless state',
      nativeSymbol: 'SDL_SetWindowBordered',
    );
  }

  void setWindowInputGrabbed({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required bool inputGrabbed,
  }) {
    final window = _sdlWindow(
      context,
      operation: 'set input grabbed state',
      nativeSymbol: 'SDL_SetWindowMouseGrab',
    );
    callAndRequireTrueResult(
      _bindingsLibrary,
      () => _bindingsLibrary.SDL_SetWindowMouseGrab(window, inputGrabbed),
      operation: 'set input grabbed state',
      nativeSymbol: 'SDL_SetWindowMouseGrab',
    );
  }

  void showWindow(ffi.Pointer<bindings.TCOD_Context> context) {
    _callWindowAction(
      context,
      operation: 'show window',
      nativeSymbol: 'SDL_ShowWindow',
      action: _bindingsLibrary.SDL_ShowWindow,
    );
  }

  void hideWindow(ffi.Pointer<bindings.TCOD_Context> context) {
    _callWindowAction(
      context,
      operation: 'hide window',
      nativeSymbol: 'SDL_HideWindow',
      action: _bindingsLibrary.SDL_HideWindow,
    );
  }

  void maximizeWindow(ffi.Pointer<bindings.TCOD_Context> context) {
    _callWindowAction(
      context,
      operation: 'maximize window',
      nativeSymbol: 'SDL_MaximizeWindow',
      action: _bindingsLibrary.SDL_MaximizeWindow,
    );
  }

  void minimizeWindow(ffi.Pointer<bindings.TCOD_Context> context) {
    _callWindowAction(
      context,
      operation: 'minimize window',
      nativeSymbol: 'SDL_MinimizeWindow',
      action: _bindingsLibrary.SDL_MinimizeWindow,
    );
  }

  void restoreWindow(ffi.Pointer<bindings.TCOD_Context> context) {
    _callWindowAction(
      context,
      operation: 'restore window',
      nativeSymbol: 'SDL_RestoreWindow',
      action: _bindingsLibrary.SDL_RestoreWindow,
    );
  }

  int windowFlags(ffi.Pointer<bindings.TCOD_Context> context) {
    return _getWindowFlags(
      context,
      operation: 'get window flags',
      nativeSymbol: 'SDL_GetWindowFlags',
    );
  }

  int _getWindowFlags(
    ffi.Pointer<bindings.TCOD_Context> context, {
    required String operation,
    required String nativeSymbol,
  }) {
    final window = _sdlWindow(
      context,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
    return _bindingsLibrary.SDL_GetWindowFlags(window);
  }

  void _callWindowAction(
    ffi.Pointer<bindings.TCOD_Context> context, {
    required String operation,
    required String nativeSymbol,
    required bool Function(ffi.Pointer<bindings.SDL_Window>) action,
  }) {
    final window = _sdlWindow(
      context,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
    callAndRequireTrueResult(
      _bindingsLibrary,
      () => action(window),
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
  }

  ffi.Pointer<bindings.SDL_Window> _sdlWindow(
    ffi.Pointer<bindings.TCOD_Context> context, {
    required String operation,
    required String nativeSymbol,
  }) {
    requireNonNullPointer(
      context,
      operation: operation,
      nativeSymbol: 'TCOD_context_get_sdl_window',
    );
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_context_get_sdl_window(context),
      operation: operation,
      nativeSymbol: nativeSymbol,
      fallbackMessage: 'Context does not have an SDL window.',
    );
  }

  ffi.Pointer<bindings.TCOD_ViewportOptions> _marshalViewport(
    TcodViewportOptions? viewport,
    NativeAllocationScope scope,
  ) {
    if (viewport == null) {
      return ffi.nullptr;
    }

    final pointer = scope.allocate<bindings.TCOD_ViewportOptions>();
    pointer.ref
      ..tcod_version = bindings.TCOD_COMPILEDVERSION
      ..keep_aspect = viewport.keepAspect
      ..integer_scaling = viewport.integerScaling
      ..align_x = viewport.alignX
      ..align_y = viewport.alignY;
    pointer.ref.clear_color
      ..r = viewport.clearColor.r
      ..g = viewport.clearColor.g
      ..b = viewport.clearColor.b
      ..a = viewport.clearColor.a;
    return pointer;
  }

  ffi.Pointer<ffi.Pointer<ffi.Char>> _marshalArgv(
    List<String> argv,
    NativeAllocationScope scope,
  ) {
    if (argv.isEmpty) {
      return ffi.nullptr;
    }

    final nativeArgv = scope.allocateArray<ffi.Pointer<ffi.Char>>(argv.length);
    for (var index = 0; index < argv.length; index++) {
      nativeArgv[index] = scope.allocateUtf8(argv[index]);
    }
    return nativeArgv;
  }
}
