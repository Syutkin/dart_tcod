import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/console/src/tcod_console.dart'
    as internal_console;
import 'package:dart_tcod/src/context/src/tcod_context.dart' as internal;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart'
    as internal_tileset;
import 'package:test/test.dart';

const int _sdlWindowHidden = 0x0000000000000008;
const int _sdlWindowBorderless = 0x0000000000000010;
const int _sdlWindowMinimized = 0x0000000000000040;
const int _sdlWindowMaximized = 0x0000000000000080;
const int _sdlWindowInputGrabbed = 0x0000000000000100;
const int _sdlWindowHighPixelDensity = 0x0000000000002000;

void main() {
  group('TcodContext', () {
    group('sdlRenderer', () {
      late TcodContext context;
      late ffi.Pointer<bindings.SDL_Renderer> nativeRenderer;
      late int rendererQueries;
      late int contextDeletes;

      setUp(() {
        nativeRenderer = ffi.nullptr;
        rendererQueries = 0;
        contextDeletes = 0;
        context = internal.createTcodContextForTest(
          options: TcodContextOptions(columns: 2, rows: 2),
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
              }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x801),
          deleteNativeContext: (_) => contextDeletes++,
          getNativeSdlRenderer: () {
            rendererQueries++;
            return nativeRenderer;
          },
        );
        addTearDown(context.dispose);
      });

      test('returns null when the native context has no SDL renderer', () {
        expect(context.sdlRenderer, isNull);
        expect(rendererQueries, 1);
      });

      test('invalidates an existing descriptor when its owner is disposed', () {
        nativeRenderer = ffi.Pointer<bindings.SDL_Renderer>.fromAddress(0x802);
        final TcodSdlRenderer renderer = context.sdlRenderer!;
        expect(renderer.address, nativeRenderer.address);
        expect(contextDeletes, 0);

        context.dispose();
        context.dispose();
        final disposed = throwsA(isA<TcodDisposedException>());
        expect(() => renderer.address, disposed);
        expect(() => context.sdlRenderer, disposed);
        expect(rendererQueries, 1);
        expect(contextDeletes, 1);
      });
    });

    test('is available from the public package entrypoint', () {
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x801),
        deleteNativeContext: (_) {},
      );

      expect(context, isA<TcodContext>());
      expect(context.options, TcodContextOptions(columns: 80, rows: 25));
    });

    test('test seam preserves options and dispose calls cleanup once', () {
      final options = TcodContextOptions(columns: 90, rows: 30);
      final createdPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x802,
      );
      ffi.Pointer<bindings.TCOD_Context>? deletedPointer;
      var deleteCalls = 0;

      final context = internal.createTcodContextForTest(
        options: options,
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
            }) => createdPointer,
        deleteNativeContext: (nativeContext) {
          deleteCalls++;
          deletedPointer = nativeContext;
        },
      );

      expect(context.options, options);

      context.dispose();
      context.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, createdPointer.address);
    });

    test('create mapping expands options into native create arguments', () {
      final options = TcodContextOptions(
        columns: 100,
        rows: 40,
        windowTitle: 'Phase 5',
        vsync: false,
        renderer: TcodRendererType.glsl,
        windowPosition: (x: 11, y: 22),
        pixelSize: (width: 800, height: 600),
      );
      _CapturedCreateArgs? captured;

      final context = internal.createTcodContextForTest(
        options: options,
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
              captured = _CapturedCreateArgs(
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
              return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x803);
            },
        deleteNativeContext: (_) {},
      );

      expect(context.options, options);
      expect(captured, isNotNull);
      expect(captured!.columns, 100);
      expect(captured!.rows, 40);
      expect(
        captured!.rendererType,
        bindings.TCOD_renderer_t.TCOD_RENDERER_GLSL,
      );
      expect(captured!.vsync, isFalse);
      expect(captured!.sdlWindowFlags, 0);
      expect(captured!.windowTitle, 'Phase 5');
      expect(captured!.argv, isEmpty);
      expect(captured!.windowX, 11);
      expect(captured!.windowY, 22);
      expect(captured!.windowXyDefined, isTrue);
      expect(captured!.pixelWidth, 800);
      expect(captured!.pixelHeight, 600);
      expect(captured!.console, isNull);
      expect(captured!.tileset, isNull);
    });

    test('create mapping enables resizable window flag when requested', () {
      _CapturedCreateArgs? captured;

      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25, resizable: true),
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
              captured = _CapturedCreateArgs(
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
              return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x814);
            },
        deleteNativeContext: (_) {},
      );

      expect(context.options.resizable, isTrue);
      expect(captured!.sdlWindowFlags, bindings.SDL_WINDOW_RESIZABLE);
    });

    test('create mapping enables fullscreen and resizable flags together', () {
      _CapturedCreateArgs? captured;

      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25, fullscreen: true),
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
              captured = _CapturedCreateArgs(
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
              return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x815);
            },
        deleteNativeContext: (_) {},
      );

      expect(context.options.fullscreen, isTrue);
      expect(
        captured!.sdlWindowFlags,
        bindings.SDL_WINDOW_FULLSCREEN | bindings.SDL_WINDOW_RESIZABLE,
      );
    });

    test('create mapping enables extra SDL window flags', () {
      _CapturedCreateArgs? captured;

      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(
          columns: 80,
          rows: 25,
          highPixelDensity: true,
          borderless: true,
          hidden: true,
          inputGrabbed: true,
          maximized: true,
          minimized: true,
        ),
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
              captured = _CapturedCreateArgs(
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
              return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x816);
            },
        deleteNativeContext: (_) {},
      );

      expect(context.options.highPixelDensity, isTrue);
      expect(
        captured!.sdlWindowFlags,
        _sdlWindowHighPixelDensity |
            _sdlWindowBorderless |
            _sdlWindowHidden |
            _sdlWindowInputGrabbed |
            _sdlWindowMaximized |
            _sdlWindowMinimized,
      );
    });

    test('create mapping forwards an explicit tileset pointer', () {
      _CapturedCreateArgs? captured;
      final tileset = internal_tileset.loadTcodTilesetForTest(
        path: 'terminal8x8.png',
        columns: 16,
        rows: 16,
        charmap: const <int>[0, 1, 2],
        loadNativeTileset:
            ({
              required String path,
              required int columns,
              required int rows,
              required List<int> charmap,
            }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(0xA90),
        deleteNativeTileset: (_) {},
      );

      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
              captured = _CapturedCreateArgs(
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
              return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x809);
            },
        deleteNativeContext: (_) {},
      );

      expect(context.options, TcodContextOptions(columns: 80, rows: 25));
      expect(captured, isNotNull);
      expect(captured!.tileset?.address, 0xA90);
    });

    test(
      'create mapping uses zero and false defaults for nullable options',
      () {
        _CapturedCreateArgs? captured;

        final context = internal.createTcodContextForTest(
          options: TcodContextOptions(columns: 80, rows: 25),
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
                captured = _CapturedCreateArgs(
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
                return ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x804);
              },
          deleteNativeContext: (_) {},
        );

        expect(context.options, TcodContextOptions(columns: 80, rows: 25));
        expect(captured, isNotNull);
        expect(
          captured!.rendererType,
          bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
        );
        expect(captured!.vsync, isTrue);
        expect(captured!.sdlWindowFlags, 0);
        expect(captured!.windowTitle, 'dart_tcod');
        expect(captured!.argv, isEmpty);
        expect(captured!.windowX, 0);
        expect(captured!.windowY, 0);
        expect(captured!.windowXyDefined, isFalse);
        expect(captured!.pixelWidth, 0);
        expect(captured!.pixelHeight, 0);
        expect(captured!.console, isNull);
        expect(captured!.tileset, isNull);
      },
    );

    test('native create failures are propagated unchanged', () {
      expect(
        () => internal.createTcodContextForTest(
          options: TcodContextOptions(columns: 80, rows: 25),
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
                throw TcodNativeException(
                  operation: 'create context',
                  nativeSymbol: 'TCOD_context_new',
                  nativeMessage: 'Bad arguments.',
                );
              },
          deleteNativeContext: (_) {},
        ),
        throwsA(
          isA<TcodNativeException>()
              .having((error) => error.operation, 'operation', 'create context')
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_context_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Bad arguments.',
              ),
        ),
      );
    });

    test('present routes the console through the injected callback', () {
      final console = internal_console.createTcodConsoleForTest(
        width: 80,
        height: 25,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x805),
        deleteNativeConsole: (_) {},
      );
      ffi.Pointer<bindings.TCOD_Console>? presentedConsole;
      TcodViewportOptions? presentedViewport;

      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x806),
        deleteNativeContext: (_) {},
        presentNativeConsole: (console, {viewport}) {
          presentedConsole = internal_console.nativeConsoleHandleForContext(
            console,
            operation: 'present',
          );
          presentedViewport = viewport;
        },
      );

      const viewport = TcodViewportOptions(integerScaling: true);
      context.present(console, viewport: viewport);

      expect(presentedConsole?.address, 0x805);
      expect(presentedViewport, viewport);
    });

    test('present propagates native failures unchanged', () {
      final console = internal_console.createTcodConsoleForTest(
        width: 80,
        height: 25,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x807),
        deleteNativeConsole: (_) {},
      );
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x808),
        deleteNativeContext: (_) {},
        presentNativeConsole: (_, {viewport}) {
          throw TcodNativeException(
            operation: 'present context',
            nativeSymbol: 'TCOD_context_present',
            nativeMessage: 'Presentation failed.',
          );
        },
      );

      expect(
        () => context.present(console),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'present context',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_context_present',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Presentation failed.',
              ),
        ),
      );
    });

    test('recommendedConsoleSize routes through the injected callback', () {
      double? capturedMagnification;
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x816),
        deleteNativeContext: (_) {},
        recommendedNativeConsoleSize: ({required magnification}) {
          capturedMagnification = magnification;
          return (columns: 120, rows: 67);
        },
      );

      final size = context.recommendedConsoleSize(magnification: 2);

      expect(size, (columns: 120, rows: 67));
      expect(capturedMagnification, 2);
    });

    test('recommendedConsoleSize rejects invalid magnification', () {
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x817),
        deleteNativeContext: (_) {},
      );

      expect(
        () => context.recommendedConsoleSize(magnification: 0),
        throwsRangeError,
      );
    });

    test('pollEvent returns null when the queue is empty', () {
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x809),
        deleteNativeContext: (_) {},
        pollNativeEvent: () => null,
      );

      expect(context.pollEvent(), isNull);
    });

    test('pollEvent returns a supported event from the injected callback', () {
      final event = const TcodQuitEvent(timestamp: Duration(microseconds: 901));
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x80A),
        deleteNativeContext: (_) {},
        pollNativeEvent: () => event,
      );

      expect(context.pollEvent(), event);
    });

    test(
      'waitForEvent returns a supported event from the injected callback',
      () {
        final event = const TcodKeyboardEvent(
          timestamp: Duration(microseconds: 902),
          isDown: true,
          isRepeat: false,
          keycode: 97,
          scancode: 4,
          modifiers: 0,
          raw: 0,
        );
        final context = internal.createTcodContextForTest(
          options: TcodContextOptions(columns: 80, rows: 25),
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
              }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x80B),
          deleteNativeContext: (_) {},
          waitForNativeEvent: ({Duration? timeout}) => event,
        );

        expect(context.waitForEvent(), event);
      },
    );

    test('waitForEvent returns null on timeout when timeout is provided', () {
      Duration? capturedTimeout;
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x80C),
        deleteNativeContext: (_) {},
        waitForNativeEvent: ({Duration? timeout}) {
          capturedTimeout = timeout;
          return null;
        },
      );

      final result = context.waitForEvent(
        timeout: const Duration(milliseconds: 250),
      );

      expect(result, isNull);
      expect(capturedTimeout, const Duration(milliseconds: 250));
    });

    test('waitForEvent propagates native failures unchanged', () {
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x80D),
        deleteNativeContext: (_) {},
        waitForNativeEvent: ({Duration? timeout}) {
          throw TcodNativeException(
            operation: 'wait for SDL event',
            nativeSymbol: 'SDL_WaitEvent',
            nativeMessage: 'Wait failed.',
          );
        },
      );

      expect(
        () => context.waitForEvent(),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'wait for SDL event',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'SDL_WaitEvent',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Wait failed.',
              ),
        ),
      );
    });

    test('input state methods route through injected callbacks', () {
      final keyboardState = TcodKeyboardState(pressedScancodes: <int>[80, 82]);
      const modifierState = TcodModifierState(
        modifiers: TcodKeyModifier.leftShift,
      );
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x81A),
        deleteNativeContext: (_) {},
        readNativeKeyboardState: () => keyboardState,
        readNativeModifierState: () => modifierState,
      );

      expect(context.keyboardState(), keyboardState);
      expect(context.modifierState(), modifierState);
    });

    test('mouseState converts raw pixel coordinates to tile coordinates', () {
      ({double x, double y})? capturedCoordinates;
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x81B),
        deleteNativeContext: (_) {},
        readNativeMouseState: () => (
          x: 24.0,
          y: 40.0,
          state: TcodMouseButton.left.mask,
          timestampNs: 123456,
        ),
        screenPixelToTileDouble: ({required double x, required double y}) {
          capturedCoordinates = (x: x, y: y);
          return (x: x / 8, y: y / 8);
        },
      );

      final state = context.mouseState();

      expect(capturedCoordinates, (x: 24.0, y: 40.0));
      expect(state.timestamp, const Duration(microseconds: 123));
      expect(state.timestampNs, 123456);
      expect(state.windowId, 0);
      expect(state.which, 0);
      expect(state.position, (x: 3.0, y: 5.0));
      expect(state.state, TcodMouseButton.left.mask);
      expect(state.isLeftButtonDown, isTrue);
    });

    test('events emits waited events in order', () async {
      final first = const TcodQuitEvent(timestamp: Duration(microseconds: 903));
      final second = const TcodKeyboardEvent(
        timestamp: Duration(microseconds: 904),
        isDown: true,
        isRepeat: false,
        keycode: 98,
        scancode: 5,
        modifiers: 0,
        raw: 0,
      );
      final waitedEvents = <TcodContextEvent?>[first, second];
      var waitCalls = 0;
      final context = _createContextForEventStreamTest(
        waitForNativeEvent: ({Duration? timeout}) {
          return waitedEvents[waitCalls++];
        },
      );

      final events = await context
          .events(pollInterval: Duration.zero)
          .take(2)
          .toList();

      expect(events, [first, second]);
      expect(waitCalls, 2);
    });

    test('events skips timeout ticks and keeps waiting', () async {
      final event = const TcodQuitEvent(timestamp: Duration(microseconds: 905));
      final waitedEvents = <TcodContextEvent?>[null, event];
      final capturedTimeouts = <Duration?>[];
      var waitCalls = 0;
      final context = _createContextForEventStreamTest(
        waitForNativeEvent: ({Duration? timeout}) {
          capturedTimeouts.add(timeout);
          return waitedEvents[waitCalls++];
        },
      );

      final events = await context
          .events(pollInterval: const Duration(milliseconds: 10))
          .take(1)
          .toList();

      expect(events, [event]);
      expect(capturedTimeouts, [
        const Duration(milliseconds: 10),
        const Duration(milliseconds: 10),
      ]);
    });

    test('events cancellation stops further waits', () async {
      final event = const TcodQuitEvent(timestamp: Duration(microseconds: 906));
      var waitCalls = 0;
      final context = _createContextForEventStreamTest(
        waitForNativeEvent: ({Duration? timeout}) {
          waitCalls++;
          if (waitCalls > 1) {
            throw StateError('Stream waited after cancellation.');
          }
          return event;
        },
      );

      final events = await context
          .events(pollInterval: Duration.zero)
          .take(1)
          .toList();

      expect(events, [event]);
      expect(waitCalls, 1);
    });

    test('events reports disposal after stream creation', () async {
      final context = _createContextForEventStreamTest();
      final stream = context.events(pollInterval: Duration.zero);

      context.dispose();

      await expectLater(stream, emitsError(isA<TcodDisposedException>()));
    });

    test('events propagates native failures as stream errors', () async {
      final context = _createContextForEventStreamTest(
        waitForNativeEvent: ({Duration? timeout}) {
          throw TcodNativeException(
            operation: 'wait for SDL event',
            nativeSymbol: 'SDL_WaitEvent',
            nativeMessage: 'Wait failed.',
          );
        },
      );

      await expectLater(
        context.events(pollInterval: Duration.zero),
        emitsError(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'wait for SDL event',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'SDL_WaitEvent',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Wait failed.',
              ),
        ),
      );
    });

    test('events rejects negative poll intervals', () {
      final context = _createContextForEventStreamTest();

      expect(
        () => context.events(pollInterval: -const Duration(microseconds: 1)),
        throwsRangeError,
      );
    });

    test('window state methods route through injected callbacks', () {
      final setFullscreenValues = <bool>[];
      final setResizableValues = <bool>[];
      final setBorderlessValues = <bool>[];
      final setInputGrabbedValues = <bool>[];
      final windowActions = <String>[];
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x816),
        deleteNativeContext: (_) {},
        getNativeFullscreen: () => true,
        setNativeFullscreen: setFullscreenValues.add,
        getNativeResizable: () => false,
        setNativeResizable: setResizableValues.add,
        getNativeWindowFlags: () =>
            _sdlWindowHighPixelDensity |
            _sdlWindowBorderless |
            _sdlWindowHidden |
            _sdlWindowInputGrabbed |
            _sdlWindowMaximized |
            _sdlWindowMinimized,
        setNativeBorderless: setBorderlessValues.add,
        setNativeInputGrabbed: setInputGrabbedValues.add,
        showNativeWindow: () => windowActions.add('show'),
        hideNativeWindow: () => windowActions.add('hide'),
        maximizeNativeWindow: () => windowActions.add('maximize'),
        minimizeNativeWindow: () => windowActions.add('minimize'),
        restoreNativeWindow: () => windowActions.add('restore'),
      );

      expect(context.isFullscreen, isTrue);
      expect(context.isResizable, isFalse);
      expect(context.isHighPixelDensity, isTrue);
      expect(context.isBorderless, isTrue);
      expect(context.isHidden, isTrue);
      expect(context.isInputGrabbed, isTrue);
      expect(context.isMaximized, isTrue);
      expect(context.isMinimized, isTrue);

      context.setFullscreen(false);
      context.setResizable(true);
      context.setBorderless(false);
      context.setInputGrabbed(true);
      context.show();
      context.hide();
      context.maximize();
      context.minimize();
      context.restore();

      expect(setFullscreenValues, equals(<bool>[false]));
      expect(setResizableValues, equals(<bool>[true]));
      expect(setBorderlessValues, equals(<bool>[false]));
      expect(setInputGrabbedValues, equals(<bool>[true]));
      expect(
        windowActions,
        equals(<String>['show', 'hide', 'maximize', 'minimize', 'restore']),
      );
    });

    test('context helper methods route through injected callbacks', () {
      ({double x, double y})? capturedDoubleCoordinates;
      ({int x, int y})? capturedIntCoordinates;
      final savedPaths = <String?>[];
      final changedTilesets = <int>[];
      final tileset = _createTilesetForContextTest(address: 0xA91);
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x817),
        deleteNativeContext: (_) {},
        getNativeRendererType: () => TcodRendererType.xterm,
        screenPixelToTileDouble: ({required double x, required double y}) {
          capturedDoubleCoordinates = (x: x, y: y);
          return (x: x / 8, y: y / 8);
        },
        screenPixelToTileInt: ({required int x, required int y}) {
          capturedIntCoordinates = (x: x, y: y);
          return (x: x ~/ 8, y: y ~/ 8);
        },
        saveNativeScreenshot: savedPaths.add,
        changeNativeTileset: (nativeTileset) {
          changedTilesets.add(nativeTileset.address);
        },
      );

      expect(context.rendererType, TcodRendererType.xterm);
      expect(context.screenPixelToTileDouble(24, 32), (x: 3.0, y: 4.0));
      expect(capturedDoubleCoordinates, (x: 24.0, y: 32.0));
      expect(context.screenPixelToTileInt(25, 33), (x: 3, y: 4));
      expect(capturedIntCoordinates, (x: 25, y: 33));

      context.saveScreenshot();
      context.saveScreenshot('captures/frame.png');
      context.changeTileset(tileset);

      expect(savedPaths, <String?>[null, 'captures/frame.png']);
      expect(changedTilesets, <int>[0xA91]);
    });

    test('screenPixelToTileDouble rejects non-finite coordinates', () {
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x818),
        deleteNativeContext: (_) {},
        screenPixelToTileDouble: ({required double x, required double y}) =>
            (x: x, y: y),
      );

      expect(
        () => context.screenPixelToTileDouble(double.nan, 1),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => context.screenPixelToTileDouble(1, double.infinity),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('changeTileset rejects disposed tilesets', () {
      final tileset = _createTilesetForContextTest(address: 0xA92);
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x819),
        deleteNativeContext: (_) {},
        changeNativeTileset: (_) {
          fail('changeTileset callback should not be reached.');
        },
      );

      tileset.dispose();

      expect(
        () => context.changeTileset(tileset),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('queue methods reject disposed contexts', () {
      final tileset = _createTilesetForContextTest(address: 0xA93);
      final context = internal.createTcodContextForTest(
        options: TcodContextOptions(columns: 80, rows: 25),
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
            }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x80E),
        deleteNativeContext: (_) {},
        pollNativeEvent: () => null,
        waitForNativeEvent: ({Duration? timeout}) =>
            const TcodQuitEvent(timestamp: Duration(microseconds: 1)),
      );

      context.dispose();

      expect(() => context.pollEvent(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.waitForEvent(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.waitForEvent(timeout: Duration.zero),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.events(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.keyboardState(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.modifierState(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.mouseState(), throwsA(isA<TcodDisposedException>()));
      expect(() => context.isFullscreen, throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.isHighPixelDensity,
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.isBorderless, throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.setBorderless(true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.isHidden, throwsA(isA<TcodDisposedException>()));
      expect(() => context.show(), throwsA(isA<TcodDisposedException>()));
      expect(() => context.hide(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.isInputGrabbed,
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.setInputGrabbed(true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.isMaximized, throwsA(isA<TcodDisposedException>()));
      expect(() => context.maximize(), throwsA(isA<TcodDisposedException>()));
      expect(() => context.isMinimized, throwsA(isA<TcodDisposedException>()));
      expect(() => context.minimize(), throwsA(isA<TcodDisposedException>()));
      expect(() => context.restore(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.setFullscreen(true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.isResizable, throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.setResizable(true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.recommendedConsoleSize(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => context.rendererType, throwsA(isA<TcodDisposedException>()));
      expect(
        () => context.screenPixelToTileDouble(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.screenPixelToTileInt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.saveScreenshot(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => context.changeTileset(tileset),
        throwsA(isA<TcodDisposedException>()),
      );
    });
  });
}

TcodContext _createContextForEventStreamTest({
  internal.WaitForNativeContextEventCallback? waitForNativeEvent,
}) {
  return internal.createTcodContextForTest(
    options: TcodContextOptions(columns: 80, rows: 25),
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
        }) => ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x90A),
    deleteNativeContext: (_) {},
    waitForNativeEvent: waitForNativeEvent ?? ({Duration? timeout}) => null,
  );
}

TcodTileset _createTilesetForContextTest({required int address}) {
  return internal_tileset.loadTcodTilesetForTest(
    path: 'terminal8x8.png',
    columns: 16,
    rows: 16,
    charmap: TcodTilesetCharmap.cp437,
    loadNativeTileset:
        ({
          required String path,
          required int columns,
          required int rows,
          required List<int> charmap,
        }) => ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(address),
    deleteNativeTileset: (_) {},
  );
}

final class _CapturedCreateArgs {
  const _CapturedCreateArgs({
    required this.columns,
    required this.rows,
    required this.rendererType,
    required this.vsync,
    required this.sdlWindowFlags,
    required this.windowTitle,
    required this.argv,
    required this.windowX,
    required this.windowY,
    required this.windowXyDefined,
    required this.pixelWidth,
    required this.pixelHeight,
    required this.console,
    required this.tileset,
  });

  final int columns;
  final int rows;
  final bindings.TCOD_renderer_t rendererType;
  final bool vsync;
  final int sdlWindowFlags;
  final String windowTitle;
  final List<String> argv;
  final int windowX;
  final int windowY;
  final bool windowXyDefined;
  final int pixelWidth;
  final int pixelHeight;
  final ffi.Pointer<bindings.TCOD_Console>? console;
  final ffi.Pointer<bindings.TCOD_Tileset>? tileset;
}
