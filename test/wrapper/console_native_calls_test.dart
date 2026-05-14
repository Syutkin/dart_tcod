import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/color/src/tcod_color.dart' as color_internal;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ConsoleNewNative =
    ffi.Pointer<bindings.TCOD_Console> Function(ffi.Int, ffi.Int);
typedef _ConsoleDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _ConsoleClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _ConsolePutRgbNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.UnsignedInt,
    );
typedef _ConsoleGetCharNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Console>, ffi.Int, ffi.Int);
typedef _ConsoleGetCharColorNative =
    bindings.TCOD_ColorRGB Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
    );
typedef _ConsolePrintnNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Char>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.UnsignedInt,
      ffi.UnsignedInt,
    );
typedef _ConsolePrintnRectNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Char>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.UnsignedInt,
      ffi.UnsignedInt,
    );
typedef _ConsoleGetHeightRectNNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Char>,
    );
typedef _ConsoleDrawRectRgbNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.UnsignedInt,
    );
typedef _ConsoleDrawFrameRgbNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.Pointer<bindings.TCOD_ColorRGB>,
      ffi.UnsignedInt,
      ffi.Bool,
    );
typedef _ConsoleRectNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
      ffi.UnsignedInt,
    );
typedef _ConsoleLineNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.UnsignedInt,
    );
typedef _ConsoleBlitNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Float,
      ffi.Float,
    );
typedef _ConsoleBlitKeyColorNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Float,
      ffi.Float,
      ffi.Pointer<bindings.TCOD_color_t>,
    );
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Console> _createdConsolePointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Console>? _deletedConsole;
ffi.Pointer<bindings.TCOD_Console>? _clearedConsole;
({
  int x,
  int y,
  int codePoint,
  TcodColor? foreground,
  TcodColor? background,
  int flag,
})?
_capturedPutRgbArgs;
({int x, int y})? _capturedGetCharArgs;
({int x, int y})? _capturedGetForegroundArgs;
({int x, int y})? _capturedGetBackgroundArgs;
final List<
  ({
    int x,
    int y,
    int n,
    String text,
    TcodColor? foreground,
    TcodColor? background,
    int flag,
    int alignment,
  })
