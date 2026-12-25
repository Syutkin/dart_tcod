import 'dart:async';
import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../console/src/tcod_console.dart';
import '../../runtime/src/tcod_library.dart';
import '../../tileset/src/tcod_tileset.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_context_event.dart';
import 'tcod_context_event_queue.dart';
import 'tcod_context_input.dart';
import 'tcod_context_options.dart';
import 'tcod_renderer_type.dart';
import 'tcod_viewport_options.dart';

part 'tcod_sdl_texture.dart';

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
typedef GetNativeSdlRendererCallback =
    ffi.Pointer<bindings.SDL_Renderer> Function();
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
typedef ReadNativeKeyboardStateCallback = TcodKeyboardState Function();
typedef ReadNativeModifierStateCallback = TcodModifierState Function();
typedef ReadNativeMouseStateCallback =
    ({double x, double y, int state, int timestampNs}) Function();
typedef GetNativeWindowFlagCallback = bool Function();
typedef SetNativeWindowFlagCallback = void Function(bool enabled);
typedef GetNativeWindowFlagsCallback = int Function();
typedef NativeWindowActionCallback = void Function();

/// Safe owner for a native libtcod rendering context.
final class TcodContext extends OwnedNativeResource {
  TcodContext._(
    this.options,
    this._nativeContext,
    this._deleteNativeContext,
    this._presentNativeConsole,
    this._recommendedNativeConsoleSize,
    this._getNativeRendererType,
    this._getNativeSdlRenderer,
    this._screenPixelToTileDouble,
    this._screenPixelToTileInt,
    this._saveNativeScreenshot,
    this._changeNativeTileset,
    this._pollNativeEvent,
    this._waitForNativeEvent,
    this._readNativeKeyboardState,
    this._readNativeModifierState,
    this._readNativeMouseState,
    this._getNativeFullscreen,
    this._setNativeFullscreen,
    this._getNativeResizable,
    this._setNativeResizable,
    this._getNativeWindowFlags,
    this._setNativeBorderless,
    this._setNativeInputGrabbed,
    this._showNativeWindow,
    this._hideNativeWindow,
    this._maximizeNativeWindow,
    this._minimizeNativeWindow,
    this._restoreNativeWindow,
  );

