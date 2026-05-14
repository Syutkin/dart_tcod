import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/context/src/tcod_context.dart'
    as internal_context;
import 'package:dart_tcod/src/context/src/tcod_context_event_queue.dart'
    as internal_event_queue;
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _tilesetColumns = 16;
const _tilesetRows = 16;
const _consoleColumns = 4;
const _consoleRows = 4;
const _windowTitle = 'dart_tcod event smoke';
const _eventTimeout = Duration(milliseconds: 100);

typedef _SdlPushEventNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlPushEvent = bool Function(ffi.Pointer<bindings.SDL_Event>);
typedef _SdlGetWindowIdNative =
    ffi.UnsignedInt Function(ffi.Pointer<bindings.SDL_Window>);
typedef _SdlGetWindowId = int Function(ffi.Pointer<bindings.SDL_Window>);

void main() {
  group(
    'native context event loop smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(() {
        internal_event_queue.debugResetContextEventLogCallbackForTest();
        internal_runtime.debugResetDefaultTcodRuntimeForTest();
      });

      test('polls then waits for injected keyboard mouse and quit events', () {
        final environment = resolveSmokeEnvironment();
        final dynamicLibrary = ffi.DynamicLibrary.open(
          environment.host.packagedLibraryPath,
        );
        final sdlLibrary = _openSdlLibrary(environment.host);
        final pushEvent = sdlLibrary
            .lookup<ffi.NativeFunction<_SdlPushEventNative>>('SDL_PushEvent')
            .asFunction<_SdlPushEvent>();
        final getWindowId = sdlLibrary
            .lookup<ffi.NativeFunction<_SdlGetWindowIdNative>>(
              'SDL_GetWindowID',
            )
            .asFunction<_SdlGetWindowId>();

        internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
          () => internal_runtime.TcodLibrary.load(
            libraryPath: environment.host.packagedLibraryPath,
          ),
        );
        internal_event_queue.debugSetContextEventLogCallbackForTest((_) {});

        TcodTileset? tileset;
        TcodConsole? console;
        TcodContext? context;

        try {
          tileset = TcodTileset.loadTilesheet(
            path: environment.tilesetPath,
            columns: _tilesetColumns,
            rows: _tilesetRows,
            charmap: TcodTilesetCharmap.cp437,
          );
          console = TcodConsole.create(
            width: _consoleColumns,
            height: _consoleRows,
          );
          context = TcodContext.create(
            options: TcodContextOptions(
              columns: _consoleColumns,
              rows: _consoleRows,
              windowTitle: _windowTitle,
              renderer: TcodRendererType.sdl,
            ),
            tileset: tileset,
          );
          context.present(console);

          final nativeContext = internal_context.nativeContextHandleForContext(
            context,
            operation: 'smoke test event loop',
          );
          final bindingsLibrary = bindings.TcodBindings(dynamicLibrary);
          final window = bindingsLibrary.TCOD_context_get_sdl_window(
            nativeContext,
          );
          expect(window, isNot(ffi.nullptr));

          final windowId = getWindowId(window);
          expect(windowId, greaterThan(0));

          _pushKeyDownEvent(
            pushEvent,
            timestamp: 11,
            keycode: 97,
            scancode: bindings.SDL_Scancode.SDL_SCANCODE_A.value,
          );
          _pushMouseMotionEvent(
            pushEvent,
            timestamp: 12,
            windowId: windowId,
            x: 24,
            y: 32,
            xrel: 8,
            yrel: -8,
            state: 3,
          );
          _pushQuitEvent(pushEvent, timestamp: 13);

          final keyboardEvent = _pollNonWindowEvent(context);
          final mouseEvent = _waitNonWindowEvent(context);
          final quitEvent = _waitNonWindowEvent(context);

          expect(
            keyboardEvent,
            isA<TcodKeyboardEvent>()
                .having(
                  (event) => event.timestamp,
                  'timestamp',
                  const Duration(microseconds: 11),
                )
                .having((event) => event.isDown, 'isDown', isTrue)
                .having((event) => event.isRepeat, 'isRepeat', isFalse)
                .having((event) => event.keycode, 'keycode', 97)
                .having(
                  (event) => event.scancodeValue,
                  'scancodeValue',
                  TcodScancode.a,
                ),
          );
          expect(
            mouseEvent,
            isA<TcodMouseMotionEvent>()
                .having(
                  (event) => event.timestamp,
                  'timestamp',
                  const Duration(microseconds: 12),
                )
                .having((event) => event.x, 'x', closeTo(3.0, 0.0001))
                .having((event) => event.y, 'y', closeTo(4.0, 0.0001))
                .having((event) => event.deltaX, 'deltaX', closeTo(1.0, 0.0001))
                .having(
                  (event) => event.deltaY,
                  'deltaY',
                  closeTo(-1.0, 0.0001),
                )
                .having((event) => event.buttonMask, 'buttonMask', 3),
          );
          expect(
            quitEvent,
            const TcodQuitEvent(timestamp: Duration(microseconds: 13)),
          );
        } finally {
          console?.dispose();
          context?.dispose();
          tileset?.dispose();
        }
      });
    },
  );
}

