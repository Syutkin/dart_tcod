import 'dart:async';
import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../console/src/tcod_console.dart';
import '../../tileset/src/tcod_tileset.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_context_event.dart';
import 'tcod_context_event_queue.dart';
import 'tcod_context_options.dart';
import 'tcod_renderer_type.dart';
import 'tcod_viewport_options.dart';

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
typedef PresentNativeConsoleCallback =
    void Function(TcodConsole console, {TcodViewportOptions? viewport});
typedef RecommendedNativeConsoleSizeCallback =
    ({int columns, int rows}) Function({required double magnification});
typedef GetNativeRendererTypeCallback = TcodRendererType Function();
typedef ScreenPixelToTileDoubleCallback =
    ({double x, double y}) Function({required double x, required double y});
typedef ScreenPixelToTileIntCallback =
    ({int x, int y}) Function({required int x, required int y});
typedef SaveNativeScreenshotCallback = void Function(String? path);
typedef ChangeNativeTilesetCallback =
    void Function(ffi.Pointer<bindings.TCOD_Tileset> nativeTileset);
typedef PollNativeContextEventCallback = TcodContextEvent? Function();
typedef WaitForNativeContextEventCallback =
    TcodContextEvent? Function({Duration? timeout});
typedef GetNativeWindowFlagCallback = bool Function();
typedef SetNativeWindowFlagCallback = void Function(bool enabled);

/// Safe owner for a native libtcod rendering context.
final class TcodContext extends OwnedNativeResource {
  TcodContext._(
    this.options,
    this._nativeContext,
    this._deleteNativeContext,
    this._presentNativeConsole,
    this._recommendedNativeConsoleSize,
    this._getNativeRendererType,
    this._screenPixelToTileDouble,
    this._screenPixelToTileInt,
    this._saveNativeScreenshot,
    this._changeNativeTileset,
    this._pollNativeEvent,
    this._waitForNativeEvent,
    this._getNativeFullscreen,
    this._setNativeFullscreen,
    this._getNativeResizable,
    this._setNativeResizable,
  );

