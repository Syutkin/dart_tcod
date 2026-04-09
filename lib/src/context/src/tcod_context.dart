import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../console/src/tcod_console.dart';
import '../../tileset/src/tcod_tileset.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_context_event.dart';
import 'tcod_context_event_queue.dart';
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
typedef PollNativeContextEventCallback = TcodContextEvent? Function();
typedef WaitForNativeContextEventCallback = TcodContextEvent Function();
typedef WaitForNativeContextEventWithTimeoutCallback =
    TcodContextEvent? Function(Duration timeout);

/// Safe owner for a native libtcod rendering context.
final class TcodContext extends OwnedNativeResource {
  TcodContext._(
    this.options,
    this._nativeContext,
    this._deleteNativeContext,
    this._presentNativeConsole,
    this._pollNativeEvent,
    this._waitForNativeEvent,
    this._waitForNativeEventWithTimeout,
  );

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
  final PollNativeContextEventCallback _pollNativeEvent;
  final WaitForNativeContextEventCallback _waitForNativeEvent;
  final WaitForNativeContextEventWithTimeoutCallback
  _waitForNativeEventWithTimeout;

  void present(TcodConsole console) {
    ensureNotDisposed('present');
    _presentNativeConsole(console);
  }

  TcodContextEvent? pollEvent() {
    ensureNotDisposed('pollEvent');
    return _pollNativeEvent();
  }

  TcodContextEvent waitForEvent() {
    ensureNotDisposed('waitForEvent');
    return _waitForNativeEvent();
  }

  TcodContextEvent? waitForEventWithTimeout(Duration timeout) {
    ensureNotDisposed('waitForEventWithTimeout');
    return _waitForNativeEventWithTimeout(timeout);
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
  PollNativeContextEventCallback pollNativeEvent = _noopPollNativeEvent,
  WaitForNativeContextEventCallback waitForNativeEvent =
      _unsupportedWaitForNativeEvent,
  WaitForNativeContextEventWithTimeoutCallback waitForNativeEventWithTimeout =
      _noopWaitForNativeEventWithTimeout,
  TcodTileset? tileset,
}) {
  return _createTcodContext(
    options: options,
    tileset: tileset,
    createNativeContext: createNativeContext,
    deleteNativeContext: deleteNativeContext,
    presentNativeConsole: presentNativeConsole,
    pollNativeEvent: pollNativeEvent,
    waitForNativeEvent: waitForNativeEvent,
    waitForNativeEventWithTimeout: waitForNativeEventWithTimeout,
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
  PollNativeContextEventCallback? pollNativeEvent,
  WaitForNativeContextEventCallback? waitForNativeEvent,
  WaitForNativeContextEventWithTimeoutCallback? waitForNativeEventWithTimeout,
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
  final pollEventCallback =
      pollNativeEvent ??
      () => pollContextEventFromNative(
        nativeCalls: eventNativeCalls!,
        context: nativeContext,
      );
  final waitForEventCallback =
      waitForNativeEvent ??
      () => waitForContextEventFromNative(
        nativeCalls: eventNativeCalls!,
        context: nativeContext,
      );
  final waitForEventWithTimeoutCallback =
      waitForNativeEventWithTimeout ??
      (timeout) => waitForContextEventWithTimeoutFromNative(
        nativeCalls: eventNativeCalls!,
        context: nativeContext,
        timeout: timeout,
      );
  return TcodContext._(
    options,
    nativeContext,
    deleteNativeContext,
    presentCallback,
    pollEventCallback,
    waitForEventCallback,
    waitForEventWithTimeoutCallback,
  );
}

ffi.Pointer<bindings.TCOD_Context> nativeContextHandleForContext(
  TcodContext context, {
  required String operation,
}) {
  context.ensureNotDisposed(operation);
  return context._nativeContext;
}

void _noopPresentNativeConsole(TcodConsole console) {}

TcodContextEvent? _noopPollNativeEvent() => null;

TcodContextEvent _unsupportedWaitForNativeEvent() {
  throw StateError('waitForEvent is not configured for this test context.');
}

TcodContextEvent? _noopWaitForNativeEventWithTimeout(Duration timeout) => null;

bindings.TCOD_renderer_t _mapRendererType(TcodRendererType renderer) {
  return switch (renderer) {
    TcodRendererType.glsl => bindings.TCOD_renderer_t.TCOD_RENDERER_GLSL,
    TcodRendererType.sdl2 => bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
    TcodRendererType.xterm => bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM,
  };
}
