import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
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

    test('draw methods route through injected callbacks', () {
      final calls = <Object>[];
      final foreground = TcodColor(r: 10, g: 20, b: 30);
      final background = TcodColor(r: 40, g: 50, b: 60);

      final console = internal.createTcodConsoleForTest(
        width: 80,
        height: 25,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x904),
        deleteNativeConsole: (_) {},
        clearNativeConsole: () => calls.add('clear'),
        setNativeChar: (x, y, codePoint) => calls.add((x, y, codePoint)),
        setNativeForeground: (x, y, color) => calls.add((x, y, color)),
        setNativeBackground: (x, y, color) => calls.add((x, y, color)),
        putNativeCharEx: (x, y, codePoint, foreground, background) =>
            calls.add((x, y, codePoint, foreground, background)),
      );

      console.clear();
      console.setChar(1, 2, 65);
      console.setForeground(3, 4, foreground);
      console.setBackground(5, 6, background);
      console.putCharEx(7, 8, 66, foreground, background);

      expect(
        calls,
        equals(<Object>[
          'clear',
          (1, 2, 65),
          (3, 4, foreground),
          (5, 6, background),
          (7, 8, 66, foreground, background),
        ]),
      );
    });
  });
}

final class _CapturedCreateArgs {
  const _CapturedCreateArgs({required this.width, required this.height});

  final int width;
  final int height;
}
