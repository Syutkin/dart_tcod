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
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Context> _createdContextPointer = ffi.nullptr;
_CapturedContextParams? _capturedParams;
List<String> _capturedArgv = <String>[];
ffi.Pointer<bindings.TCOD_Context>? _deletedContext;
bindings.TCOD_Error _contextNewResult = bindings.TCOD_Error.TCOD_E_OK;
String? _nextContextNewErrorMessage;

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
      expect(_capturedParams!.windowXyDefined, 1);
      expect(_capturedParams!.pixelWidth, 320);
      expect(_capturedParams!.pixelHeight, 240);
      expect(_capturedParams!.tcodVersion, 0);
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
    tcodVersion: params.ref.tcod_version,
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
  _nextContextNewErrorMessage = null;
}

final class _CapturedContextParams {
  const _CapturedContextParams({
    required this.tcodVersion,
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

  final int tcodVersion;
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
  final int windowXyDefined;
  final int consoleAddress;
}
