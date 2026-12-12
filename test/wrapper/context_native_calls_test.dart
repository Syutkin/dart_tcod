import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ContextNewNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_ContextParams>,
      ffi.Pointer<ffi.Pointer<bindings.TCOD_Context>>,
    );
typedef _ContextDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Context>);
typedef _ContextPresentNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Pointer<bindings.TCOD_ViewportOptions>,
    );
typedef _ContextRecommendedConsoleSizeNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Float,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _ContextGetRendererTypeNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Context>);
typedef _ContextScreenPixelToTileDoubleNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<ffi.Double>,
      ffi.Pointer<ffi.Double>,
    );
typedef _ContextScreenPixelToTileIntNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _ContextSaveScreenshotNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Context>, ffi.Pointer<ffi.Char>);
typedef _ContextChangeTilesetNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.TCOD_Tileset>,
    );
typedef _ContextGetSdlWindowNative =
    ffi.Pointer<bindings.SDL_Window> Function(
      ffi.Pointer<bindings.TCOD_Context>,
    );
typedef _SdlGetWindowFlagsNative =
    bindings.SDL_WindowFlags Function(ffi.Pointer<bindings.SDL_Window>);
typedef _SdlSetWindowFlagNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Window>, ffi.Bool);
typedef _SdlWindowActionNative =
    ffi.Bool Function(ffi.Pointer<bindings.SDL_Window>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Context> _createdContextPointer = ffi.nullptr;
_CapturedContextParams? _capturedParams;
List<String> _capturedArgv = <String>[];
ffi.Pointer<bindings.TCOD_Context>? _deletedContext;
bindings.TCOD_Error _contextNewResult = bindings.TCOD_Error.TCOD_E_OK;
bindings.TCOD_Error _contextPresentResult = bindings.TCOD_Error.TCOD_E_OK;
String? _nextContextNewErrorMessage;
String? _nextContextPresentErrorMessage;
({int contextAddress, int consoleAddress, int viewportAddress})?
_capturedPresentArgs;
_CapturedViewportOptions? _capturedViewportOptions;
({int contextAddress, double magnification})? _capturedRecommendedSizeArgs;
({int columns, int rows}) _recommendedConsoleSize = (columns: 0, rows: 0);
bindings.TCOD_Error _recommendedConsoleSizeResult =
    bindings.TCOD_Error.TCOD_E_OK;
String? _nextRecommendedConsoleSizeErrorMessage;
ffi.Pointer<bindings.TCOD_Context>? _capturedRendererTypeContext;
int _rendererTypeResult = bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2.value;
({int contextAddress, double x, double y})? _capturedScreenPixelDoubleArgs;
({double x, double y}) _screenPixelDoubleResult = (x: 0, y: 0);
bindings.TCOD_Error _screenPixelDoubleError = bindings.TCOD_Error.TCOD_E_OK;
String? _nextScreenPixelDoubleErrorMessage;
({int contextAddress, int x, int y})? _capturedScreenPixelIntArgs;
({int x, int y}) _screenPixelIntResult = (x: 0, y: 0);
bindings.TCOD_Error _screenPixelIntError = bindings.TCOD_Error.TCOD_E_OK;
String? _nextScreenPixelIntErrorMessage;
({int contextAddress, String? path})? _capturedSaveScreenshotArgs;
bindings.TCOD_Error _saveScreenshotError = bindings.TCOD_Error.TCOD_E_OK;
String? _nextSaveScreenshotErrorMessage;
({int contextAddress, int tilesetAddress})? _capturedChangeTilesetArgs;
bindings.TCOD_Error _changeTilesetError = bindings.TCOD_Error.TCOD_E_OK;
String? _nextChangeTilesetErrorMessage;
ffi.Pointer<bindings.SDL_Window> _sdlWindowPointer = ffi.nullptr;
int _sdlWindowFlags = 0;
ffi.Pointer<bindings.TCOD_Context>? _capturedGetSdlWindowContext;
({int windowAddress, bool enabled})? _capturedSetFullscreenArgs;
({int windowAddress, bool enabled})? _capturedSetResizableArgs;
({int windowAddress, bool enabled})? _capturedSetBorderedArgs;
({int windowAddress, bool enabled})? _capturedSetMouseGrabArgs;
List<({String action, int windowAddress})> _capturedWindowActions =
    <({String action, int windowAddress})>[];
bool _sdlSetFullscreenResult = true;
bool _sdlSetResizableResult = true;
bool _sdlSetBorderedResult = true;
bool _sdlSetMouseGrabResult = true;
bool _sdlWindowActionResult = true;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodContextNativeCalls', () {
    test('createContext marshals params and returns the created pointer', () {
      _createdContextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x501,
      );
      final calls = TcodContextNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x601,
      );
      final tilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x701,
      );

      final context = calls.createContext(
        columns: 80,
        rows: 25,
        rendererType: bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
        vsync: true,
        sdlWindowFlags: 99,
        windowTitle: 'Phase 5',
        argv: const <String>['--help', '--verbose'],
        windowX: 11,
        windowY: 22,
        windowXyDefined: true,
        pixelWidth: 320,
        pixelHeight: 240,
        console: consolePointer,
        tileset: tilesetPointer,
      );

      expect(context.address, 0x501);
      expect(_capturedParams, isNotNull);
      expect(_capturedParams!.columns, 80);
      expect(_capturedParams!.rows, 25);
      expect(_capturedParams!.rendererType, 3);
      expect(_capturedParams!.vsync, 1);
      expect(_capturedParams!.sdlWindowFlags, 99);
      expect(_capturedParams!.windowX, 11);
      expect(_capturedParams!.windowY, 22);
      expect(_capturedParams!.windowXyDefined, isTrue);
      expect(_capturedParams!.pixelWidth, 320);
      expect(_capturedParams!.pixelHeight, 240);
      expect(_capturedParams!.argc, 2);
      expect(_capturedParams!.consoleAddress, consolePointer.address);
      expect(_capturedParams!.tilesetAddress, tilesetPointer.address);
      expect(_capturedArgv, equals(<String>['--help', '--verbose']));
      expect(_capturedParams!.windowTitle, 'Phase 5');
      expect(_capturedParams!.cliOutputIsNull, isTrue);
      expect(_capturedParams!.cliUserdataIsNull, isTrue);
    });

    test(
      'createContext maps an empty argv list to argc zero and null argv',
      () {
        _createdContextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
          0x502,
        );
        final calls = TcodContextNativeCalls(_fakeBindings);

        final context = calls.createContext(
          columns: 40,
          rows: 20,
          rendererType: bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
          vsync: false,
          sdlWindowFlags: 0,
          windowTitle: 'No args',
        );

        expect(context.address, 0x502);
        expect(_capturedParams, isNotNull);
        expect(_capturedParams!.argc, 0);
        expect(_capturedParams!.argvIsNull, isTrue);
        expect(_capturedArgv, isEmpty);
      },
    );

    test(
      'createContext converts a native error code into TcodNativeException',
      () {
        _contextNewResult = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
        _nextContextNewErrorMessage = 'Bad context arguments.';
        final calls = TcodContextNativeCalls(_fakeBindings);

        expect(
          () => calls.createContext(
            columns: 80,
            rows: 25,
            rendererType: bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
            vsync: true,
            sdlWindowFlags: 0,
            windowTitle: 'Broken',
          ),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.operation,
                  'operation',
                  'create context',
                )
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_context_new',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Bad context arguments.',
                ),
          ),
        );
      },
    );

    test('createContext rejects a success result with a null out pointer', () {
      _createdContextPointer = ffi.nullptr;
      final calls = TcodContextNativeCalls(_fakeBindings);

      expect(
        () => calls.createContext(
          columns: 80,
          rows: 25,
          rendererType: bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2,
          vsync: true,
          sdlWindowFlags: 0,
          windowTitle: 'Null',
        ),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.toString(),
            'toString',
            contains('Context creation returned a NULL context pointer.'),
          ),
        ),
      );
    });

    test('deleteContext routes to TCOD_context_delete', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x503,
      );

      calls.deleteContext(contextPointer);

      expect(_deletedContext?.address, contextPointer.address);
    });

    test('present routes to TCOD_context_present with null viewport', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x504,
      );
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x604,
      );

      calls.present(context: contextPointer, console: consolePointer);

      expect(_capturedPresentArgs, (
        contextAddress: contextPointer.address,
        consoleAddress: consolePointer.address,
        viewportAddress: 0,
      ));
      expect(_capturedViewportOptions, isNull);
    });

    test('present marshals viewport options when provided', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x516,
      );
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x616,
      );

      calls.present(
        context: contextPointer,
        console: consolePointer,
        viewport: const TcodViewportOptions(
          keepAspect: true,
          integerScaling: true,
          clearColor: TcodColor(r: 11, g: 22, b: 33),
          alignX: 0.25,
          alignY: 0.75,
        ),
      );

      expect(_capturedPresentArgs!.contextAddress, contextPointer.address);
      expect(_capturedPresentArgs!.consoleAddress, consolePointer.address);
      expect(_capturedPresentArgs!.viewportAddress, isNot(0));
      expect(
        _capturedViewportOptions,
        const _CapturedViewportOptions(
          tcodVersion: bindings.TCOD_COMPILEDVERSION,
          keepAspect: true,
          integerScaling: true,
          clearColorR: 11,
          clearColorG: 22,
          clearColorB: 33,
          clearColorA: 255,
          alignX: 0.25,
          alignY: 0.75,
        ),
      );
    });

    test('present converts native errors into TcodNativeException', () {
      _contextPresentResult = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextContextPresentErrorMessage = 'Could not present frame.';
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x505,
      );
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x605,
      );

      expect(
        () => calls.present(context: contextPointer, console: consolePointer),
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
                'Could not present frame.',
              ),
        ),
      );
    });

    test('recommendedConsoleSize forwards magnification and returns size', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x517,
      );
      _recommendedConsoleSize = (columns: 123, rows: 45);

      final size = calls.recommendedConsoleSize(
        context: contextPointer,
        magnification: 1.5,
      );

      expect(size, (columns: 123, rows: 45));
      expect(_capturedRecommendedSizeArgs, (
        contextAddress: contextPointer.address,
        magnification: 1.5,
      ));
    });

    test('recommendedConsoleSize converts native errors into exception', () {
      _recommendedConsoleSizeResult =
          bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextRecommendedConsoleSizeErrorMessage = 'Unsupported magnification.';
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x518,
      );

      expect(
        () => calls.recommendedConsoleSize(
          context: contextPointer,
          magnification: 0.5,
        ),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'recommended console size',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_context_recommended_console_size',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Unsupported magnification.',
              ),
        ),
      );
    });

    test('rendererType routes to TCOD_context_get_renderer_type', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x519,
      );
      _rendererTypeResult = bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM.value;

      final rendererType = calls.rendererType(contextPointer);

      expect(rendererType, bindings.TCOD_renderer_t.TCOD_RENDERER_XTERM);
      expect(_capturedRendererTypeContext?.address, contextPointer.address);
    });

    test('screenPixelToTileDouble marshals in-place coordinates', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51A,
      );
      _screenPixelDoubleResult = (x: 3.25, y: 4.5);

      final tile = calls.screenPixelToTileDouble(
        context: contextPointer,
        x: 26,
        y: 36,
      );

      expect(tile, (x: 3.25, y: 4.5));
      expect(_capturedScreenPixelDoubleArgs, (
        contextAddress: contextPointer.address,
        x: 26,
        y: 36,
      ));
    });

    test('screenPixelToTileInt marshals in-place coordinates', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51B,
      );
      _screenPixelIntResult = (x: 3, y: 4);

      final tile = calls.screenPixelToTileInt(
        context: contextPointer,
        x: 26,
        y: 36,
      );

      expect(tile, (x: 3, y: 4));
      expect(_capturedScreenPixelIntArgs, (
        contextAddress: contextPointer.address,
        x: 26,
        y: 36,
      ));
    });

    test('saveScreenshot marshals nullable UTF-8 paths', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51C,
      );

      calls.saveScreenshot(context: contextPointer);
      expect(_capturedSaveScreenshotArgs, (
        contextAddress: contextPointer.address,
        path: null,
      ));

      calls.saveScreenshot(context: contextPointer, path: 'captures/frame.png');
      expect(_capturedSaveScreenshotArgs, (
        contextAddress: contextPointer.address,
        path: 'captures/frame.png',
      ));
    });

    test('changeTileset routes context and tileset pointers', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51D,
      );
      final tilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x71D,
      );

      calls.changeTileset(context: contextPointer, tileset: tilesetPointer);

      expect(_capturedChangeTilesetArgs, (
        contextAddress: contextPointer.address,
        tilesetAddress: tilesetPointer.address,
      ));
    });

    test('context helper methods convert native errors into exceptions', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51E,
      );
      final tilesetPointer = ffi.Pointer<bindings.TCOD_Tileset>.fromAddress(
        0x71E,
      );

      _screenPixelDoubleError = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextScreenPixelDoubleErrorMessage = 'Could not convert pixels.';
      expect(
        () =>
            calls.screenPixelToTileDouble(context: contextPointer, x: 1, y: 2),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_context_screen_pixel_to_tile_d',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not convert pixels.',
              ),
        ),
      );

      _screenPixelIntError = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextScreenPixelIntErrorMessage = 'Could not convert integer pixels.';
      expect(
        () => calls.screenPixelToTileInt(context: contextPointer, x: 1, y: 2),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_context_screen_pixel_to_tile_i',
          ),
        ),
      );

      _saveScreenshotError = bindings.TCOD_Error.TCOD_E_ERROR;
      _nextSaveScreenshotErrorMessage = 'Could not save screenshot.';
      expect(
        () => calls.saveScreenshot(context: contextPointer, path: 'frame.png'),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_context_save_screenshot',
          ),
        ),
      );

      _changeTilesetError = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
      _nextChangeTilesetErrorMessage = 'Could not change tileset.';
      expect(
        () => calls.changeTileset(
          context: contextPointer,
          tileset: tilesetPointer,
        ),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_context_change_tileset',
          ),
        ),
      );
    });

    test('context helper methods reject null pointers before FFI calls', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x51F,
      );

      expect(
        () => calls.rendererType(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.screenPixelToTileDouble(context: ffi.nullptr, x: 1, y: 2),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () =>
            calls.changeTileset(context: contextPointer, tileset: ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
    });

    test('fullscreen getter reads SDL window flags', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x506,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x706);
      _sdlWindowFlags = bindings.SDL_WINDOW_FULLSCREEN;

      final fullscreen = calls.isWindowFullscreen(contextPointer);

      expect(fullscreen, isTrue);
      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
    });

    test('resizable getter reads SDL window flags', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x507,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x707);
      _sdlWindowFlags = bindings.SDL_WINDOW_RESIZABLE;

      final resizable = calls.isWindowResizable(contextPointer);

      expect(resizable, isTrue);
      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
    });

    test('windowFlags reads SDL window flags', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x510,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x710);
      _sdlWindowFlags =
          bindings.SDL_WINDOW_FULLSCREEN |
          bindings.SDL_WINDOW_RESIZABLE |
          0x0000000000002000;

      final flags = calls.windowFlags(contextPointer);

      expect(flags, _sdlWindowFlags);
      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
    });

    test('fullscreen setter routes to SDL_SetWindowFullscreen', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x508,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x708);

      calls.setWindowFullscreen(context: contextPointer, fullscreen: true);

      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
      expect(_capturedSetFullscreenArgs, (windowAddress: 0x708, enabled: true));
    });

    test('resizable setter routes to SDL_SetWindowResizable', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x509,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x709);

      calls.setWindowResizable(context: contextPointer, resizable: false);

      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
      expect(_capturedSetResizableArgs, (windowAddress: 0x709, enabled: false));
    });

    test(
      'borderless setter routes inverted value to SDL_SetWindowBordered',
      () {
        final calls = TcodContextNativeCalls(_fakeBindings);
        final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
          0x511,
        );
        _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x711);

        calls.setWindowBorderless(context: contextPointer, borderless: true);

        expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
        expect(_capturedSetBorderedArgs, (
          windowAddress: 0x711,
          enabled: false,
        ));
      },
    );

    test('input grabbed setter routes to SDL_SetWindowMouseGrab', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x512,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x712);

      calls.setWindowInputGrabbed(context: contextPointer, inputGrabbed: true);

      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
      expect(_capturedSetMouseGrabArgs, (windowAddress: 0x712, enabled: true));
    });

    test('window actions route to SDL window functions', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x513,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x713);

      calls.showWindow(contextPointer);
      calls.hideWindow(contextPointer);
      calls.maximizeWindow(contextPointer);
      calls.minimizeWindow(contextPointer);
      calls.restoreWindow(contextPointer);

      expect(_capturedWindowActions, <({String action, int windowAddress})>[
        (action: 'show', windowAddress: 0x713),
        (action: 'hide', windowAddress: 0x713),
        (action: 'maximize', windowAddress: 0x713),
        (action: 'minimize', windowAddress: 0x713),
        (action: 'restore', windowAddress: 0x713),
      ]);
    });

    test('window operations reject contexts without SDL windows', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x50A,
      );
      _sdlWindowPointer = ffi.nullptr;

      expect(
        () => calls.setWindowFullscreen(
          context: contextPointer,
          fullscreen: true,
        ),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.toString(),
            'toString',
            contains('Context does not have an SDL window.'),
          ),
        ),
      );
    });

    test('window action failures become TcodNativeException', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x514,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x714);
      _sdlWindowActionResult = false;

      expect(
        () => calls.maximizeWindow(contextPointer),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.operation,
                'operation',
                'maximize window',
              )
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'SDL_MaximizeWindow',
              ),
        ),
      );
    });

    test(
      'fullscreen setter converts SDL failures into TcodNativeException',
      () {
        final calls = TcodContextNativeCalls(_fakeBindings);
        final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
          0x50B,
        );
        _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x70B);
        _sdlSetFullscreenResult = false;

        expect(
          () => calls.setWindowFullscreen(
            context: contextPointer,
            fullscreen: false,
          ),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.operation,
                  'operation',
                  'set fullscreen state',
                )
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'SDL_SetWindowFullscreen',
                ),
          ),
        );
      },
    );
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_context_new' => ffi.Pointer.fromFunction<_ContextNewNative>(
      _fakeContextNew,
      -1,
    ).cast<T>(),
    'TCOD_context_delete' => ffi.Pointer.fromFunction<_ContextDeleteNative>(
      _fakeContextDelete,
    ).cast<T>(),
    'TCOD_context_present' => ffi.Pointer.fromFunction<_ContextPresentNative>(
      _fakeContextPresent,
      -1,
    ).cast<T>(),
    'TCOD_context_recommended_console_size' =>
      ffi.Pointer.fromFunction<_ContextRecommendedConsoleSizeNative>(
        _fakeContextRecommendedConsoleSize,
        -1,
      ).cast<T>(),
    'TCOD_context_get_renderer_type' =>
      ffi.Pointer.fromFunction<_ContextGetRendererTypeNative>(
        _fakeContextGetRendererType,
        0,
      ).cast<T>(),
    'TCOD_context_screen_pixel_to_tile_d' =>
      ffi.Pointer.fromFunction<_ContextScreenPixelToTileDoubleNative>(
        _fakeContextScreenPixelToTileDouble,
        -1,
      ).cast<T>(),
    'TCOD_context_screen_pixel_to_tile_i' =>
      ffi.Pointer.fromFunction<_ContextScreenPixelToTileIntNative>(
        _fakeContextScreenPixelToTileInt,
        -1,
      ).cast<T>(),
    'TCOD_context_save_screenshot' =>
      ffi.Pointer.fromFunction<_ContextSaveScreenshotNative>(
        _fakeContextSaveScreenshot,
        -1,
      ).cast<T>(),
    'TCOD_context_change_tileset' =>
      ffi.Pointer.fromFunction<_ContextChangeTilesetNative>(
        _fakeContextChangeTileset,
        -1,
      ).cast<T>(),
    'TCOD_context_get_sdl_window' =>
      ffi.Pointer.fromFunction<_ContextGetSdlWindowNative>(
        _fakeContextGetSdlWindow,
      ).cast<T>(),
    'SDL_GetWindowFlags' => ffi.Pointer.fromFunction<_SdlGetWindowFlagsNative>(
      _fakeSdlGetWindowFlags,
      0,
    ).cast<T>(),
    'SDL_SetWindowBordered' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowBordered,
        false,
      ).cast<T>(),
    'SDL_SetWindowFullscreen' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowFullscreen,
        false,
      ).cast<T>(),
    'SDL_ShowWindow' => ffi.Pointer.fromFunction<_SdlWindowActionNative>(
      _fakeSdlShowWindow,
      false,
    ).cast<T>(),
    'SDL_HideWindow' => ffi.Pointer.fromFunction<_SdlWindowActionNative>(
      _fakeSdlHideWindow,
      false,
    ).cast<T>(),
    'SDL_MaximizeWindow' => ffi.Pointer.fromFunction<_SdlWindowActionNative>(
      _fakeSdlMaximizeWindow,
      false,
    ).cast<T>(),
    'SDL_MinimizeWindow' => ffi.Pointer.fromFunction<_SdlWindowActionNative>(
      _fakeSdlMinimizeWindow,
      false,
    ).cast<T>(),
    'SDL_RestoreWindow' => ffi.Pointer.fromFunction<_SdlWindowActionNative>(
      _fakeSdlRestoreWindow,
      false,
    ).cast<T>(),
    'SDL_SetWindowResizable' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowResizable,
        false,
      ).cast<T>(),
    'SDL_SetWindowMouseGrab' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowMouseGrab,
        false,
      ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

