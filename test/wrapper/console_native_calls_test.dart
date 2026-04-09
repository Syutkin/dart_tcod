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
typedef _ConsoleClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _ConsoleSetCharNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _ConsoleSetForegroundNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
    );
typedef _ConsoleSetBackgroundNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
      ffi.Int,
    );
typedef _ConsolePutCharExNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
      bindings.TCOD_color_t,
    );
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Console> _createdConsolePointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Console>? _deletedConsole;
ffi.Pointer<bindings.TCOD_Console>? _clearedConsole;
({int x, int y, int codePoint})? _capturedSetCharArgs;
({int x, int y, TcodColor color})? _capturedForegroundArgs;
({int x, int y, TcodColor color, int flag})? _capturedBackgroundArgs;
({int x, int y, int codePoint, TcodColor foreground, TcodColor background})?
_capturedPutCharExArgs;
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

    test('clearConsole routes to TCOD_console_clear', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x803,
      );

      calls.clearConsole(consolePointer);

      expect(_clearedConsole?.address, consolePointer.address);
    });

    test('setChar routes to TCOD_console_set_char', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x804,
      );

      calls.setChar(consolePointer, 1, 2, 65);

      expect(_capturedSetCharArgs, (x: 1, y: 2, codePoint: 65));
    });

    test(
      'setForeground routes RGB color to TCOD_console_set_char_foreground',
      () {
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x805,
        );
        const color = TcodColor(r: 10, g: 20, b: 30);

        calls.setForeground(consolePointer, 3, 4, color);

        expect(_capturedForegroundArgs, (x: 3, y: 4, color: color));
      },
    );

    test('setBackground always uses TCOD_BKGND_SET', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x806,
      );
      const color = TcodColor(r: 40, g: 50, b: 60);

      calls.setBackground(consolePointer, 5, 6, color);

      expect(_capturedBackgroundArgs, (
        x: 5,
        y: 6,
        color: color,
        flag: bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value,
      ));
    });

    test('putCharEx routes colors to TCOD_console_put_char_ex', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x807,
      );
      const foreground = TcodColor(r: 1, g: 2, b: 3);
      const background = TcodColor(r: 4, g: 5, b: 6);

      calls.putCharEx(consolePointer, 7, 8, 66, foreground, background);

      expect(_capturedPutCharExArgs, (
        x: 7,
        y: 8,
        codePoint: 66,
        foreground: foreground,
        background: background,
      ));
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
    'TCOD_console_clear' => ffi.Pointer.fromFunction<_ConsoleClearNative>(
      _fakeConsoleClear,
    ).cast<T>(),
    'TCOD_console_set_char' => ffi.Pointer.fromFunction<_ConsoleSetCharNative>(
      _fakeConsoleSetChar,
    ).cast<T>(),
    'TCOD_console_set_char_foreground' =>
      ffi.Pointer.fromFunction<_ConsoleSetForegroundNative>(
        _fakeConsoleSetForeground,
      ).cast<T>(),
    'TCOD_console_set_char_background' =>
      ffi.Pointer.fromFunction<_ConsoleSetBackgroundNative>(
        _fakeConsoleSetBackground,
      ).cast<T>(),
    'TCOD_console_put_char_ex' =>
      ffi.Pointer.fromFunction<_ConsolePutCharExNative>(
        _fakeConsolePutCharEx,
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

void _fakeConsoleClear(ffi.Pointer<bindings.TCOD_Console> console) {
  _clearedConsole = console;
}

void _fakeConsoleSetChar(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int codePoint,
) {
  _capturedSetCharArgs = (x: x, y: y, codePoint: codePoint);
}

void _fakeConsoleSetForeground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  bindings.TCOD_color_t color,
) {
  _capturedForegroundArgs = (
    x: x,
    y: y,
    color: TcodColor(r: color.r, g: color.g, b: color.b),
  );
}

void _fakeConsoleSetBackground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  bindings.TCOD_color_t color,
  int flag,
) {
  _capturedBackgroundArgs = (
    x: x,
    y: y,
    color: TcodColor(r: color.r, g: color.g, b: color.b),
    flag: flag,
  );
}

void _fakeConsolePutCharEx(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int codePoint,
  bindings.TCOD_color_t foreground,
  bindings.TCOD_color_t background,
) {
  _capturedPutCharExArgs = (
    x: x,
    y: y,
    codePoint: codePoint,
    foreground: TcodColor(r: foreground.r, g: foreground.g, b: foreground.b),
    background: TcodColor(r: background.r, g: background.g, b: background.b),
  );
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
  _clearedConsole = null;
  _capturedSetCharArgs = null;
  _capturedForegroundArgs = null;
  _capturedBackgroundArgs = null;
  _capturedPutCharExArgs = null;
  _nextConsoleErrorMessage = null;
}