>
_capturedPrintnCalls = [];
({
  int x,
  int y,
  int width,
  int height,
  int n,
  String text,
  TcodColor? foreground,
  TcodColor? background,
  int flag,
  int alignment,
})?
_capturedPrintnRectArgs;
({int x, int y, int width, int height, int n, String text})?
_capturedGetHeightRectArgs;
({
  int x,
  int y,
  int width,
  int height,
  int codePoint,
  TcodColor? foreground,
  TcodColor? background,
  int flag,
})?
_capturedDrawRectArgs;
({
  int x,
  int y,
  int width,
  int height,
  bool decorationWasNull,
  List<int>? decoration,
  TcodColor? foreground,
  TcodColor? background,
  int flag,
  bool clear,
})?
_capturedDrawFrameArgs;
({int x, int y, int width, int height, bool clear, int flag})?
_capturedRectArgs;
({int x, int y, int length, int flag})? _capturedHLineArgs;
({int x, int y, int length, int flag})? _capturedVLineArgs;
({
  int sourceAddress,
  int destinationAddress,
  int sourceX,
  int sourceY,
  int width,
  int height,
  int destinationX,
  int destinationY,
  double foregroundAlpha,
  double backgroundAlpha,
})?
_capturedBlitArgs;
({
  int sourceAddress,
  int destinationAddress,
  int sourceX,
  int sourceY,
  int width,
  int height,
  int destinationX,
  int destinationY,
  double foregroundAlpha,
  double backgroundAlpha,
  TcodColor keyColor,
})?
_capturedBlitKeyColorArgs;
String? _nextConsoleErrorMessage;
int _nextPrintnResult = bindings.TCOD_Error.TCOD_E_OK.value;
int _nextPrintnRectResult = 0;
int _nextGetHeightRectResult = 0;
int _nextDrawRectResult = bindings.TCOD_Error.TCOD_E_OK.value;
int _nextDrawFrameResult = bindings.TCOD_Error.TCOD_E_OK.value;
int _nextGetCharResult = 0;
final _nextForegroundColor = ffi.Struct.create<bindings.TCOD_ColorRGB>();
final _nextBackgroundColor = ffi.Struct.create<bindings.TCOD_ColorRGB>();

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

    test('setChar routes to TCOD_console_put_rgb with only a character', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x804,
      );

      calls.setChar(consolePointer, 1, 2, 65);

      expect(_capturedPutRgbArgs, (
        x: 1,
        y: 2,
        codePoint: 65,
        foreground: null,
        background: null,
        flag: bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value,
      ));
    });

    test('setForeground routes RGB color to TCOD_console_put_rgb', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x805,
      );
      const color = TcodColor(r: 10, g: 20, b: 30);

      calls.setForeground(consolePointer, 3, 4, color);

      expect(_capturedPutRgbArgs, (
        x: 3,
        y: 4,
        codePoint: 0,
        foreground: color,
        background: null,
        flag: bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value,
      ));
    });

    test('setForeground rejects invalid color channels before FFI', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x805,
      );
      final color = color_internal.createUncheckedTcodColorForTest(
        r: 10,
        g: -1,
        b: 30,
      );

      expect(
        () => calls.setForeground(consolePointer, 3, 4, color),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'color.g'),
        ),
      );
      expect(_capturedPutRgbArgs, isNull);
    });

    test('setBackground routes RGB color to TCOD_console_put_rgb', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x806,
      );
      const color = TcodColor(r: 40, g: 50, b: 60);

      calls.setBackground(consolePointer, 5, 6, color);

      expect(_capturedPutRgbArgs, (
        x: 5,
        y: 6,
        codePoint: 0,
        foreground: null,
        background: color,
        flag: bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value,
      ));
    });

    test('putCharEx routes colors to TCOD_console_put_rgb', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x807,
      );
      const foreground = TcodColor(r: 1, g: 2, b: 3);
      const background = TcodColor(r: 4, g: 5, b: 6);

      calls.putCharEx(consolePointer, 7, 8, 66, foreground, background);

      expect(_capturedPutRgbArgs, (
        x: 7,
        y: 8,
        codePoint: 66,
        foreground: foreground,
        background: background,
        flag: bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value,
      ));
    });

    test('query helpers route to TCOD_console_get_char functions', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x808,
      );
      _nextGetCharResult = 65;
      _nextForegroundColor
        ..r = 1
        ..g = 2
        ..b = 3;
      _nextBackgroundColor
        ..r = 4
        ..g = 5
        ..b = 6;

      expect(calls.getChar(consolePointer, 1, 2), 65);
      expect(
        calls.getForeground(consolePointer, 3, 4),
        const TcodColor(r: 1, g: 2, b: 3),
      );
      expect(
        calls.getBackground(consolePointer, 5, 6),
        const TcodColor(r: 4, g: 5, b: 6),
      );

      expect(_capturedGetCharArgs, (x: 1, y: 2));
      expect(_capturedGetForegroundArgs, (x: 3, y: 4));
      expect(_capturedGetBackgroundArgs, (x: 5, y: 6));
    });

    test(
      'print routes UTF-8 text, colors, and options to TCOD_console_printn',
      () {
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x808,
        );
        const foreground = TcodColor(r: 11, g: 22, b: 33);
        const background = TcodColor(r: 44, g: 55, b: 66);

        calls.print(
          consolePointer,
          9,
          10,
          '€a',
          foreground: foreground,
          background: background,
          alignment: TcodTextAlignment.right,
          backgroundFlag: TcodBackgroundFlag.overlay,
        );

        expect(_capturedPrintnCalls, [
          (
            x: 9,
            y: 10,
            n: 4,
            text: '€a',
            foreground: foreground,
            background: background,
            flag: TcodBackgroundFlag.overlay.value,
            alignment: TcodTextAlignment.right.value,
          ),
        ]);
      },
    );

    test('print rejects invalid optional colors before FFI', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x808,
      );
      final background = color_internal.createUncheckedTcodColorForTest(
        r: 44,
        g: 300,
        b: 66,
      );

      expect(
        () =>
            calls.print(consolePointer, 9, 10, 'text', background: background),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'background.g',
          ),
        ),
      );
      expect(_capturedPrintnCalls, isEmpty);
    });

    test('print converts native failures into TcodNativeException', () {
      _nextConsoleErrorMessage = 'Malformed UTF-8.';
      _nextPrintnResult = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT.value;
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x809,
      );

      expect(
        () => calls.print(consolePointer, 1, 2, 'bad'),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_console_printn',
              )
              .having((error) => error.errorCode, 'errorCode', -2)
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Malformed UTF-8.',
              ),
        ),
      );
    });

    test(
      'printRect routes UTF-8 text, colors, and options to TCOD_console_printn_rect',
      () {
        _nextPrintnRectResult = 6;
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x80A,
        );

        final result = calls.printRect(
          consolePointer,
          1,
          2,
          30,
          10,
          '€a',
          alignment: TcodTextAlignment.center,
          backgroundFlag: TcodBackgroundFlag.add,
        );

        expect(result, 6);
        expect(_capturedPrintnRectArgs, isNotNull);
        expect(_capturedPrintnRectArgs!.n, 4);
        expect(_capturedPrintnRectArgs!.text, '€a');
        expect(
          _capturedPrintnRectArgs!.alignment,
          TcodTextAlignment.center.value,
        );
        expect(_capturedPrintnRectArgs!.flag, TcodBackgroundFlag.add.value);
      },
    );

    test(
      'printRect converts negative native returns into TcodNativeException',
      () {
        _nextConsoleErrorMessage = 'Rect print failed.';
        _nextPrintnRectResult = -3;
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x80B,
        );

        expect(
          () => calls.printRect(consolePointer, 0, 0, 10, 5, 'text'),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_console_printn_rect',
                )
                .having((error) => error.errorCode, 'errorCode', -3),
          ),
        );
      },
    );

    test(
      'getHeightRect routes UTF-8 text to TCOD_console_get_height_rect_n',
      () {
        _nextGetHeightRectResult = 9;
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x80C,
        );

        final result = calls.getHeightRect(consolePointer, 2, 3, 40, 0, '€a');

        expect(result, 9);
        expect(_capturedGetHeightRectArgs, (
          x: 2,
          y: 3,
          width: 40,
          height: 0,
          n: 4,
          text: '€a',
        ));
      },
    );

    test(
      'getHeightRect converts negative native returns into TcodNativeException',
      () {
        _nextConsoleErrorMessage = 'Height check failed.';
        _nextGetHeightRectResult = -1;
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x80D,
        );

        expect(
          () => calls.getHeightRect(consolePointer, 0, 0, 10, 5, 'text'),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_console_get_height_rect_n',
                )
                .having((error) => error.errorCode, 'errorCode', -1),
          ),
        );
      },
    );

    test('drawRect routes options to TCOD_console_draw_rect_rgb', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x80E,
      );
      const foreground = TcodColor(r: 7, g: 8, b: 9);

      calls.drawRect(
        consolePointer,
        4,
        5,
        6,
        7,
        codePoint: 35,
        foreground: foreground,
        backgroundFlag: TcodBackgroundFlag.screen,
      );

      expect(_capturedDrawRectArgs, (
        x: 4,
        y: 5,
        width: 6,
        height: 7,
        codePoint: 35,
        foreground: foreground,
        background: null,
        flag: TcodBackgroundFlag.screen.value,
      ));
    });

    test('drawRect rejects invalid optional colors before FFI', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x80E,
      );
      final foreground = color_internal.createUncheckedTcodColorForTest(
        r: 7,
        g: 8,
        b: -1,
      );

      expect(
        () =>
            calls.drawRect(consolePointer, 4, 5, 6, 7, foreground: foreground),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'foreground.b',
          ),
        ),
      );
      expect(_capturedDrawRectArgs, isNull);
    });

    test('drawRect converts native failures into TcodNativeException', () {
      _nextConsoleErrorMessage = 'Draw rect failed.';
      _nextDrawRectResult = bindings.TCOD_Error.TCOD_E_ERROR.value;
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x80F,
      );

      expect(
        () => calls.drawRect(consolePointer, 1, 2, 3, 4),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_console_draw_rect_rgb',
          ),
        ),
      );
    });

    test(
      'drawFrame routes to draw_frame_rgb then printn for the centered title',
      () {
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x810,
        );
        const foreground = TcodColor(r: 90, g: 91, b: 92);
        const background = TcodColor(r: 10, g: 11, b: 12);

        calls.drawFrame(
          consolePointer,
          2,
          3,
          12,
          8,
          title: 'Title',
          foreground: foreground,
          background: background,
          backgroundFlag: TcodBackgroundFlag.lighten,
          clear: false,
        );

        expect(_capturedDrawFrameArgs, (
          x: 2,
          y: 3,
          width: 12,
          height: 8,
          decorationWasNull: true,
          decoration: null,
          foreground: foreground,
          background: background,
          flag: TcodBackgroundFlag.lighten.value,
          clear: false,
        ));
        expect(_capturedPrintnCalls, hasLength(1));
        expect(_capturedPrintnCalls.single, (
          x: 8,
          y: 3,
          n: 5,
          text: 'Title',
          foreground: foreground,
          background: background,
          flag: TcodBackgroundFlag.lighten.value,
          alignment: TcodTextAlignment.center.value,
        ));
      },
    );

    test('drawFrame routes custom decoration to draw_frame_rgb', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x811,
      );
      final decoration = TcodFrameDecoration(
        topLeft: 48,
        top: 49,
        topRight: 50,
        left: 51,
        fill: 52,
        right: 53,
        bottomLeft: 54,
        bottom: 55,
        bottomRight: 56,
      );

      calls.drawFrame(consolePointer, 1, 2, 3, 4, decoration: decoration);

      expect(_capturedDrawFrameArgs, isNotNull);
      expect(_capturedDrawFrameArgs!.x, 1);
      expect(_capturedDrawFrameArgs!.y, 2);
      expect(_capturedDrawFrameArgs!.width, 3);
      expect(_capturedDrawFrameArgs!.height, 4);
      expect(_capturedDrawFrameArgs!.decorationWasNull, isFalse);
      expect(_capturedDrawFrameArgs!.decoration, <int>[
        48,
        49,
        50,
        51,
        52,
        53,
        54,
        55,
        56,
      ]);
      expect(_capturedDrawFrameArgs!.foreground, isNull);
      expect(_capturedDrawFrameArgs!.background, isNull);
      expect(_capturedDrawFrameArgs!.flag, TcodBackgroundFlag.set.value);
      expect(_capturedDrawFrameArgs!.clear, isTrue);
    });

    test('drawFrame skips title printing when title is empty', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x812,
      );

      calls.drawFrame(consolePointer, 1, 1, 10, 6, title: '');

      expect(_capturedDrawFrameArgs, isNotNull);
      expect(_capturedPrintnCalls, isEmpty);
    });

    test('legacy rect and line helpers route to TCOD_console functions', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x814,
      );

      calls.rect(
        consolePointer,
        1,
        2,
        3,
        4,
        clear: false,
        backgroundFlag: TcodBackgroundFlag.overlay,
      );
      calls.hLine(
        consolePointer,
        5,
        6,
        7,
        backgroundFlag: TcodBackgroundFlag.add,
      );
      calls.vLine(
        consolePointer,
        8,
        9,
        10,
        backgroundFlag: TcodBackgroundFlag.lighten,
      );

      expect(_capturedRectArgs, (
        x: 1,
        y: 2,
        width: 3,
        height: 4,
        clear: false,
        flag: TcodBackgroundFlag.overlay.value,
      ));
      expect(_capturedHLineArgs, (
        x: 5,
        y: 6,
        length: 7,
        flag: TcodBackgroundFlag.add.value,
      ));
      expect(_capturedVLineArgs, (
        x: 8,
        y: 9,
        length: 10,
        flag: TcodBackgroundFlag.lighten.value,
      ));
    });

    test(
      'drawFrame preserves title whitespace and truncates by frame width',
      () {
        final calls = TcodConsoleNativeCalls(_fakeBindings);
        final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
          0x813,
        );

        calls.drawFrame(consolePointer, 1, 1, 12, 6, title: '  Title  ');

        expect(_capturedPrintnCalls.single, (
          x: 7,
          y: 1,
          n: 9,
          text: '  Title  ',
          foreground: null,
          background: null,
          flag: TcodBackgroundFlag.set.value,
          alignment: TcodTextAlignment.center.value,
        ));

        _resetFakeState();
        calls.drawFrame(consolePointer, 1, 1, 9, 6, title: 'LongTitle');

        expect(_capturedPrintnCalls.single, (
          x: 5,
          y: 1,
          n: 7,
          text: 'LongTit',
          foreground: null,
          background: null,
          flag: TcodBackgroundFlag.set.value,
          alignment: TcodTextAlignment.center.value,
        ));

        _resetFakeState();
        calls.drawFrame(consolePointer, 1, 1, 10, 6, title: '   ');

        expect(_capturedPrintnCalls.single, (
          x: 6,
          y: 1,
          n: 3,
          text: '   ',
          foreground: null,
          background: null,
          flag: TcodBackgroundFlag.set.value,
          alignment: TcodTextAlignment.center.value,
        ));
      },
    );

    test('blit routes arguments to TCOD_console_blit', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final sourcePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x814,
      );
      final destinationPointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x914,
      );

      calls.blit(
        source: sourcePointer,
        destination: destinationPointer,
        sourceX: 1,
        sourceY: 2,
        width: 3,
        height: 4,
        destinationX: -5,
        destinationY: 6,
        foregroundAlpha: 0.75,
        backgroundAlpha: 0.25,
      );

      expect(_capturedBlitArgs, (
        sourceAddress: sourcePointer.address,
        destinationAddress: destinationPointer.address,
        sourceX: 1,
        sourceY: 2,
        width: 3,
        height: 4,
        destinationX: -5,
        destinationY: 6,
        foregroundAlpha: 0.75,
        backgroundAlpha: 0.25,
      ));
    });

    test('blitWithKeyColor routes arguments and key color', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final sourcePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x813,
      );
      final destinationPointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x913,
      );
      const keyColor = TcodColor(r: 11, g: 22, b: 33);

      calls.blitWithKeyColor(
        source: sourcePointer,
        destination: destinationPointer,
        sourceX: 7,
        sourceY: 8,
        width: 9,
        height: 10,
        destinationX: 11,
        destinationY: -12,
        foregroundAlpha: 0.5,
        backgroundAlpha: 1,
        keyColor: keyColor,
      );

      expect(_capturedBlitKeyColorArgs, (
        sourceAddress: sourcePointer.address,
        destinationAddress: destinationPointer.address,
        sourceX: 7,
        sourceY: 8,
        width: 9,
        height: 10,
        destinationX: 11,
        destinationY: -12,
        foregroundAlpha: 0.5,
        backgroundAlpha: 1,
        keyColor: keyColor,
      ));
    });

    test('blit rejects null source and destination pointers', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);
      final consolePointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x814,
      );

      expect(
        () => calls.blit(
          source: ffi.nullptr,
          destination: consolePointer,
          sourceX: 0,
          sourceY: 0,
          width: 1,
          height: 1,
          destinationX: 0,
          destinationY: 0,
          foregroundAlpha: 1,
          backgroundAlpha: 1,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.blitWithKeyColor(
          source: consolePointer,
          destination: ffi.nullptr,
          sourceX: 0,
          sourceY: 0,
          width: 1,
          height: 1,
          destinationX: 0,
          destinationY: 0,
          foregroundAlpha: 1,
          backgroundAlpha: 1,
          keyColor: const TcodColor(r: 1, g: 2, b: 3),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('query and legacy drawing helpers reject null console pointers', () {
      final calls = TcodConsoleNativeCalls(_fakeBindings);

      expect(
        () => calls.getChar(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.getForeground(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.getBackground(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.rect(ffi.nullptr, 0, 0, 1, 1),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.hLine(ffi.nullptr, 0, 0, 1),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.vLine(ffi.nullptr, 0, 0, 1),
        throwsA(isA<ArgumentError>()),
      );

      expect(_capturedGetCharArgs, isNull);
      expect(_capturedGetForegroundArgs, isNull);
      expect(_capturedGetBackgroundArgs, isNull);
      expect(_capturedRectArgs, isNull);
      expect(_capturedHLineArgs, isNull);
      expect(_capturedVLineArgs, isNull);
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
    'TCOD_console_put_rgb' => ffi.Pointer.fromFunction<_ConsolePutRgbNative>(
      _fakeConsolePutRgb,
    ).cast<T>(),
    'TCOD_console_get_char' => ffi.Pointer.fromFunction<_ConsoleGetCharNative>(
      _fakeConsoleGetChar,
      -1,
    ).cast<T>(),
    'TCOD_console_get_char_foreground' =>
      ffi.Pointer.fromFunction<_ConsoleGetCharColorNative>(
        _fakeConsoleGetCharForeground,
      ).cast<T>(),
    'TCOD_console_get_char_background' =>
      ffi.Pointer.fromFunction<_ConsoleGetCharColorNative>(
        _fakeConsoleGetCharBackground,
      ).cast<T>(),
    'TCOD_console_printn' => ffi.Pointer.fromFunction<_ConsolePrintnNative>(
      _fakeConsolePrintn,
      -1,
    ).cast<T>(),
    'TCOD_console_printn_rect' =>
      ffi.Pointer.fromFunction<_ConsolePrintnRectNative>(
        _fakeConsolePrintnRect,
        -1,
      ).cast<T>(),
    'TCOD_console_get_height_rect_n' =>
      ffi.Pointer.fromFunction<_ConsoleGetHeightRectNNative>(
        _fakeConsoleGetHeightRectN,
        -1,
      ).cast<T>(),
    'TCOD_console_draw_rect_rgb' =>
      ffi.Pointer.fromFunction<_ConsoleDrawRectRgbNative>(
        _fakeConsoleDrawRectRgb,
        -1,
      ).cast<T>(),
    'TCOD_console_draw_frame_rgb' =>
      ffi.Pointer.fromFunction<_ConsoleDrawFrameRgbNative>(
        _fakeConsoleDrawFrameRgb,
        -1,
      ).cast<T>(),
    'TCOD_console_rect' => ffi.Pointer.fromFunction<_ConsoleRectNative>(
      _fakeConsoleRect,
    ).cast<T>(),
    'TCOD_console_hline' => ffi.Pointer.fromFunction<_ConsoleLineNative>(
      _fakeConsoleHLine,
    ).cast<T>(),
    'TCOD_console_vline' => ffi.Pointer.fromFunction<_ConsoleLineNative>(
      _fakeConsoleVLine,
    ).cast<T>(),
    'TCOD_console_blit' => ffi.Pointer.fromFunction<_ConsoleBlitNative>(
      _fakeConsoleBlit,
    ).cast<T>(),
    'TCOD_console_blit_key_color' =>
      ffi.Pointer.fromFunction<_ConsoleBlitKeyColorNative>(
        _fakeConsoleBlitKeyColor,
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

void _fakeConsolePutRgb(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int codePoint,
  ffi.Pointer<bindings.TCOD_color_t> foreground,
  ffi.Pointer<bindings.TCOD_color_t> background,
  int flag,
) {
  _capturedPutRgbArgs = (
    x: x,
    y: y,
    codePoint: codePoint,
    foreground: _readColor(foreground),
    background: _readColor(background),
    flag: flag,
  );
}

int _fakeConsoleGetChar(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
) {
  _capturedGetCharArgs = (x: x, y: y);
  return _nextGetCharResult;
}

bindings.TCOD_ColorRGB _fakeConsoleGetCharForeground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
) {
  _capturedGetForegroundArgs = (x: x, y: y);
  return _nextForegroundColor;
}

bindings.TCOD_ColorRGB _fakeConsoleGetCharBackground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
) {
  _capturedGetBackgroundArgs = (x: x, y: y);
  return _nextBackgroundColor;
}

int _fakeConsolePrintn(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int n,
  ffi.Pointer<ffi.Char> text,
  ffi.Pointer<bindings.TCOD_ColorRGB> foreground,
  ffi.Pointer<bindings.TCOD_ColorRGB> background,
  int flag,
  int alignment,
) {
  _capturedPrintnCalls.add((
    x: x,
    y: y,
    n: n,
    text: text.cast<pkg_ffi.Utf8>().toDartString(),
    foreground: _readColor(foreground),
    background: _readColor(background),
    flag: flag,
    alignment: alignment,
  ));
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextPrintnResult;
}

int _fakeConsolePrintnRect(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  int n,
  ffi.Pointer<ffi.Char> text,
  ffi.Pointer<bindings.TCOD_ColorRGB> foreground,
  ffi.Pointer<bindings.TCOD_ColorRGB> background,
  int flag,
  int alignment,
) {
  _capturedPrintnRectArgs = (
    x: x,
    y: y,
    width: width,
    height: height,
    n: n,
    text: text.cast<pkg_ffi.Utf8>().toDartString(),
    foreground: _readColor(foreground),
    background: _readColor(background),
    flag: flag,
    alignment: alignment,
  );
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextPrintnRectResult;
}

int _fakeConsoleGetHeightRectN(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  int n,
  ffi.Pointer<ffi.Char> text,
) {
  _capturedGetHeightRectArgs = (
    x: x,
    y: y,
    width: width,
    height: height,
    n: n,
    text: text.cast<pkg_ffi.Utf8>().toDartString(),
  );
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextGetHeightRectResult;
}

int _fakeConsoleDrawRectRgb(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  int codePoint,
  ffi.Pointer<bindings.TCOD_color_t> foreground,
  ffi.Pointer<bindings.TCOD_color_t> background,
  int flag,
) {
  _capturedDrawRectArgs = (
    x: x,
    y: y,
    width: width,
    height: height,
    codePoint: codePoint,
    foreground: _readColor(foreground),
    background: _readColor(background),
    flag: flag,
  );
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextDrawRectResult;
}

int _fakeConsoleDrawFrameRgb(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  ffi.Pointer<ffi.Int> decoration,
  ffi.Pointer<bindings.TCOD_ColorRGB> foreground,
  ffi.Pointer<bindings.TCOD_ColorRGB> background,
  int flag,
  bool clear,
) {
  _capturedDrawFrameArgs = (
    x: x,
    y: y,
    width: width,
    height: height,
    decorationWasNull: decoration == ffi.nullptr,
    decoration: decoration == ffi.nullptr
        ? null
        : List<int>.generate(9, (index) => decoration[index]),
    foreground: _readColor(foreground),
    background: _readColor(background),
    flag: flag,
    clear: clear,
  );
  if (_nextConsoleErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextDrawFrameResult;
}

void _fakeConsoleRect(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int width,
  int height,
  bool clear,
  int flag,
) {
  _capturedRectArgs = (
    x: x,
    y: y,
    width: width,
    height: height,
    clear: clear,
    flag: flag,
  );
}

void _fakeConsoleHLine(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int length,
  int flag,
) {
  _capturedHLineArgs = (x: x, y: y, length: length, flag: flag);
}

void _fakeConsoleVLine(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int length,
  int flag,
) {
  _capturedVLineArgs = (x: x, y: y, length: length, flag: flag);
}

void _fakeConsoleBlit(
  ffi.Pointer<bindings.TCOD_Console> source,
  int sourceX,
  int sourceY,
  int width,
  int height,
  ffi.Pointer<bindings.TCOD_Console> destination,
  int destinationX,
  int destinationY,
  double foregroundAlpha,
  double backgroundAlpha,
) {
  _capturedBlitArgs = (
    sourceAddress: source.address,
    destinationAddress: destination.address,
    sourceX: sourceX,
    sourceY: sourceY,
    width: width,
    height: height,
    destinationX: destinationX,
    destinationY: destinationY,
    foregroundAlpha: foregroundAlpha,
    backgroundAlpha: backgroundAlpha,
  );
}

void _fakeConsoleBlitKeyColor(
  ffi.Pointer<bindings.TCOD_Console> source,
  int sourceX,
  int sourceY,
  int width,
  int height,
  ffi.Pointer<bindings.TCOD_Console> destination,
  int destinationX,
  int destinationY,
  double foregroundAlpha,
  double backgroundAlpha,
  ffi.Pointer<bindings.TCOD_color_t> keyColor,
) {
  _capturedBlitKeyColorArgs = (
    sourceAddress: source.address,
    destinationAddress: destination.address,
    sourceX: sourceX,
    sourceY: sourceY,
    width: width,
    height: height,
    destinationX: destinationX,
    destinationY: destinationY,
    foregroundAlpha: foregroundAlpha,
    backgroundAlpha: backgroundAlpha,
    keyColor: _readColor(keyColor)!,
  );
}

TcodColor? _readColor<T extends ffi.NativeType>(ffi.Pointer<T> colorPointer) {
  if (colorPointer == ffi.nullptr) {
    return null;
  }

  final color = colorPointer.cast<bindings.TCOD_ColorRGB>().ref;
  return TcodColor(r: color.r, g: color.g, b: color.b);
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
  _capturedPutRgbArgs = null;
  _capturedGetCharArgs = null;
  _capturedGetForegroundArgs = null;
  _capturedGetBackgroundArgs = null;
  _capturedPrintnCalls.clear();
  _capturedPrintnRectArgs = null;
  _capturedGetHeightRectArgs = null;
  _capturedDrawRectArgs = null;
  _capturedDrawFrameArgs = null;
  _capturedRectArgs = null;
  _capturedHLineArgs = null;
  _capturedVLineArgs = null;
  _capturedBlitArgs = null;
  _capturedBlitKeyColorArgs = null;
  _nextConsoleErrorMessage = null;
  _nextPrintnResult = bindings.TCOD_Error.TCOD_E_OK.value;
  _nextPrintnRectResult = 0;
  _nextGetHeightRectResult = 0;
  _nextDrawRectResult = bindings.TCOD_Error.TCOD_E_OK.value;
  _nextDrawFrameResult = bindings.TCOD_Error.TCOD_E_OK.value;
  _nextGetCharResult = 0;
  _nextForegroundColor
    ..r = 0
    ..g = 0
    ..b = 0;
  _nextBackgroundColor
    ..r = 0
    ..g = 0
    ..b = 0;
}