ffi.DynamicLibrary _openSdlLibrary(SmokeHost host) {
  final fileName = switch (host.platform) {
    DesktopPlatform.linux => 'libSDL3.so.0',
    DesktopPlatform.macos => 'libSDL3.dylib',
    DesktopPlatform.windows => 'SDL3.dll',
  };
  final path = host.packagedLibraryUri
      .resolve(fileName)
      .toFilePath(windows: host.platform == DesktopPlatform.windows);
  return ffi.DynamicLibrary.open(path);
}

TcodContextEvent? _pollNonWindowEvent(TcodContext context) {
  while (true) {
    final event = context.pollEvent();
    if (event is! TcodWindowEvent) {
      return event;
    }
  }
}

TcodContextEvent? _waitNonWindowEvent(TcodContext context) {
  final stopwatch = Stopwatch()..start();
  var remaining = _eventTimeout;

  while (true) {
    final event = context.waitForEvent(timeout: remaining);
    if (event is! TcodWindowEvent) {
      return event;
    }

    remaining = _eventTimeout - stopwatch.elapsed;
    if (remaining.isNegative) {
      remaining = Duration.zero;
    }
  }
}

void _pushKeyDownEvent(
  _SdlPushEvent pushEvent, {
  required int timestamp,
  required int keycode,
  required int scancode,
}) {
  final event = pkg_ffi.calloc<bindings.SDL_Event>();
  try {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
    event.ref.key.typeAsInt = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
    event.ref.key.timestamp = timestamp;
    event.ref.key.scancodeAsInt = scancode;
    event.ref.key.key = keycode;
    event.ref.key.mod = 0;
    event.ref.key.raw = 0;
    event.ref.key.down = 1;
    event.ref.key.repeat = 0;

    expect(pushEvent(event), isTrue);
  } finally {
    pkg_ffi.calloc.free(event);
  }
}

void _pushMouseMotionEvent(
  _SdlPushEvent pushEvent, {
  required int timestamp,
  required int windowId,
  required double x,
  required double y,
  required double xrel,
  required double yrel,
  required int state,
}) {
  final event = pkg_ffi.calloc<bindings.SDL_Event>();
  try {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
    event.ref.motion.typeAsInt =
        bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
    event.ref.motion.timestamp = timestamp;
    event.ref.motion.windowID = windowId;
    event.ref.motion.which = 0;
    event.ref.motion.x = x;
    event.ref.motion.y = y;
    event.ref.motion.xrel = xrel;
    event.ref.motion.yrel = yrel;
    event.ref.motion.state = state;

    expect(pushEvent(event), isTrue);
  } finally {
    pkg_ffi.calloc.free(event);
  }
}

void _pushQuitEvent(_SdlPushEvent pushEvent, {required int timestamp}) {
  final event = pkg_ffi.calloc<bindings.SDL_Event>();
  try {
    event.ref.type = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
    event.ref.quit.typeAsInt = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
    event.ref.quit.timestamp = timestamp;

    expect(pushEvent(event), isTrue);
  } finally {
    pkg_ffi.calloc.free(event);
  }
}