  /// Create a new rendering context with the given [options].
  factory TcodContext.create({
    required TcodContextOptions options,
    TcodTileset? tileset,
  }) {
    final nativeCalls = TcodContextNativeCalls.forDefaultRuntime();
    final eventNativeCalls = TcodContextEventNativeCalls.forDefaultRuntime();
    final inputNativeCalls = TcodContextInputNativeCalls.forDefaultRuntime();
    return _createTcodContext(
      nativeCalls: nativeCalls,
      eventNativeCalls: eventNativeCalls,
      inputNativeCalls: inputNativeCalls,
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
  final _atlases = <SdlAtlasNative>{};
  ffi.Pointer<bindings.TCOD_Context> _nativeContext;
  final DeleteNativeContextCallback _deleteNativeContext;
  final PresentNativeConsoleCallback _presentNativeConsole;
  final RecommendedNativeConsoleSizeCallback _recommendedNativeConsoleSize;
  final GetNativeRendererTypeCallback _getNativeRendererType;
  final GetNativeSdlRendererCallback _getNativeSdlRenderer;
  final ScreenPixelToTileDoubleCallback _screenPixelToTileDouble;
  final ScreenPixelToTileIntCallback _screenPixelToTileInt;
  final SaveNativeScreenshotCallback _saveNativeScreenshot;
  final ChangeNativeTilesetCallback _changeNativeTileset;
  final PollNativeContextEventCallback _pollNativeEvent;
  final WaitForNativeContextEventCallback _waitForNativeEvent;
  final ReadNativeKeyboardStateCallback _readNativeKeyboardState;
  final ReadNativeModifierStateCallback _readNativeModifierState;
  final ReadNativeMouseStateCallback _readNativeMouseState;
  final GetNativeWindowFlagCallback _getNativeFullscreen;
  final SetNativeWindowFlagCallback _setNativeFullscreen;
  final GetNativeWindowFlagCallback _getNativeResizable;
  final SetNativeWindowFlagCallback _setNativeResizable;
  final GetNativeWindowFlagsCallback _getNativeWindowFlags;
  final SetNativeWindowFlagCallback _setNativeBorderless;
  final SetNativeWindowFlagCallback _setNativeInputGrabbed;
  final NativeWindowActionCallback _showNativeWindow;
  final NativeWindowActionCallback _hideNativeWindow;
  final NativeWindowActionCallback _maximizeNativeWindow;
  final NativeWindowActionCallback _minimizeNativeWindow;
  final NativeWindowActionCallback _restoreNativeWindow;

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

  /// The context's borrowed SDL renderer, or `null` if it has no SDL renderer.
  ///
  /// Throws a [TcodDisposedException] after this context has been disposed.
  TcodSdlRenderer? get sdlRenderer {
    ensureNotDisposed('sdlRenderer');
    final renderer = _getNativeSdlRenderer();
    return renderer == ffi.nullptr ? null : TcodSdlRenderer._(this, renderer);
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

  /// Return a snapshot of the currently pressed keyboard scancodes.
  TcodKeyboardState keyboardState() {
    ensureNotDisposed('keyboardState');
    return _readNativeKeyboardState();
  }

  /// Return a snapshot of the current keyboard modifier state.
  TcodModifierState modifierState() {
    ensureNotDisposed('modifierState');
    return _readNativeModifierState();
  }

  /// Return a snapshot of the current mouse state in tile coordinates.
  TcodMouseState mouseState() {
    ensureNotDisposed('mouseState');
    final raw = _readNativeMouseState();
    final position = screenPixelToTileDouble(raw.x, raw.y);
    return TcodMouseState(
      timestamp: Duration(microseconds: raw.timestampNs ~/ 1000),
      timestampNs: raw.timestampNs,
      x: position.x,
      y: position.y,
      state: raw.state,
    );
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

  /// Return `true` if this context's SDL window uses high pixel density.
  bool get isHighPixelDensity {
    ensureNotDisposed('isHighPixelDensity');
    return _hasNativeWindowFlag(_sdlWindowHighPixelDensity);
  }

  /// Return `true` if this context's SDL window is borderless.
  bool get isBorderless {
    ensureNotDisposed('isBorderless');
    return _hasNativeWindowFlag(_sdlWindowBorderless);
  }

  /// Set whether this context's SDL window is borderless.
  void setBorderless(bool borderless) {
    ensureNotDisposed('setBorderless');
    _setNativeBorderless(borderless);
  }

  /// Return `true` if this context's SDL window is hidden.
  bool get isHidden {
    ensureNotDisposed('isHidden');
    return _hasNativeWindowFlag(_sdlWindowHidden);
  }

  /// Show this context's SDL window.
  void show() {
    ensureNotDisposed('show');
    _showNativeWindow();
  }

  /// Hide this context's SDL window.
  void hide() {
    ensureNotDisposed('hide');
    _hideNativeWindow();
  }

  /// Return `true` if this context's SDL window has input grabbed.
  bool get isInputGrabbed {
    ensureNotDisposed('isInputGrabbed');
    return _hasNativeWindowFlag(_sdlWindowInputGrabbed);
  }

  /// Set whether this context's SDL window grabs input.
  void setInputGrabbed(bool inputGrabbed) {
    ensureNotDisposed('setInputGrabbed');
    _setNativeInputGrabbed(inputGrabbed);
  }

  /// Return `true` if this context's SDL window is maximized.
  bool get isMaximized {
    ensureNotDisposed('isMaximized');
    return _hasNativeWindowFlag(_sdlWindowMaximized);
  }

  /// Maximize this context's SDL window.
  void maximize() {
    ensureNotDisposed('maximize');
    _maximizeNativeWindow();
  }

  /// Return `true` if this context's SDL window is minimized.
  bool get isMinimized {
    ensureNotDisposed('isMinimized');
    return _hasNativeWindowFlag(_sdlWindowMinimized);
  }

  /// Minimize this context's SDL window.
  void minimize() {
    ensureNotDisposed('minimize');
    _minimizeNativeWindow();
  }

  /// Restore this context's SDL window from minimized or maximized state.
  void restore() {
    ensureNotDisposed('restore');
    _restoreNativeWindow();
  }

  bool _hasNativeWindowFlag(int flag) => _getNativeWindowFlags() & flag != 0;

  @override
  void disposeResource() {
    final nativeContext = _nativeContext;
    _nativeContext = ffi.nullptr;
    _disposeAtlases(_atlases);
    _deleteNativeContext(nativeContext);
  }
}

/// A borrowed SDL renderer owned by a [TcodContext].
final class TcodSdlRenderer {
  TcodSdlRenderer._(this._context, this._renderer);

  final TcodContext _context;
  final ffi.Pointer<bindings.SDL_Renderer> _renderer;

  /// The native SDL renderer address for interoperability with SDL.
  ///
  /// Use the address only while the owning context is alive and has not been
  /// disposed. The context is responsible for destroying the renderer.
  /// Accessing this getter after the context was disposed throws a
  /// [TcodDisposedException].
  int get address {
    _context.ensureNotDisposed('sdlRenderer.address');
    return _renderer.address;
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
  GetNativeSdlRendererCallback getNativeSdlRenderer = _noNativeSdlRenderer,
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
  ReadNativeKeyboardStateCallback readNativeKeyboardState =
      _unsupportedReadNativeKeyboardState,
  ReadNativeModifierStateCallback readNativeModifierState =
      _unsupportedReadNativeModifierState,
  ReadNativeMouseStateCallback readNativeMouseState =
      _unsupportedReadNativeMouseState,
  GetNativeWindowFlagCallback getNativeFullscreen =
      _unsupportedGetNativeFullscreen,
  SetNativeWindowFlagCallback setNativeFullscreen =
      _unsupportedSetNativeFullscreen,
  GetNativeWindowFlagCallback getNativeResizable =
      _unsupportedGetNativeResizable,
  SetNativeWindowFlagCallback setNativeResizable =
      _unsupportedSetNativeResizable,
  GetNativeWindowFlagsCallback getNativeWindowFlags =
      _unsupportedGetNativeWindowFlags,
  SetNativeWindowFlagCallback setNativeBorderless =
      _unsupportedSetNativeBorderless,
  SetNativeWindowFlagCallback setNativeInputGrabbed =
      _unsupportedSetNativeInputGrabbed,
  NativeWindowActionCallback showNativeWindow = _unsupportedShowNativeWindow,
  NativeWindowActionCallback hideNativeWindow = _unsupportedHideNativeWindow,
  NativeWindowActionCallback maximizeNativeWindow =
      _unsupportedMaximizeNativeWindow,
  NativeWindowActionCallback minimizeNativeWindow =
      _unsupportedMinimizeNativeWindow,
  NativeWindowActionCallback restoreNativeWindow =
      _unsupportedRestoreNativeWindow,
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
    getNativeSdlRenderer: getNativeSdlRenderer,
    screenPixelToTileDouble: screenPixelToTileDouble,
    screenPixelToTileInt: screenPixelToTileInt,
    saveNativeScreenshot: saveNativeScreenshot,
    changeNativeTileset: changeNativeTileset,
    pollNativeEvent: pollNativeEvent,
    waitForNativeEvent: waitForNativeEvent,
    readNativeKeyboardState: readNativeKeyboardState,
    readNativeModifierState: readNativeModifierState,
    readNativeMouseState: readNativeMouseState,
    getNativeFullscreen: getNativeFullscreen,
    setNativeFullscreen: setNativeFullscreen,
    getNativeResizable: getNativeResizable,
    setNativeResizable: setNativeResizable,
    getNativeWindowFlags: getNativeWindowFlags,
    setNativeBorderless: setNativeBorderless,
    setNativeInputGrabbed: setNativeInputGrabbed,
    showNativeWindow: showNativeWindow,
    hideNativeWindow: hideNativeWindow,
    maximizeNativeWindow: maximizeNativeWindow,
    minimizeNativeWindow: minimizeNativeWindow,
    restoreNativeWindow: restoreNativeWindow,
  );
}

TcodContext _createTcodContext({
  TcodContextNativeCalls? nativeCalls,
  TcodContextEventNativeCalls? eventNativeCalls,
  TcodContextInputNativeCalls? inputNativeCalls,
  required TcodContextOptions options,
  TcodTileset? tileset,
  required CreateNativeContextCallback createNativeContext,
  required DeleteNativeContextCallback deleteNativeContext,
  PresentNativeConsoleCallback? presentNativeConsole,
  RecommendedNativeConsoleSizeCallback? recommendedNativeConsoleSize,
  GetNativeRendererTypeCallback? getNativeRendererType,
  GetNativeSdlRendererCallback? getNativeSdlRenderer,
  ScreenPixelToTileDoubleCallback? screenPixelToTileDouble,
  ScreenPixelToTileIntCallback? screenPixelToTileInt,
  SaveNativeScreenshotCallback? saveNativeScreenshot,
  ChangeNativeTilesetCallback? changeNativeTileset,
  PollNativeContextEventCallback? pollNativeEvent,
  WaitForNativeContextEventCallback? waitForNativeEvent,
  ReadNativeKeyboardStateCallback? readNativeKeyboardState,
  ReadNativeModifierStateCallback? readNativeModifierState,
  ReadNativeMouseStateCallback? readNativeMouseState,
  GetNativeWindowFlagCallback? getNativeFullscreen,
  SetNativeWindowFlagCallback? setNativeFullscreen,
  GetNativeWindowFlagCallback? getNativeResizable,
  SetNativeWindowFlagCallback? setNativeResizable,
  GetNativeWindowFlagsCallback? getNativeWindowFlags,
  SetNativeWindowFlagCallback? setNativeBorderless,
  SetNativeWindowFlagCallback? setNativeInputGrabbed,
  NativeWindowActionCallback? showNativeWindow,
  NativeWindowActionCallback? hideNativeWindow,
  NativeWindowActionCallback? maximizeNativeWindow,
  NativeWindowActionCallback? minimizeNativeWindow,
  NativeWindowActionCallback? restoreNativeWindow,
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
  final sdlRendererCallback =
      getNativeSdlRenderer ?? () => nativeCalls!.sdlRenderer(nativeContext);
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
  final readKeyboardStateCallback =
      readNativeKeyboardState ?? () => inputNativeCalls!.keyboardState();
  final readModifierStateCallback =
      readNativeModifierState ?? () => inputNativeCalls!.modifierState();
  final readMouseStateCallback =
      readNativeMouseState ?? () => inputNativeCalls!.mouseState();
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
  final getWindowFlagsCallback =
      getNativeWindowFlags ?? () => nativeCalls!.windowFlags(nativeContext);
  final setBorderlessCallback =
      setNativeBorderless ??
      (borderless) => nativeCalls!.setWindowBorderless(
        context: nativeContext,
        borderless: borderless,
      );
  final setInputGrabbedCallback =
      setNativeInputGrabbed ??
      (inputGrabbed) => nativeCalls!.setWindowInputGrabbed(
        context: nativeContext,
        inputGrabbed: inputGrabbed,
      );
  final showWindowCallback =
      showNativeWindow ?? () => nativeCalls!.showWindow(nativeContext);
  final hideWindowCallback =
      hideNativeWindow ?? () => nativeCalls!.hideWindow(nativeContext);
  final maximizeWindowCallback =
      maximizeNativeWindow ?? () => nativeCalls!.maximizeWindow(nativeContext);
  final minimizeWindowCallback =
      minimizeNativeWindow ?? () => nativeCalls!.minimizeWindow(nativeContext);
  final restoreWindowCallback =
      restoreNativeWindow ?? () => nativeCalls!.restoreWindow(nativeContext);
  final context = TcodContext._(
    options,
    nativeContext,
    deleteNativeContext,
    presentCallback,
    recommendedConsoleSizeCallback,
    rendererTypeCallback,
    sdlRendererCallback,
    screenPixelToTileDoubleCallback,
    screenPixelToTileIntCallback,
    saveScreenshotCallback,
    changeTilesetCallback,
    pollEventCallback,
    waitForEventCallback,
    readKeyboardStateCallback,
    readModifierStateCallback,
    readMouseStateCallback,
    getFullscreenCallback,
    setFullscreenCallback,
    getResizableCallback,
    setResizableCallback,
    getWindowFlagsCallback,
    setBorderlessCallback,
    setInputGrabbedCallback,
    showWindowCallback,
    hideWindowCallback,
    maximizeWindowCallback,
    minimizeWindowCallback,
    restoreWindowCallback,
  );
  final atlases = context._atlases;
  context.registerNativeFinalizer(nativeContext, (pointer) {
    _disposeAtlases(atlases);
    deleteNativeContext(pointer);
  });
  return context;
}

ffi.Pointer<bindings.TCOD_Context> nativeContextHandleForContext(
  TcodContext context, {
  required String operation,
}) {
  context.ensureNotDisposed(operation);
  return context._nativeContext;
}

ffi.Pointer<bindings.SDL_Renderer> _noNativeSdlRenderer() => ffi.nullptr;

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

TcodKeyboardState _unsupportedReadNativeKeyboardState() {
  throw StateError('keyboardState is not configured for this test context.');
}

TcodModifierState _unsupportedReadNativeModifierState() {
  throw StateError('modifierState is not configured for this test context.');
}

({double x, double y, int state, int timestampNs})
_unsupportedReadNativeMouseState() {
  throw StateError('mouseState is not configured for this test context.');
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

int _unsupportedGetNativeWindowFlags() {
  throw StateError('window flags are not configured for this test context.');
}

void _unsupportedSetNativeBorderless(bool borderless) {
  throw StateError('setBorderless is not configured for this test context.');
}

void _unsupportedSetNativeInputGrabbed(bool inputGrabbed) {
  throw StateError('setInputGrabbed is not configured for this test context.');
}

void _unsupportedShowNativeWindow() {
  throw StateError('show is not configured for this test context.');
}

void _unsupportedHideNativeWindow() {
  throw StateError('hide is not configured for this test context.');
}

void _unsupportedMaximizeNativeWindow() {
  throw StateError('maximize is not configured for this test context.');
}

void _unsupportedMinimizeNativeWindow() {
  throw StateError('minimize is not configured for this test context.');
}

void _unsupportedRestoreNativeWindow() {
  throw StateError('restore is not configured for this test context.');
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

const int _sdlWindowHidden = 0x0000000000000008;
const int _sdlWindowBorderless = 0x0000000000000010;
const int _sdlWindowMinimized = 0x0000000000000040;
const int _sdlWindowMaximized = 0x0000000000000080;
const int _sdlWindowInputGrabbed = 0x0000000000000100;
const int _sdlWindowHighPixelDensity = 0x0000000000002000;

int _sdlWindowFlagsForOptions(TcodContextOptions options) {
  var flags = 0;
  if (options.resizable || options.fullscreen) {
    flags |= bindings.SDL_WINDOW_RESIZABLE;
  }
  if (options.fullscreen) {
    flags |= bindings.SDL_WINDOW_FULLSCREEN;
  }
  if (options.highPixelDensity) {
    flags |= _sdlWindowHighPixelDensity;
  }
  if (options.borderless) {
    flags |= _sdlWindowBorderless;
  }
  if (options.hidden) {
    flags |= _sdlWindowHidden;
  }
  if (options.inputGrabbed) {
    flags |= _sdlWindowInputGrabbed;
  }
  if (options.maximized) {
    flags |= _sdlWindowMaximized;
  }
  if (options.minimized) {
    flags |= _sdlWindowMinimized;
  }
  return flags;
}