int _fakeContextNew(
  ffi.Pointer<bindings.TCOD_ContextParams> params,
  ffi.Pointer<ffi.Pointer<bindings.TCOD_Context>> out,
) {
  _capturedParams = _CapturedContextParams(
    windowX: params.ref.window_x,
    windowY: params.ref.window_y,
    pixelWidth: params.ref.pixel_width,
    pixelHeight: params.ref.pixel_height,
    columns: params.ref.columns,
    rows: params.ref.rows,
    rendererType: params.ref.renderer_type,
    tilesetAddress: params.ref.tileset.address,
    vsync: params.ref.vsync,
    sdlWindowFlags: params.ref.sdl_window_flags,
    windowTitle: params.ref.window_title.cast<pkg_ffi.Utf8>().toDartString(),
    argc: params.ref.argc,
    argvIsNull: params.ref.argv == ffi.nullptr,
    cliOutputIsNull: params.ref.cli_output == ffi.nullptr,
    cliUserdataIsNull: params.ref.cli_userdata == ffi.nullptr,
    windowXyDefined: params.ref.window_xy_defined,
    consoleAddress: params.ref.console.address,
  );
  _capturedArgv = <String>[];
  for (var index = 0; index < params.ref.argc; index++) {
    _capturedArgv.add(
      params.ref.argv[index].cast<pkg_ffi.Utf8>().toDartString(),
    );
  }
  if (_nextContextNewErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  out.value = _createdContextPointer;
  return _contextNewResult.value;
}

void _fakeContextDelete(ffi.Pointer<bindings.TCOD_Context> context) {
  _deletedContext = context;
}

int _fakeContextPresent(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.TCOD_Console> console,
  ffi.Pointer<bindings.TCOD_ViewportOptions> viewport,
) {
  _capturedPresentArgs = (
    contextAddress: context.address,
    consoleAddress: console.address,
    viewportAddress: viewport.address,
  );
  _capturedViewportOptions = viewport == ffi.nullptr
      ? null
      : _CapturedViewportOptions(
          tcodVersion: viewport.ref.tcod_version,
          keepAspect: viewport.ref.keep_aspect,
          integerScaling: viewport.ref.integer_scaling,
          clearColorR: viewport.ref.clear_color.r,
          clearColorG: viewport.ref.clear_color.g,
          clearColorB: viewport.ref.clear_color.b,
          clearColorA: viewport.ref.clear_color.a,
          alignX: viewport.ref.align_x,
          alignY: viewport.ref.align_y,
        );
  if (_nextContextPresentErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _contextPresentResult.value;
}

int _fakeContextRecommendedConsoleSize(
  ffi.Pointer<bindings.TCOD_Context> context,
  double magnification,
  ffi.Pointer<ffi.Int> columns,
  ffi.Pointer<ffi.Int> rows,
) {
  _capturedRecommendedSizeArgs = (
    contextAddress: context.address,
    magnification: magnification,
  );
  if (_nextRecommendedConsoleSizeErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  columns.value = _recommendedConsoleSize.columns;
  rows.value = _recommendedConsoleSize.rows;
  return _recommendedConsoleSizeResult.value;
}

int _fakeContextGetRendererType(ffi.Pointer<bindings.TCOD_Context> context) {
  _capturedRendererTypeContext = context;
  return _rendererTypeResult;
}

int _fakeContextScreenPixelToTileDouble(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<ffi.Double> x,
  ffi.Pointer<ffi.Double> y,
) {
  _capturedScreenPixelDoubleArgs = (
    contextAddress: context.address,
    x: x.value,
    y: y.value,
  );
  if (_nextScreenPixelDoubleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  x.value = _screenPixelDoubleResult.x;
  y.value = _screenPixelDoubleResult.y;
  return _screenPixelDoubleError.value;
}

int _fakeContextScreenPixelToTileInt(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedScreenPixelIntArgs = (
    contextAddress: context.address,
    x: x.value,
    y: y.value,
  );
  if (_nextScreenPixelIntErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  x.value = _screenPixelIntResult.x;
  y.value = _screenPixelIntResult.y;
  return _screenPixelIntError.value;
}

int _fakeContextSaveScreenshot(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<ffi.Char> path,
) {
  _capturedSaveScreenshotArgs = (
    contextAddress: context.address,
    path: path == ffi.nullptr ? null : path.cast<pkg_ffi.Utf8>().toDartString(),
  );
  if (_nextSaveScreenshotErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _saveScreenshotError.value;
}

int _fakeContextChangeTileset(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.TCOD_Tileset> tileset,
) {
  _capturedChangeTilesetArgs = (
    contextAddress: context.address,
    tilesetAddress: tileset.address,
  );
  if (_nextChangeTilesetErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _changeTilesetError.value;
}

ffi.Pointer<bindings.SDL_Window> _fakeContextGetSdlWindow(
  ffi.Pointer<bindings.TCOD_Context> context,
) {
  _capturedGetSdlWindowContext = context;
  return _sdlWindowPointer;
}

int _fakeSdlGetWindowFlags(ffi.Pointer<bindings.SDL_Window> window) {
  return _sdlWindowFlags;
}

bool _fakeSdlSetWindowFullscreen(
  ffi.Pointer<bindings.SDL_Window> window,
  bool enabled,
) {
  _capturedSetFullscreenArgs = (
    windowAddress: window.address,
    enabled: enabled,
  );
  return _sdlSetFullscreenResult;
}

bool _fakeSdlSetWindowResizable(
  ffi.Pointer<bindings.SDL_Window> window,
  bool enabled,
) {
  _capturedSetResizableArgs = (windowAddress: window.address, enabled: enabled);
  return _sdlSetResizableResult;
}

bool _fakeSdlSetWindowBordered(
  ffi.Pointer<bindings.SDL_Window> window,
  bool enabled,
) {
  _capturedSetBorderedArgs = (windowAddress: window.address, enabled: enabled);
  return _sdlSetBorderedResult;
}

bool _fakeSdlSetWindowMouseGrab(
  ffi.Pointer<bindings.SDL_Window> window,
  bool enabled,
) {
  _capturedSetMouseGrabArgs = (windowAddress: window.address, enabled: enabled);
  return _sdlSetMouseGrabResult;
}

bool _fakeSdlShowWindow(ffi.Pointer<bindings.SDL_Window> window) {
  return _captureWindowAction('show', window);
}

bool _fakeSdlHideWindow(ffi.Pointer<bindings.SDL_Window> window) {
  return _captureWindowAction('hide', window);
}

bool _fakeSdlMaximizeWindow(ffi.Pointer<bindings.SDL_Window> window) {
  return _captureWindowAction('maximize', window);
}

bool _fakeSdlMinimizeWindow(ffi.Pointer<bindings.SDL_Window> window) {
  return _captureWindowAction('minimize', window);
}

bool _fakeSdlRestoreWindow(ffi.Pointer<bindings.SDL_Window> window) {
  return _captureWindowAction('restore', window);
}

bool _captureWindowAction(
  String action,
  ffi.Pointer<bindings.SDL_Window> window,
) {
  _capturedWindowActions.add((action: action, windowAddress: window.address));
  return _sdlWindowActionResult;
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
}

void _setFakeErrorMessage(String message) {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
  }

  _fakeErrorPointer = message
      .toNativeUtf8(allocator: pkg_ffi.calloc)
      .cast<ffi.Char>();
}

void _resetFakeState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }

  _createdContextPointer = ffi.nullptr;
  _capturedParams = null;
  _capturedArgv = <String>[];
  _deletedContext = null;
  _contextNewResult = bindings.TCOD_Error.TCOD_E_OK;
  _contextPresentResult = bindings.TCOD_Error.TCOD_E_OK;
  _nextContextNewErrorMessage = null;
  _nextContextPresentErrorMessage = null;
  _capturedPresentArgs = null;
  _capturedViewportOptions = null;
  _capturedRecommendedSizeArgs = null;
  _recommendedConsoleSize = (columns: 0, rows: 0);
  _recommendedConsoleSizeResult = bindings.TCOD_Error.TCOD_E_OK;
  _nextRecommendedConsoleSizeErrorMessage = null;
  _capturedRendererTypeContext = null;
  _rendererTypeResult = bindings.TCOD_renderer_t.TCOD_RENDERER_SDL2.value;
  _capturedScreenPixelDoubleArgs = null;
  _screenPixelDoubleResult = (x: 0, y: 0);
  _screenPixelDoubleError = bindings.TCOD_Error.TCOD_E_OK;
  _nextScreenPixelDoubleErrorMessage = null;
  _capturedScreenPixelIntArgs = null;
  _screenPixelIntResult = (x: 0, y: 0);
  _screenPixelIntError = bindings.TCOD_Error.TCOD_E_OK;
  _nextScreenPixelIntErrorMessage = null;
  _capturedSaveScreenshotArgs = null;
  _saveScreenshotError = bindings.TCOD_Error.TCOD_E_OK;
  _nextSaveScreenshotErrorMessage = null;
  _capturedChangeTilesetArgs = null;
  _changeTilesetError = bindings.TCOD_Error.TCOD_E_OK;
  _nextChangeTilesetErrorMessage = null;
  _sdlWindowPointer = ffi.nullptr;
  _sdlWindowFlags = 0;
  _capturedGetSdlWindowContext = null;
  _capturedSetFullscreenArgs = null;
  _capturedSetResizableArgs = null;
  _capturedSetBorderedArgs = null;
  _capturedSetMouseGrabArgs = null;
  _capturedWindowActions = <({String action, int windowAddress})>[];
  _sdlSetFullscreenResult = true;
  _sdlSetResizableResult = true;
  _sdlSetBorderedResult = true;
  _sdlSetMouseGrabResult = true;
  _sdlWindowActionResult = true;
}

final class _CapturedViewportOptions {
  const _CapturedViewportOptions({
    required this.tcodVersion,
    required this.keepAspect,
    required this.integerScaling,
    required this.clearColorR,
    required this.clearColorG,
    required this.clearColorB,
    required this.clearColorA,
    required this.alignX,
    required this.alignY,
  });

  final int tcodVersion;
  final bool keepAspect;
  final bool integerScaling;
  final int clearColorR;
  final int clearColorG;
  final int clearColorB;
  final int clearColorA;
  final double alignX;
  final double alignY;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is _CapturedViewportOptions &&
            other.tcodVersion == tcodVersion &&
            other.keepAspect == keepAspect &&
            other.integerScaling == integerScaling &&
            other.clearColorR == clearColorR &&
            other.clearColorG == clearColorG &&
            other.clearColorB == clearColorB &&
            other.clearColorA == clearColorA &&
            other.alignX == alignX &&
            other.alignY == alignY;
  }

  @override
  int get hashCode => Object.hash(
    tcodVersion,
    keepAspect,
    integerScaling,
    clearColorR,
    clearColorG,
    clearColorB,
    clearColorA,
    alignX,
    alignY,
  );

  @override
  String toString() {
    return '_CapturedViewportOptions('
        'tcodVersion: $tcodVersion, '
        'keepAspect: $keepAspect, '
        'integerScaling: $integerScaling, '
        'clearColorR: $clearColorR, '
        'clearColorG: $clearColorG, '
        'clearColorB: $clearColorB, '
        'clearColorA: $clearColorA, '
        'alignX: $alignX, '
        'alignY: $alignY'
        ')';
  }
}

final class _CapturedContextParams {
  const _CapturedContextParams({
    required this.windowX,
    required this.windowY,
    required this.pixelWidth,
    required this.pixelHeight,
    required this.columns,
    required this.rows,
    required this.rendererType,
    required this.tilesetAddress,
    required this.vsync,
    required this.sdlWindowFlags,
    required this.windowTitle,
    required this.argc,
    required this.argvIsNull,
    required this.cliOutputIsNull,
    required this.cliUserdataIsNull,
    required this.windowXyDefined,
    required this.consoleAddress,
  });

  final int windowX;
  final int windowY;
  final int pixelWidth;
  final int pixelHeight;
  final int columns;
  final int rows;
  final int rendererType;
  final int tilesetAddress;
  final int vsync;
  final int sdlWindowFlags;
  final String windowTitle;
  final int argc;
  final bool argvIsNull;
  final bool cliOutputIsNull;
  final bool cliUserdataIsNull;
  final bool windowXyDefined;
  final int consoleAddress;
}
