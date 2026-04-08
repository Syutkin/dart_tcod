import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ConsoleNewNative =
    ffi.Pointer<bindings.TCOD_Console> Function(ffi.Int, ffi.Int);
typedef _ConsoleDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Console> _createdConsolePointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Console>? _deletedConsole;
String? _nextConsoleErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodConsoleNativeCalls', () {
    test(
      'createConsole uses only TCOD_console_new and returns the pointer',
      () {
        _createdConsolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x801,
        );
        final calls = TcodConsoleNativeCalls(_fakeBindings);

        final console = calls.createConsole(width: 80, height: 25);

        expect(console.address, 0x801);
        expect(_capturedCreateArgs, isNotNull);
        expect(_capturedCreateArgs!.width, 80);
        expect(_capturedCreateArgs!.height, 25);
      },
    );

    test(
      'createConsole converts a null pointer return into TcodNativeException',
      () {
        _nextConsoleErrorMessage = 'Could not allocate console.';
        final calls = TcodConsoleNativeCalls(_fakeBindings);

        expect(
          () => calls.createConsole(width: 80, height: 25),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.operation,
                  'operation',
                  'create console',
                )
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_console_new',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not allocate console.',
                ),
          ),
        );
      },
    );

    test('deleteConsole routes to TCOD_console_delete', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x802,
      );

      calls.deleteConsole(consolePointer);

      expect(_deletedConsole?.address, consolePointer.address);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_console_new' => ffi.Pointer.fromFunction<_ConsoleNewNative>(
      _fakeConsoleNew,
    ).cast<T>(),
    'TCOD_console_delete' => ffi.Pointer.fromFunction<_ConsoleDeleteNative>(
      _fakeConsoleDelete,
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

ffi.Pointer<bindings.TCOD_Console> _fakeConsoleNew(int width, int height) {
  _capturedCreateArgs = (width: width, height: height);
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdConsolePointer;
}

void _fakeConsoleDelete(ffi.Pointer<bindings.TCOD_Console> console) {
  _deletedConsole = console;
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

  _createdConsolePointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedConsole = null;
  _nextConsoleErrorMessage = null;
}