  /// Create a new rendering context with the given [options].
  factory TcodContext.create({
    required TcodContextOptions options,
    TcodTileset? tileset,
  }) {
    final nativeCalls = TcodContextNativeCalls.forDefaultRuntime();
    final eventNativeCalls = TcodContextEventNativeCalls.forDefaultRuntime();
    return _createTcodContext(
      nativeCalls: nativeCalls,
      eventNativeCalls: eventNativeCalls,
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
  final RecommendedNativeConsoleSizeCallback _recommendedNativeConsoleSize;
  final GetNativeRendererTypeCallback _getNativeRendererType;
  final ScreenPixelToTileDoubleCallback _screenPixelToTileDouble;
  final ScreenPixelToTileIntCallback _screenPixelToTileInt;
  final SaveNativeScreenshotCallback _saveNativeScreenshot;
  final ChangeNativeTilesetCallback _changeNativeTileset;
  final PollNativeContextEventCallback _pollNativeEvent;
  final WaitForNativeContextEventCallback _waitForNativeEvent;
  final GetNativeWindowFlagCallback _getNativeFullscreen;
  final SetNativeWindowFlagCallback _setNativeFullscreen;
  final GetNativeWindowFlagCallback _getNativeResizable;
  final SetNativeWindowFlagCallback _setNativeResizable;

  /// Present [console] to the screen using this rendering context.
  void present(TcodConsole console, {TcodViewportOptions? viewport}) {
    ensureNotDisposed('present');
    _presentNativeConsole(console, viewport: viewport);
  }

  /// Return the recommended console size for the current context window.
  ({int columns, int rows}) recommendedConsoleSize({
    double magnification = 1.0,
  }) {
    ensureNotDisposed('recommendedConsoleSize');
    if (magnification <= 0 || !magnification.isFinite) {
      throw RangeError.value(
        magnification,
        'magnification',
        'Must be positive and finite.',
      );
    }
    return _recommendedNativeConsoleSize(magnification: magnification);
  }

  /// Return the renderer type currently used by this context.
  TcodRendererType get rendererType {
    ensureNotDisposed('rendererType');
    return _getNativeRendererType();
  }

  /// Convert screen pixel coordinates to fractional tile coordinates.
  ({double x, double y}) screenPixelToTileDouble(double x, double y) {
    ensureNotDisposed('screenPixelToTileDouble');
    _requireFiniteCoordinate(x, 'x');
    _requireFiniteCoordinate(y, 'y');
    return _screenPixelToTileDouble(x: x, y: y);
  }

  /// Convert screen pixel coordinates to integer tile coordinates.
  ({int x, int y}) screenPixelToTileInt(int x, int y) {
    ensureNotDisposed('screenPixelToTileInt');
    return _screenPixelToTileInt(x: x, y: y);
  }

  /// Save the last presented console to a PNG screenshot.
  ///
  /// Passing `null` lets libtcod choose its default screenshot path.
  void saveScreenshot([String? path]) {
    ensureNotDisposed('saveScreenshot');
    _saveNativeScreenshot(path);
  }

  /// Change the active tileset for this context.
  void changeTileset(TcodTileset tileset) {
    ensureNotDisposed('changeTileset');
    final nativeTileset = nativeTilesetHandleForContext(
      tileset,
      operation: 'changeTileset',
    );
    _changeNativeTileset(nativeTileset);
  }

  /// Poll the event queue and return the next context event, if any.
  TcodContextEvent? pollEvent() {
    ensureNotDisposed('pollEvent');
    return _pollNativeEvent();
  }

  /// Wait for the next context event, returning `null` if [timeout] expires.
  TcodContextEvent? waitForEvent({Duration? timeout}) {
    ensureNotDisposed('waitForEvent');
    return _waitForNativeEvent(timeout: timeout);
  }

  /// Return a live stream of context events.
  ///
  /// This is a convenience wrapper over [waitForEvent]. The stream waits for
  /// events using [pollInterval] as its timeout, emits non-null events, and
  /// keeps waiting across timeout ticks. Prefer a positive [pollInterval] to
  /// avoid tight polling loops.
  Stream<TcodContextEvent> events({
    Duration pollInterval = const Duration(milliseconds: 16),
  }) {
    ensureNotDisposed('events');
    if (pollInterval.isNegative) {
      throw RangeError.range(
        pollInterval.inMicroseconds,
        0,
        null,
        'pollInterval',
        'Must not be negative.',
      );
    }
    return _contextEventStream(pollInterval: pollInterval);
  }

  Stream<TcodContextEvent> _contextEventStream({
    required Duration pollInterval,
  }) async* {
    while (true) {
      final event = waitForEvent(timeout: pollInterval);
      if (event == null) {
        await Future<void>.delayed(Duration.zero);
        continue;
      }
      yield event;
    }
  }

  /// Return `true` if this context's SDL window is currently fullscreen.
  bool get isFullscreen {
    ensureNotDisposed('isFullscreen');
    return _getNativeFullscreen();
  }

  /// Set this context's SDL window fullscreen state.
  void setFullscreen(bool fullscreen) {
    ensureNotDisposed('setFullscreen');
    _setNativeFullscreen(fullscreen);
  }

  /// Return `true` if this context's SDL window is currently resizable.
  bool get isResizable {
    ensureNotDisposed('isResizable');
    return _getNativeResizable();
  }

  /// Set whether this context's SDL window can be resized.
  void setResizable(bool resizable) {
    ensureNotDisposed('setResizable');
    _setNativeResizable(resizable);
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
  RecommendedNativeConsoleSizeCallback recommendedNativeConsoleSize =
      _unsupportedRecommendedNativeConsoleSize,
  GetNativeRendererTypeCallback getNativeRendererType =
      _unsupportedGetNativeRendererType,
  ScreenPixelToTileDoubleCallback screenPixelToTileDouble =
      _unsupportedScreenPixelToTileDouble,
  ScreenPixelToTileIntCallback screenPixelToTileInt =
      _unsupportedScreenPixelToTileInt,
  SaveNativeScreenshotCallback saveNativeScreenshot =
      _unsupportedSaveNativeScreenshot,
  ChangeNativeTilesetCallback changeNativeTileset =
      _unsupportedChangeNativeTileset,
  PollNativeContextEventCallback pollNativeEvent = _noopPollNativeEvent,
  WaitForNativeContextEventCallback waitForNativeEvent =
      _unsupportedWaitForNativeEvent,
  GetNativeWindowFlagCallback getNativeFullscreen =
      _unsupportedGetNativeFullscreen,
  SetNativeWindowFlagCallback setNativeFullscreen =
      _unsupportedSetNativeFullscreen,
  GetNativeWindowFlagCallback getNativeResizable =
      _unsupportedGetNativeResizable,
  SetNativeWindowFlagCallback setNativeResizable =
      _unsupportedSetNativeResizable,
  TcodTileset? tileset,
}) {
  return _createTcodContext(
    options: options,
    tileset: tileset,
    createNativeContext: createNativeContext,
    deleteNativeContext: deleteNativeContext,
    presentNativeConsole: presentNativeConsole,
    recommendedNativeConsoleSize: recommendedNativeConsoleSize,
    getNativeRendererType: getNativeRendererType,
    screenPixelToTileDouble: screenPixelToTileDouble,
    screenPixelToTileInt: screenPixelToTileInt,
    saveNativeScreenshot: saveNativeScreenshot,
    changeNativeTileset: changeNativeTileset,
    pollNativeEvent: pollNativeEvent,
    waitForNativeEvent: waitForNativeEvent,
    getNativeFullscreen: getNativeFullscreen,
    setNativeFullscreen: setNativeFullscreen,
    getNativeResizable: getNativeResizable,
    setNativeResizable: setNativeResizable,
  );
}

TcodContext _createTcodContext({
  TcodContextNativeCalls? nativeCalls,
  TcodContextEventNativeCalls? eventNativeCalls,
  required TcodContextOptions options,
  TcodTileset? tileset,
  required CreateNativeContextCallback createNativeContext,
  required DeleteNativeContextCallback deleteNativeContext,
  PresentNativeConsoleCallback? presentNativeConsole,
  RecommendedNativeConsoleSizeCallback? recommendedNativeConsoleSize,
  GetNativeRendererTypeCallback? getNativeRendererType,
  ScreenPixelToTileDoubleCallback? screenPixelToTileDouble,
  ScreenPixelToTileIntCallback? screenPixelToTileInt,
  SaveNativeScreenshotCallback? saveNativeScreenshot,
  ChangeNativeTilesetCallback? changeNativeTileset,
  PollNativeContextEventCallback? pollNativeEvent,
  WaitForNativeContextEventCallback? waitForNativeEvent,
  GetNativeWindowFlagCallback? getNativeFullscreen,
  SetNativeWindowFlagCallback? setNativeFullscreen,
  GetNativeWindowFlagCallback? getNativeResizable,
  SetNativeWindowFlagCallback? setNativeResizable,
}) {
  final windowPosition = options.windowPosition;
  final pixelSize = options.pixelSize;
  final nativeContext = createNativeContext(
    columns: options.columns,
    rows: options.rows,
    rendererType: _mapRendererType(options.renderer),
    vsync: options.vsync,
    sdlWindowFlags: _sdlWindowFlagsForOptions(options),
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
      (console, {TcodViewportOptions? viewport}) => nativeCalls!.present(
        context: nativeContext,
        console: nativeConsoleHandleForContext(console, operation: 'present'),
        viewport: viewport,
      );
  final recommendedConsoleSizeCallback =
      recommendedNativeConsoleSize ??
      ({required double magnification}) => nativeCalls!.recommendedConsoleSize(
        context: nativeContext,
        magnification: magnification,
      );
  final rendererTypeCallback =
      getNativeRendererType ??
      () => _mapNativeRendererType(nativeCalls!.rendererType(nativeContext));
  final screenPixelToTileDoubleCallback =
      screenPixelToTileDouble ??
      ({required double x, required double y}) => nativeCalls!
          .screenPixelToTileDouble(context: nativeContext, x: x, y: y);
  final screenPixelToTileIntCallback =
      screenPixelToTileInt ??
      ({required int x, required int y}) =>
          nativeCalls!.screenPixelToTileInt(context: nativeContext, x: x, y: y);
  final saveScreenshotCallback =
      saveNativeScreenshot ??
      (path) => nativeCalls!.saveScreenshot(context: nativeContext, path: path);
  final changeTilesetCallback =
      changeNativeTileset ??
      (nativeTileset) => nativeCalls!.changeTileset(
        context: nativeContext,
        tileset: nativeTileset,
      );
  final pollEventCallback =
      pollNativeEvent ??
      () => pollContextEventFromNative(
        nativeCalls: eventNativeCalls!,
        context: nativeContext,
      );
  final waitForEventCallback =
      waitForNativeEvent ??
      ({Duration? timeout}) => waitForContextEventFromNative(
        nativeCalls: eventNativeCalls!,
        context: nativeContext,
        timeout: timeout,
      );
  final getFullscreenCallback =
      getNativeFullscreen ??
      () => nativeCalls!.isWindowFullscreen(nativeContext);
  final setFullscreenCallback =
      setNativeFullscreen ??
      (fullscreen) => nativeCalls!.setWindowFullscreen(
        context: nativeContext,
        fullscreen: fullscreen,
      );
  final getResizableCallback =
      getNativeResizable ?? () => nativeCalls!.isWindowResizable(nativeContext);
  final setResizableCallback =
      setNativeResizable ??
      (resizable) => nativeCalls!.setWindowResizable(
        context: nativeContext,
        resizable: resizable,
      );
  final context = TcodContext._(
    options,
    nativeContext,
    deleteNativeContext,
    presentCallback,
    recommendedConsoleSizeCallback,
    rendererTypeCallback,
    screenPixelToTileDoubleCallback,
    screenPixelToTileIntCallback,
    saveScreenshotCallback,
    changeTilesetCallback,
    pollEventCallback,
    waitForEventCallback,
    getFullscreenCallback,
    setFullscreenCallback,
    getResizableCallback,
    setResizableCallback,
  );
  context.registerNativeFinalizer(nativeContext, deleteNativeContext);
  return context;
}

ffi.Pointer<bindings.TCOD_Context> nativeContextHandleForContext(
  TcodContext context, {
  required String operation,
}) {
  context.ensureNotDisposed(operation);
  return context._nativeContext;
}

void _noopPresentNativeConsole(
  TcodConsole console, {
  TcodViewportOptions? viewport,
}) {}

({int columns, int rows}) _unsupportedRecommendedNativeConsoleSize({
  required double magnification,
}) {
  throw StateError(
    'recommendedConsoleSize is not configured for this test context.',
  );
}

TcodRendererType _unsupportedGetNativeRendererType() {
  throw StateError('rendererType is not configured for this test context.');
}

({double x, double y}) _unsupportedScreenPixelToTileDouble({
  required double x,
  required double y,
}) {
  throw StateError(
    'screenPixelToTileDouble is not configured for this test context.',
  );
}

({int x, int y}) _unsupportedScreenPixelToTileInt({
  required int x,
  required int y,
}) {
  throw StateError(
    'screenPixelToTileInt is not configured for this test context.',
  );
}

void _unsupportedSaveNativeScreenshot(String? path) {
  throw StateError('saveScreenshot is not configured for this test context.');
}

void _unsupportedChangeNativeTileset(
  ffi.Pointer<bindings.TCOD_Tileset> nativeTileset,
) {
  throw StateError('changeTileset is not configured for this test context.');
}

TcodContextEvent? _noopPollNativeEvent() => null;

TcodContextEvent? _unsupportedWaitForNativeEvent({Duration? timeout}) {
  throw StateError('waitForEvent is not configured for this test context.');
}

bool _unsupportedGetNativeFullscreen() {
  throw StateError('isFullscreen is not configured for this test context.');
}

void _unsupportedSetNativeFullscreen(bool fullscreen) {
  throw StateError('setFullscreen is not configured for this test context.');
}

bool _unsupportedGetNativeResizable() {
  throw StateError('isResizable is not configured for this test context.');
}

void _unsupportedSetNativeResizable(bool resizable) {
  throw StateError('setResizable is not configured for this test context.');
}

bindings.TCOD_renderer_t _mapRendererType(TcodRendererType renderer) {
  return switch (renderer) {
    TcodRendererType.glsl => bindings.TCOD_renderer_t.TCOD_RENDERER_GLSL,
    // Despite the name this renderer uses SDL3
    TcodRendererType.sdl => bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
    TcodRendererType.xterm => bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM,
  };
}

TcodRendererType _mapNativeRendererType(bindings.TCOD_renderer_t renderer) {
  return switch (renderer) {
    bindings.TCOD_renderer_t.TCOD_RENDERER_GLSL ||
    bindings.TCOD_renderer_t.TCOD_RENDERER_OPENGL2 => TcodRendererType.glsl,
    bindings.TCOD_renderer_t.TCOD_RENDERER_SDL ||
    bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2 => TcodRendererType.sdl,
    bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM => TcodRendererType.xterm,
    bindings.TCOD_renderer_t.TCOD_RENDERER_OPENGL ||
    bindings.TCOD_renderer_t.TCOD_NB_RENDERERS => throw ArgumentError.value(
      renderer,
      'renderer',
      'is not supported by TcodRendererType',
    ),
  };
}

void _requireFiniteCoordinate(double value, String name) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be finite');
  }
}

int _sdlWindowFlagsForOptions(TcodContextOptions options) {
  var flags = 0;
  if (options.resizable || options.fullscreen) {
    flags |= bindings.SDL_WINDOW_RESIZABLE;
  }
  if (options.fullscreen) {
    flags |= bindings.SDL_WINDOW_FULLSCREEN;
  }
  return flags;
}
