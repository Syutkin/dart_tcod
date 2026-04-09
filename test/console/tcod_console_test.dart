import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/color/src/tcod_color.dart' as color_internal;
import 'package:dart_tcod/src/console/src/tcod_console.dart' as internal;
import 'package:test/test.dart';

void main() {
  group('TcodConsole', () {
    test('is available from the public package entrypoint', () {
      final console = internal.createTcodConsoleForTest(
        width: 80,
        height: 25,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x901),
        deleteNativeConsole: (_) {},
      );

      expect(console, isA<TcodConsole>());
      expect(console.width, 80);
      expect(console.height, 25);
      expect(TcodTextAlignment.center, isA<TcodTextAlignment>());
      expect(TcodBackgroundFlag.overlay, isA<TcodBackgroundFlag>());
    });

    test('test seam preserves dimensions and dispose calls cleanup once', () {
      final createdPointer = ffi.Pointer<bindings.TCOD_Console>.fromAddress(
        0x902,
      );
      ffi.Pointer<bindings.TCOD_Console>? deletedPointer;
      var deleteCalls = 0;

      final console = internal.createTcodConsoleForTest(
        width: 100,
        height: 40,
        createNativeConsole: ({required int width, required int height}) =>
            createdPointer,
        deleteNativeConsole: (nativeConsole) {
          deleteCalls++;
          deletedPointer = nativeConsole;
        },
      );

      expect(console.width, 100);
      expect(console.height, 40);

      console.dispose();
      console.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, createdPointer.address);
    });

    test('create mapping forwards width and height to native create', () {
      _CapturedCreateArgs? captured;

      final console = internal.createTcodConsoleForTest(
        width: 120,
        height: 50,
        createNativeConsole: ({required int width, required int height}) {
          captured = _CapturedCreateArgs(width: width, height: height);
          return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x903);
        },
        deleteNativeConsole: (_) {},
      );

      expect(console.width, 120);
      expect(console.height, 50);
      expect(captured, isNotNull);
      expect(captured!.width, 120);
      expect(captured!.height, 50);
    });

    test('rejects non-positive width and height before native create', () {
      var createCalls = 0;

      expect(
        () => internal.createTcodConsoleForTest(
          width: 0,
          height: 25,
          createNativeConsole: ({required int width, required int height}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x903);
          },
          deleteNativeConsole: (_) {},
        ),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'width')
              .having((error) => error.invalidValue, 'value', 0),
        ),
      );
      expect(createCalls, 0);

      expect(
        () => internal.createTcodConsoleForTest(
          width: 80,
          height: -1,
          createNativeConsole: ({required int width, required int height}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x903);
          },
          deleteNativeConsole: (_) {},
        ),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'height')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );
      expect(createCalls, 0);
    });

    test('native create failures are propagated unchanged', () {
      expect(
        () => internal.createTcodConsoleForTest(
          width: 80,
          height: 25,
          createNativeConsole: ({required int width, required int height}) {
            throw TcodNativeException(
              operation: 'create console',
              nativeSymbol: 'TCOD_console_new',
              nativeMessage: 'Allocation failed.',
            );
          },
          deleteNativeConsole: (_) {},
        ),
        throwsA(
          isA<TcodNativeException>()
              .having((error) => error.operation, 'operation', 'create console')
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_console_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Allocation failed.',
              ),
        ),
      );
    });

    test('draw and text methods route through injected callbacks', () {
      final calls = <Object>[];
      const foreground = TcodColor(r: 10, g: 20, b: 30);
      const background = TcodColor(r: 40, g: 50, b: 60);

      final console = internal.createTcodConsoleForTest(
        width: 80,
        height: 25,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x904),
        deleteNativeConsole: (_) {},
        clearNativeConsole: () => calls.add('clear'),
        setNativeChar: (x, y, codePoint) =>
            calls.add(('setChar', x, y, codePoint)),
        setNativeForeground: (x, y, color) =>
            calls.add(('setForeground', x, y, color)),
        setNativeBackground: (x, y, color) =>
            calls.add(('setBackground', x, y, color)),
        putNativeCharEx: (x, y, codePoint, foreground, background) =>
            calls.add(('putCharEx', x, y, codePoint, foreground, background)),
        printNativeText:
            (
              x,
              y,
              text, {
              foreground,
              background,
              alignment = TcodTextAlignment.left,
              backgroundFlag = TcodBackgroundFlag.set,
            }) => calls.add((
              'print',
              x,
              y,
              text,
              foreground,
              background,
              alignment,
              backgroundFlag,
            )),
        printRectNativeText:
            (
              x,
              y,
              width,
              height,
              text, {
              foreground,
              background,
              alignment = TcodTextAlignment.left,
              backgroundFlag = TcodBackgroundFlag.set,
            }) {
              calls.add((
                'printRect',
                x,
                y,
                width,
                height,
                text,
                foreground,
                background,
                alignment,
                backgroundFlag,
              ));
              return 7;
            },
        getHeightRectNativeText: (x, y, width, height, text) {
          calls.add(('getHeightRect', x, y, width, height, text));
          return 5;
        },
        drawNativeRect:
            (
              x,
              y,
              width,
              height, {
              codePoint = 0,
              foreground,
              background,
              backgroundFlag = TcodBackgroundFlag.set,
            }) => calls.add((
              'drawRect',
              x,
              y,
              width,
              height,
              codePoint,
              foreground,
              background,
              backgroundFlag,
            )),
        drawNativeFrame:
            (
              x,
              y,
              width,
              height, {
              title,
              foreground,
              background,
              backgroundFlag = TcodBackgroundFlag.set,
              clear = true,
            }) => calls.add((
              'drawFrame',
              x,
              y,
              width,
              height,
              title,
              foreground,
              background,
              backgroundFlag,
              clear,
            )),
      );

      console.clear();
      console.setChar(1, 2, 65);
      console.setForeground(3, 4, foreground);
      console.setBackground(5, 6, background);
      console.putCharEx(7, 8, 66, foreground, background);
      console.print(
        9,
        10,
        '',
        foreground: foreground,
        background: background,
        alignment: TcodTextAlignment.center,
        backgroundFlag: TcodBackgroundFlag.overlay,
      );
      expect(
        console.printRect(
          11,
          12,
          0,
          0,
          'text',
          foreground: foreground,
          background: background,
          alignment: TcodTextAlignment.right,
          backgroundFlag: TcodBackgroundFlag.add,
        ),
        7,
      );
      expect(console.getHeightRect(13, 14, 0, 3, 'height'), 5);
      console.drawRect(
        15,
        16,
        3,
        4,
        codePoint: 35,
        foreground: foreground,
        backgroundFlag: TcodBackgroundFlag.screen,
      );
      console.drawFrame(
        17,
        18,
        5,
        6,
        title: 'UI',
        foreground: foreground,
        background: background,
        backgroundFlag: TcodBackgroundFlag.lighten,
        clear: false,
      );

      expect(
        calls,
        equals(<Object>[
          'clear',
          ('setChar', 1, 2, 65),
          ('setForeground', 3, 4, foreground),
          ('setBackground', 5, 6, background),
          ('putCharEx', 7, 8, 66, foreground, background),
          (
            'print',
            9,
            10,
            '',
            foreground,
            background,
            TcodTextAlignment.center,
            TcodBackgroundFlag.overlay,
          ),
          (
            'printRect',
            11,
            12,
            0,
            0,
            'text',
            foreground,
            background,
            TcodTextAlignment.right,
            TcodBackgroundFlag.add,
          ),
          ('getHeightRect', 13, 14, 0, 3, 'height'),
          (
            'drawRect',
            15,
            16,
            3,
            4,
            35,
            foreground,
            null,
            TcodBackgroundFlag.screen,
          ),
          (
            'drawFrame',
            17,
            18,
            5,
            6,
            'UI',
            foreground,
            background,
            TcodBackgroundFlag.lighten,
            false,
          ),
        ]),
      );
    });

    test('print rejects out-of-bounds coordinates', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.print(-1, 0, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.print(80, 0, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.print(0, -1, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.print(0, 25, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );

      expect(calls, isEmpty);
    });

    test('printRect rejects out-of-bounds coordinates and negative sizes', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.printRect(-1, 0, 1, 1, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.printRect(0, -1, 1, 1, 'text'),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.printRect(0, 0, -1, 1, 'text'),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'width')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );
      expect(
        () => console.printRect(0, 0, 1, -1, 'text'),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'height')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );

      expect(calls, isEmpty);
    });

    test(
      'getHeightRect rejects out-of-bounds coordinates and negative sizes',
      () {
        final calls = <Object>[];
        final console = _createConsoleWithCapturedCalls(calls);

        expect(
          () => console.getHeightRect(-1, 0, 1, 1, 'text'),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
        );
        expect(
          () => console.getHeightRect(0, -1, 1, 1, 'text'),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
        );
        expect(
          () => console.getHeightRect(0, 0, -1, 1, 'text'),
          throwsA(
            isA<RangeError>().having((error) => error.name, 'name', 'width'),
          ),
        );
        expect(
          () => console.getHeightRect(0, 0, 1, -1, 'text'),
          throwsA(
            isA<RangeError>().having((error) => error.name, 'name', 'height'),
          ),
        );

        expect(calls, isEmpty);
      },
    );

    test(
      'setChar rejects out-of-bounds coordinates and negative code points',
      () {
        final calls = <Object>[];
        final console = _createConsoleWithCapturedCalls(calls);

        expect(
          () => console.setChar(-1, 0, 65),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'x')
                .having((error) => error.invalidValue, 'value', -1),
          ),
        );
        expect(
          () => console.setChar(80, 0, 65),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'x')
                .having((error) => error.invalidValue, 'value', 80),
          ),
        );
        expect(
          () => console.setChar(0, -1, 65),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'y')
                .having((error) => error.invalidValue, 'value', -1),
          ),
        );
        expect(
          () => console.setChar(0, 25, 65),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'y')
                .having((error) => error.invalidValue, 'value', 25),
          ),
        );
        expect(
          () => console.setChar(0, 0, -1),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'codePoint')
                .having((error) => error.invalidValue, 'value', -1),
          ),
        );

        expect(calls, isEmpty);
      },
    );

    test('setForeground rejects out-of-bounds coordinates', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      const color = TcodColor(r: 10, g: 20, b: 30);

      expect(
        () => console.setForeground(-1, 0, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.setForeground(80, 0, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.setForeground(0, -1, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.setForeground(0, 25, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );

      expect(calls, isEmpty);
    });

    test('setForeground rejects invalid color channels before callback', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final color = color_internal.createUncheckedTcodColorForTest(
        r: -1,
        g: 20,
        b: 30,
      );

      expect(
        () => console.setForeground(0, 0, color),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'color.r'),
        ),
      );

      expect(calls, isEmpty);
    });

    test('setBackground rejects out-of-bounds coordinates', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      const color = TcodColor(r: 40, g: 50, b: 60);

      expect(
        () => console.setBackground(-1, 0, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.setBackground(80, 0, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.setBackground(0, -1, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.setBackground(0, 25, color),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );

      expect(calls, isEmpty);
    });

    test(
      'putCharEx rejects out-of-bounds coordinates and negative code points',
      () {
        final calls = <Object>[];
        final console = _createConsoleWithCapturedCalls(calls);
        const foreground = TcodColor(r: 10, g: 20, b: 30);
        const background = TcodColor(r: 40, g: 50, b: 60);

        expect(
          () => console.putCharEx(-1, 0, 65, foreground, background),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
        );
        expect(
          () => console.putCharEx(80, 0, 65, foreground, background),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
        );
        expect(
          () => console.putCharEx(0, -1, 65, foreground, background),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
        );
        expect(
          () => console.putCharEx(0, 25, 65, foreground, background),
          throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
        );
        expect(
          () => console.putCharEx(0, 0, -1, foreground, background),
          throwsA(
            isA<RangeError>().having(
              (error) => error.name,
              'name',
              'codePoint',
            ),
          ),
        );

        expect(calls, isEmpty);
      },
    );

    test('putCharEx rejects invalid color channels before callback', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final foreground = color_internal.createUncheckedTcodColorForTest(
        r: 10,
        g: 20,
        b: 300,
      );
      const background = TcodColor(r: 40, g: 50, b: 60);

      expect(
        () => console.putCharEx(0, 0, 65, foreground, background),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'foreground.b',
          ),
        ),
      );

      expect(calls, isEmpty);
    });

    test('print rejects invalid optional colors before callback', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final background = color_internal.createUncheckedTcodColorForTest(
        r: 40,
        g: -1,
        b: 60,
      );

      expect(
        () => console.print(0, 0, 'text', background: background),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'background.g',
          ),
        ),
      );

      expect(calls, isEmpty);
    });

    test('drawRect rejects invalid coordinates, sizes, and code points', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.drawRect(-1, 0, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.drawRect(0, -1, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.drawRect(0, 0, 0, 1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => console.drawRect(0, 0, 1, 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );
      expect(
        () => console.drawRect(0, 0, 1, 1, codePoint: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'codePoint'),
        ),
      );

      expect(calls, isEmpty);
    });

    test('drawRect rejects invalid optional colors before callback', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final foreground = color_internal.createUncheckedTcodColorForTest(
        r: 7,
        g: 8,
        b: 999,
      );

      expect(
        () => console.drawRect(0, 0, 1, 1, foreground: foreground),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'foreground.b',
          ),
        ),
      );

      expect(calls, isEmpty);
    });

    test('drawFrame rejects invalid coordinates and sizes', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.drawFrame(-1, 0, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.drawFrame(0, -1, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.drawFrame(0, 0, 0, 1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => console.drawFrame(0, 0, 1, 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );

      expect(calls, isEmpty);
    });
  });
}

