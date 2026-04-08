import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/console/src/tcod_console.dart'
    as internal_console;
import 'package:dart_tcod/src/context/src/tcod_context.dart' as internal;
import 'package:dart_tcod/src/tileset/src/tcod_tileset.dart'
    as internal_tileset;
import 'package:test/test.dart';

void main() {
  group('TcodContext', () {
    test('is available from the public package entrypoint', () {
      final context = internal.createTcodContextForTest(
        options: const TcodContextOptions(columns: 80, rows: 25),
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
      expect(context.options, const TcodContextOptions(columns: 80, rows: 25));
    });

    test('test seam preserves options and dispose calls cleanup once', () {
      final options = const TcodContextOptions(columns: 90, rows: 30);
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
        renderer: TcodRendererType.opengl2,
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
        bindings.TCOD_renderer_t.TCOD_RENDERER_OPENGL2,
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
        options: const TcodContextOptions(columns: 80, rows: 25),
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

      expect(context.options, const TcodContextOptions(columns: 80, rows: 25));
      expect(captured, isNotNull);
      expect(captured!.tileset?.address, 0xA90);
    });

    test(
      'create mapping uses zero and false defaults for nullable options',
      () {
        _CapturedCreateArgs? captured;

        final context = internal.createTcodContextForTest(
          options: const TcodContextOptions(columns: 80, rows: 25),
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

        expect(
          context.options,
          const TcodContextOptions(columns: 80, rows: 25),
        );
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
          options: const TcodContextOptions(columns: 80, rows: 25),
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

      final context = internal.createTcodContextForTest(
        options: const TcodContextOptions(columns: 80, rows: 25),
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
        presentNativeConsole: (console) {
          presentedConsole = internal_console.nativeConsoleHandleForContext(
            console,
            operation: 'present',
          );
        },
      );

      context.present(console);

      expect(presentedConsole?.address, 0x805);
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
        options: const TcodContextOptions(columns: 80, rows: 25),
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
        presentNativeConsole: (_) {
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
  });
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
