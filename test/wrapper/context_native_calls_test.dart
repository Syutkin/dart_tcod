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
typedef _ContextGetSdlWindowNative =
    ffi.Pointer<bindings.SDL_Window> Function(
      ffi.Pointer<bindings.TCOD_Context>,
    );
typedef _SdlGetWindowFlagsNative =
    bindings.SDL_WindowFlags Function(ffi.Pointer<bindings.SDL_Window>);
typedef _SdlSetWindowFlagNative =
    ffi.Int Function(ffi.Pointer<bindings.SDL_Window>, ffi.Int);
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
ffi.Pointer<bindings.SDL_Window> _sdlWindowPointer = ffi.nullptr;
int _sdlWindowFlags = 0;
ffi.Pointer<bindings.TCOD_Context>? _capturedGetSdlWindowContext;
({int windowAddress, int enabled})? _capturedSetFullscreenArgs;
({int windowAddress, int enabled})? _capturedSetResizableArgs;
int _sdlSetFullscreenResult = 1;
int _sdlSetResizableResult = 1;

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

    test('fullscreen setter routes to SDL_SetWindowFullscreen', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x508,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x708);

      calls.setWindowFullscreen(context: contextPointer, fullscreen: true);

      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
      expect(_capturedSetFullscreenArgs, (windowAddress: 0x708, enabled: 1));
    });

    test('resizable setter routes to SDL_SetWindowResizable', () {
      final calls = TcodContextNativeCalls(_fakeBindings);
      final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
        0x509,
      );
      _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x709);

      calls.setWindowResizable(context: contextPointer, resizable: false);

      expect(_capturedGetSdlWindowContext?.address, contextPointer.address);
      expect(_capturedSetResizableArgs, (windowAddress: 0x709, enabled: 0));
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

    test(
      'fullscreen setter converts SDL failures into TcodNativeException',
      () {
        final calls = TcodContextNativeCalls(_fakeBindings);
        final contextPointer = ffi.Pointer<bindings.TCOD_Context>.fromAddress(
          0x50B,
        );
        _sdlWindowPointer = ffi.Pointer<bindings.SDL_Window>.fromAddress(0x70B);
        _sdlSetFullscreenResult = 0;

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
    'TCOD_context_get_sdl_window' =>
      ffi.Pointer.fromFunction<_ContextGetSdlWindowNative>(
        _fakeContextGetSdlWindow,
      ).cast<T>(),
    'SDL_GetWindowFlags' => ffi.Pointer.fromFunction<_SdlGetWindowFlagsNative>(
      _fakeSdlGetWindowFlags,
      0,
    ).cast<T>(),
    'SDL_SetWindowFullscreen' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowFullscreen,
        0,
      ).cast<T>(),
    'SDL_SetWindowResizable' =>
      ffi.Pointer.fromFunction<_SdlSetWindowFlagNative>(
        _fakeSdlSetWindowResizable,
        0,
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
  if (_nextContextPresentErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _contextPresentResult.value;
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

int _fakeSdlSetWindowFullscreen(
  ffi.Pointer<bindings.SDL_Window> window,
  int enabled,
) {
  _capturedSetFullscreenArgs = (
    windowAddress: window.address,
    enabled: enabled,
  );
  return _sdlSetFullscreenResult;
}

int _fakeSdlSetWindowResizable(
  ffi.Pointer<bindings.SDL_Window> window,
  int enabled,
) {
  _capturedSetResizableArgs = (windowAddress: window.address, enabled: enabled);
  return _sdlSetResizableResult;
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
  _sdlWindowPointer = ffi.nullptr;
  _sdlWindowFlags = 0;
  _capturedGetSdlWindowContext = null;
  _capturedSetFullscreenArgs = null;
  _capturedSetResizableArgs = null;
  _sdlSetFullscreenResult = 1;
  _sdlSetResizableResult = 1;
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