TcodConsole _createConsoleWithCapturedCalls(List<Object> calls) {
  return internal.createTcodConsoleForTest(
    width: 80,
    height: 25,
    createNativeConsole: ({required int width, required int height}) =>
        ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x904),
    deleteNativeConsole: (_) {},
    clearNativeConsole: () => calls.add('clear'),
    setNativeChar: (x, y, codePoint) => calls.add(('setChar', x, y, codePoint)),
    setNativeForeground: (x, y, color) =>
        calls.add(('setForeground', x, y, color)),
    setNativeBackground: (x, y, color) =>
        calls.add(('setBackground', x, y, color)),
    putNativeCharEx: (x, y, codePoint, foreground, background) =>
        calls.add(('putCharEx', x, y, codePoint, foreground, background)),
    printNativeText:
        (
          x,
          y,
          text, {
          foreground,
          background,
          alignment = TcodTextAlignment.left,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => calls.add((
          'print',
          x,
          y,
          text,
          foreground,
          background,
          alignment,
          backgroundFlag,
        )),
    printRectNativeText:
        (
          x,
          y,
          width,
          height,
          text, {
          foreground,
          background,
          alignment = TcodTextAlignment.left,
          backgroundFlag = TcodBackgroundFlag.set,
        }) {
          calls.add((
            'printRect',
            x,
            y,
            width,
            height,
            text,
            foreground,
            background,
            alignment,
            backgroundFlag,
          ));
          return 7;
        },
    getHeightRectNativeText: (x, y, width, height, text) {
      calls.add(('getHeightRect', x, y, width, height, text));
      return 5;
    },
    drawNativeRect:
        (
          x,
          y,
          width,
          height, {
          codePoint = 0,
          foreground,
          background,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => calls.add((
          'drawRect',
          x,
          y,
          width,
          height,
          codePoint,
          foreground,
          background,
          backgroundFlag,
        )),
    drawNativeFrame:
        (
          x,
          y,
          width,
          height, {
          title,
          foreground,
          background,
          backgroundFlag = TcodBackgroundFlag.set,
          clear = true,
        }) => calls.add((
          'drawFrame',
          x,
          y,
          width,
          height,
          title,
          foreground,
          background,
          backgroundFlag,
          clear,
        )),
  );
}

final class _CapturedCreateArgs {
  const _CapturedCreateArgs({required this.width, required this.height});

  final int width;
  final int height;
}
