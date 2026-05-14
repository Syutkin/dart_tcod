import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/color/src/tcod_color.dart' as color_internal;
import 'package:dart_tcod/src/console/src/tcod_console.dart' as internal;
import 'package:dart_tcod/src/console/src/tcod_console_semigraphics.dart'
    as semigraphics_internal;
import 'package:dart_tcod/src/image/src/tcod_image.dart' as image_internal;
import 'package:ffi/ffi.dart' as pkg_ffi;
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
      expect(console.tilesRgb, isA<TcodConsoleTilesRgbView>());
      expect(TcodFrameDecoration.singlePipe, isA<TcodFrameDecoration>());
      expect(
        const TcodConsoleTile(
          codePoint: 64,
          foreground: TcodColor(r: 255, g: 255, b: 255),
          background: TcodColor(r: 0, g: 0, b: 0),
        ),
        isA<TcodConsoleTile>(),
      );
      expect(TcodTextAlignment.center, isA<TcodTextAlignment>());
      expect(TcodBackgroundFlag.overlay, isA<TcodBackgroundFlag>());
    });

    test('tilesRgb reads tile snapshots from the native console buffer', () {
      final allocated = _allocateConsoleWithTiles(width: 3, height: 2);
      addTearDown(allocated.console.dispose);

      final nativeTile = (allocated.nativeTiles + 5).ref
        ..ch = 64
        ..fg.r = 10
        ..fg.g = 20
        ..fg.b = 30
        ..fg.a = 40
        ..bg.r = 50
        ..bg.g = 60
        ..bg.b = 70
        ..bg.a = 80;

      final tilesRgb = allocated.console.tilesRgb;
      final tile = tilesRgb[2][1];

      expect(tilesRgb.width, 3);
      expect(tilesRgb.height, 2);
      expect(
        tile,
        const TcodConsoleTile(
          codePoint: 64,
          foreground: TcodColor(r: 10, g: 20, b: 30),
          background: TcodColor(r: 50, g: 60, b: 70),
        ),
      );
      expect(nativeTile.fg.a, 40);
      expect(nativeTile.bg.a, 80);
    });

    test('tilesRgb writes through to the native console buffer', () {
      final allocated = _allocateConsoleWithTiles(width: 3, height: 2);
      addTearDown(allocated.console.dispose);

      allocated.console.tilesRgb[1][1] = const TcodConsoleTile(
        codePoint: 35,
        foreground: TcodColor(r: 1, g: 2, b: 3),
        background: TcodColor(r: 4, g: 5, b: 6),
      );

      final nativeTile = (allocated.nativeTiles + 4).ref;
      expect(nativeTile.ch, 35);
      expect((nativeTile.fg.r, nativeTile.fg.g, nativeTile.fg.b), (1, 2, 3));
      expect((nativeTile.bg.r, nativeTile.bg.g, nativeTile.bg.b), (4, 5, 6));
      expect(nativeTile.fg.a, 255);
      expect(nativeTile.bg.a, 255);
    });

    test('tilesRgb.fillRect writes a rectangular tile block', () {
      final allocated = _allocateConsoleWithTiles(width: 4, height: 3);
      addTearDown(allocated.console.dispose);

      allocated.console.tilesRgb.fillRect(1, 1, 2, 2, [
        const [
          TcodConsoleTile(
            codePoint: 65,
            foreground: TcodColor(r: 1, g: 2, b: 3),
            background: TcodColor(r: 4, g: 5, b: 6),
          ),
          TcodConsoleTile(
            codePoint: 66,
            foreground: TcodColor(r: 7, g: 8, b: 9),
            background: TcodColor(r: 10, g: 11, b: 12),
          ),
        ],
        const [
          TcodConsoleTile(
            codePoint: 67,
            foreground: TcodColor(r: 13, g: 14, b: 15),
            background: TcodColor(r: 16, g: 17, b: 18),
          ),
          TcodConsoleTile(
            codePoint: 68,
            foreground: TcodColor(r: 19, g: 20, b: 21),
            background: TcodColor(r: 22, g: 23, b: 24),
          ),
        ],
      ]);

      expect(
        allocated.console.tilesRgb[1][1],
        const TcodConsoleTile(
          codePoint: 65,
          foreground: TcodColor(r: 1, g: 2, b: 3),
          background: TcodColor(r: 4, g: 5, b: 6),
        ),
      );
      expect(
        allocated.console.tilesRgb[1][2],
        const TcodConsoleTile(
          codePoint: 66,
          foreground: TcodColor(r: 7, g: 8, b: 9),
          background: TcodColor(r: 10, g: 11, b: 12),
        ),
      );
      expect(
        allocated.console.tilesRgb[2][1],
        const TcodConsoleTile(
          codePoint: 67,
          foreground: TcodColor(r: 13, g: 14, b: 15),
          background: TcodColor(r: 16, g: 17, b: 18),
        ),
      );
      expect(
        allocated.console.tilesRgb[2][2],
        const TcodConsoleTile(
          codePoint: 68,
          foreground: TcodColor(r: 19, g: 20, b: 21),
          background: TcodColor(r: 22, g: 23, b: 24),
        ),
      );
    });

    test('tilesRgb.fillRect rejects mismatched tile heights', () {
      final allocated = _allocateConsoleWithTiles(width: 4, height: 3);
      addTearDown(allocated.console.dispose);

      expect(
        () => allocated.console.tilesRgb.fillRect(0, 0, 2, 2, [
          const [
            TcodConsoleTile(
              codePoint: 65,
              foreground: TcodColor(r: 1, g: 2, b: 3),
              background: TcodColor(r: 4, g: 5, b: 6),
            ),
            TcodConsoleTile(
              codePoint: 66,
              foreground: TcodColor(r: 7, g: 8, b: 9),
              background: TcodColor(r: 10, g: 11, b: 12),
            ),
          ],
          const [
            TcodConsoleTile(
              codePoint: 67,
              foreground: TcodColor(r: 13, g: 14, b: 15),
              background: TcodColor(r: 16, g: 17, b: 18),
            ),
          ],
        ]),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('tilesRgb.fillRect rejects mismatched tile widths', () {
      final allocated = _allocateConsoleWithTiles(width: 4, height: 3);
      addTearDown(allocated.console.dispose);

      expect(
        () => allocated.console.tilesRgb.fillRect(0, 0, 3, 1, [
          const [
            TcodConsoleTile(
              codePoint: 65,
              foreground: TcodColor(r: 1, g: 2, b: 3),
              background: TcodColor(r: 4, g: 5, b: 6),
            ),
          ],
          const [
            TcodConsoleTile(
              codePoint: 67,
              foreground: TcodColor(r: 13, g: 14, b: 15),
              background: TcodColor(r: 16, g: 17, b: 18),
            ),
          ],
        ]),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('tilesRgb.fillRect rejects out-of-bounds rectangles', () {
      final allocated = _allocateConsoleWithTiles(width: 4, height: 3);
      addTearDown(allocated.console.dispose);

      expect(
        () => allocated.console.tilesRgb.fillRect(3, 2, 2, 1, [
          const [
            TcodConsoleTile(
              codePoint: 65,
              foreground: TcodColor(r: 1, g: 2, b: 3),
              background: TcodColor(r: 4, g: 5, b: 6),
            ),
          ],
          const [
            TcodConsoleTile(
              codePoint: 67,
              foreground: TcodColor(r: 13, g: 14, b: 15),
              background: TcodColor(r: 16, g: 17, b: 18),
            ),
          ],
        ]),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'x + width - 1',
          ),
        ),
      );
    });

    test('tilesRgb rejects invalid x and y coordinates', () {
      final allocated = _allocateConsoleWithTiles(width: 3, height: 2);
      addTearDown(allocated.console.dispose);

      expect(
        () => allocated.console.tilesRgb[-1],
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => allocated.console.tilesRgb[3],
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => allocated.console.tilesRgb[0][-1],
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => allocated.console.tilesRgb[0][2],
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('tilesRgb access after dispose throws TcodDisposedException', () {
      final allocated = _allocateConsoleWithTiles(width: 3, height: 2);
      final tilesRgb = allocated.console.tilesRgb;

      allocated.console.dispose();

      expect(() => tilesRgb.width, throwsA(isA<TcodDisposedException>()));
      expect(() => tilesRgb[0], throwsA(isA<TcodDisposedException>()));
    });

    test('drawSemigraphics writes pixels through a temporary image', () {
      final console = internal.createTcodConsoleForTest(
        width: 4,
        height: 3,
        createNativeConsole: ({required width, required height}) {
          return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC20);
        },
        deleteNativeConsole: (_) {},
      );
      addTearDown(console.dispose);

      ({int width, int height})? createdImageSize;
      int? deletedImageAddress;
      final putPixels = <({int x, int y, TcodColor color})>[];
      ({
        int imageAddress,
        int consoleAddress,
        int x,
        int y,
        int sourceX,
        int sourceY,
        int width,
        int height,
      })?
      blitArgs;
      semigraphics_internal.debugSetSemigraphicImageFactoryForTest(({
        required width,
        required height,
      }) {
        createdImageSize = (width: width, height: height);
        return image_internal.createTcodImageForTest(
          width: width,
          height: height,
          createNativeImage: ({required width, required height}) {
            return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA20);
          },
          deleteNativeImage: (nativeImage) {
            deletedImageAddress = nativeImage.address;
          },
          putNativePixel: (nativeImage, x, y, color) {
            putPixels.add((x: x, y: y, color: color));
          },
          blitNativeImage2x:
              (
                nativeImage,
                nativeConsole, {
                required x,
                required y,
                required sourceX,
                required sourceY,
                required width,
                required height,
              }) {
                blitArgs = (
                  imageAddress: nativeImage.address,
                  consoleAddress: nativeConsole.address,
                  x: x,
                  y: y,
                  sourceX: sourceX,
                  sourceY: sourceY,
                  width: width,
                  height: height,
                );
              },
        );
      });
      addTearDown(
        semigraphics_internal.debugResetSemigraphicImageFactoryForTest,
      );

      console.drawSemigraphics(1, 1, [
        const [TcodColor(r: 1, g: 2, b: 3), TcodColor(r: 4, g: 5, b: 6)],
        const [TcodColor(r: 7, g: 8, b: 9), TcodColor(r: 10, g: 11, b: 12)],
        const [TcodColor(r: 13, g: 14, b: 15), TcodColor(r: 16, g: 17, b: 18)],
      ]);

      expect(createdImageSize, (width: 3, height: 2));
      expect(putPixels, <({int x, int y, TcodColor color})>[
        (x: 0, y: 0, color: const TcodColor(r: 1, g: 2, b: 3)),
        (x: 0, y: 1, color: const TcodColor(r: 4, g: 5, b: 6)),
        (x: 1, y: 0, color: const TcodColor(r: 7, g: 8, b: 9)),
        (x: 1, y: 1, color: const TcodColor(r: 10, g: 11, b: 12)),
        (x: 2, y: 0, color: const TcodColor(r: 13, g: 14, b: 15)),
        (x: 2, y: 1, color: const TcodColor(r: 16, g: 17, b: 18)),
      ]);
      expect(blitArgs, (
        imageAddress: 0xA20,
        consoleAddress: 0xC20,
        x: 1,
        y: 1,
        sourceX: 0,
        sourceY: 0,
        width: -1,
        height: -1,
      ));
      expect(deletedImageAddress, 0xA20);
    });

    test('drawSemigraphics validates pixel grids and destination bounds', () {
      var createdImages = 0;
      semigraphics_internal.debugSetSemigraphicImageFactoryForTest(({
        required width,
        required height,
      }) {
        createdImages++;
        return image_internal.createTcodImageForTest(
          width: width,
          height: height,
          createNativeImage: ({required width, required height}) {
            return ffi.Pointer<bindings.TCOD_Image>.fromAddress(0xA21);
          },
          deleteNativeImage: (_) {},
        );
      });
      addTearDown(
        semigraphics_internal.debugResetSemigraphicImageFactoryForTest,
      );
      final console = internal.createTcodConsoleForTest(
        width: 2,
        height: 2,
        createNativeConsole: ({required width, required height}) {
          return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0xC21);
        },
        deleteNativeConsole: (_) {},
      );
      addTearDown(console.dispose);

      expect(
        () => console.drawSemigraphics(0, 0, const []),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => console.drawSemigraphics(0, 0, const [[]]),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => console.drawSemigraphics(0, 0, [
          const [TcodColor.black],
          const [TcodColor.black, TcodColor.white],
        ]),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => console.drawSemigraphics(0, 0, [
          [color_internal.createUncheckedTcodColorForTest(r: -1, g: 0, b: 0)],
        ]),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => console.drawSemigraphics(2, 0, const [
          [TcodColor.black],
        ]),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => console.drawSemigraphics(1, 0, const [
          [TcodColor.black],
          [TcodColor.black],
          [TcodColor.black],
        ]),
        throwsA(isA<RangeError>()),
      );
      console.dispose();
      expect(
        () => console.drawSemigraphics(0, 0, const [
          [TcodColor.black],
        ]),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(createdImages, 0);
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
      const keyColor = TcodColor(r: 70, g: 80, b: 90);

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
              decoration,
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
              decoration,
              title,
              foreground,
              background,
              backgroundFlag,
              clear,
            )),
        blitNativeConsole:
            (
              destination, {
              required sourceX,
              required sourceY,
              required width,
              required height,
              required destinationX,
              required destinationY,
              required foregroundAlpha,
              required backgroundAlpha,
            }) => calls.add((
              'blit',
              destination.width,
              destination.height,
              sourceX,
              sourceY,
              width,
              height,
              destinationX,
              destinationY,
              foregroundAlpha,
              backgroundAlpha,
            )),
        blitKeyColorNativeConsole:
            (
              destination, {
              required sourceX,
              required sourceY,
              required width,
              required height,
              required destinationX,
              required destinationY,
              required foregroundAlpha,
              required backgroundAlpha,
              required keyColor,
            }) => calls.add((
              'blitWithKeyColor',
              destination.width,
              destination.height,
              sourceX,
              sourceY,
              width,
              height,
              destinationX,
              destinationY,
              foregroundAlpha,
              backgroundAlpha,
              keyColor,
            )),
      );
      final destination = internal.createTcodConsoleForTest(
        width: 40,
        height: 20,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x905),
        deleteNativeConsole: (_) {},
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
        decoration: decoration,
        title: 'UI',
        foreground: foreground,
        background: background,
        backgroundFlag: TcodBackgroundFlag.lighten,
        clear: false,
      );
      console.blit(
        destination,
        sourceX: 2,
        sourceY: 3,
        width: 4,
        height: 5,
        destinationX: -1,
        destinationY: 6,
        foregroundAlpha: 0.75,
        backgroundAlpha: 0.25,
      );
      console.blitWithKeyColor(
        destination,
        keyColor: keyColor,
        sourceX: 10,
        sourceY: 11,
        destinationX: 12,
        destinationY: 13,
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
            decoration,
            'UI',
            foreground,
            background,
            TcodBackgroundFlag.lighten,
            false,
          ),
          ('blit', 40, 20, 2, 3, 4, 5, -1, 6, 0.75, 0.25),
          (
            'blitWithKeyColor',
            40,
            20,
            10,
            11,
            70,
            14,
            12,
            13,
            1.0,
            1.0,
            keyColor,
          ),
        ]),
      );
    });

    test(
      'query and legacy drawing helpers route through injected callbacks',
      () {
        final calls = <Object>[];
        final console = _createConsoleWithCapturedCalls(calls);

        expect(console.getChar(1, 2), 64);
        expect(console.getForeground(3, 4), const TcodColor(r: 1, g: 2, b: 3));
        expect(console.getBackground(5, 6), const TcodColor(r: 4, g: 5, b: 6));
        console.rect(
          7,
          8,
          9,
          10,
          clear: false,
          backgroundFlag: TcodBackgroundFlag.overlay,
        );
        console.hLine(11, 12, 13, backgroundFlag: TcodBackgroundFlag.multiply);
        console.vLine(14, 15, 5, backgroundFlag: TcodBackgroundFlag.lighten);

        expect(calls, <Object>[
          ('getChar', 1, 2),
          ('getForeground', 3, 4),
          ('getBackground', 5, 6),
          ('rect', 7, 8, 9, 10, false, TcodBackgroundFlag.overlay),
          ('hLine', 11, 12, 13, TcodBackgroundFlag.multiply),
          ('vLine', 14, 15, 5, TcodBackgroundFlag.lighten),
        ]);
      },
    );

    test('query helpers reject out-of-bounds coordinates', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.getChar(-1, 0),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.getForeground(80, 0),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.getBackground(0, -1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.getChar(0, 25),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );

      expect(calls, isEmpty);
    });

    test('legacy drawing helpers reject invalid rectangles and spans', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.rect(-1, 0, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => console.rect(0, -1, 1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => console.rect(0, 0, 0, 1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => console.rect(0, 0, 1, 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );
      expect(
        () => console.rect(79, 0, 2, 1),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'x + width - 1',
          ),
        ),
      );
      expect(
        () => console.rect(0, 24, 1, 2),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'y + height - 1',
          ),
        ),
      );
      expect(
        () => console.hLine(0, 0, 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'length'),
        ),
      );
      expect(
        () => console.hLine(79, 0, 2),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'x + length - 1',
          ),
        ),
      );
      expect(
        () => console.vLine(0, 0, 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'length'),
        ),
      );
      expect(
        () => console.vLine(0, 24, 2),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'y + length - 1',
          ),
        ),
      );

      expect(calls, isEmpty);
    });

    test('query and legacy drawing helpers reject disposed consoles', () {
      final console = _createConsoleWithCapturedCalls(<Object>[]);

      console.dispose();

      expect(
        () => console.getChar(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => console.getForeground(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => console.getBackground(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => console.rect(0, 0, 1, 1),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => console.hLine(0, 0, 1),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => console.vLine(0, 0, 1),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('blit rejects invalid source rect and alpha values', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final destination = _createConsoleWithCapturedCalls(calls);

      expect(
        () => console.blit(destination, sourceX: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'sourceX'),
        ),
      );
      expect(
        () => console.blit(destination, width: 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => console.blit(destination, sourceX: 79, width: 2),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'sourceX + width - 1',
          ),
        ),
      );
      expect(
        () => console.blit(destination, foregroundAlpha: 1.5),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'foregroundAlpha',
          ),
        ),
      );
      expect(
        () => console.blit(destination, backgroundAlpha: double.nan),
        throwsA(
          isA<RangeError>().having(
            (error) => error.name,
            'name',
            'backgroundAlpha',
          ),
        ),
      );
    });

    test('blitWithKeyColor rejects invalid key colors', () {
      final calls = <Object>[];
      final console = _createConsoleWithCapturedCalls(calls);
      final destination = _createConsoleWithCapturedCalls(calls);
      final keyColor = color_internal.createUncheckedTcodColorForTest(
        r: 1,
        g: 2,
        b: 300,
      );

      expect(
        () => console.blitWithKeyColor(destination, keyColor: keyColor),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'keyColor.b'),
        ),
      );
    });

    test('blit rejects disposed source and destination consoles', () {
      final source = internal.createTcodConsoleForTest(
        width: 2,
        height: 2,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x906),
        deleteNativeConsole: (_) {},
      );
      final destination = internal.createTcodConsoleForTest(
        width: 2,
        height: 2,
        createNativeConsole: ({required int width, required int height}) =>
            ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x907),
        deleteNativeConsole: (_) {},
      );

      destination.dispose();
      expect(
        () => source.blit(destination),
        throwsA(isA<TcodDisposedException>()),
      );

      source.dispose();
      expect(
        () => source.blitWithKeyColor(
          internal.createTcodConsoleForTest(
            width: 2,
            height: 2,
            createNativeConsole: ({required int width, required int height}) =>
                ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x908),
            deleteNativeConsole: (_) {},
          ),
          keyColor: const TcodColor(r: 1, g: 2, b: 3),
        ),
        throwsA(isA<TcodDisposedException>()),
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

    test('TcodFrameDecoration validates and exposes native order', () {
      final decoration = TcodFrameDecoration(
        topLeft: 0,
        top: 1,
        topRight: 2,
        left: 3,
        fill: 4,
        right: 5,
        bottomLeft: 6,
        bottom: 7,
        bottomRight: 8,
      );

      expect(decoration.codePoints, <int>[0, 1, 2, 3, 4, 5, 6, 7, 8]);
      expect(TcodFrameDecoration.singlePipe.codePoints, <int>[
        0x250C,
        0x2500,
        0x2510,
        0x2502,
        0x20,
        0x2502,
        0x2514,
        0x2500,
        0x2518,
      ]);
      expect(TcodFrameDecoration.doublePipe.codePoints, <int>[
        0x2554,
        0x2550,
        0x2557,
        0x2551,
        0x20,
        0x2551,
        0x255A,
        0x2550,
        0x255D,
      ]);
      expect(TcodFrameDecoration.fromString('012345678').codePoints, <int>[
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
      expect(
        TcodFrameDecoration.fromString('╔═╗║ ║╚═╝').codePoints,
        TcodFrameDecoration.doublePipe.codePoints,
      );
      expect(
        () => TcodFrameDecoration(
          topLeft: -1,
          top: 1,
          topRight: 2,
          left: 3,
          fill: 4,
          right: 5,
          bottomLeft: 6,
          bottom: 7,
          bottomRight: 8,
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'codePoint'),
        ),
      );
      expect(
        () => TcodFrameDecoration.fromString('short'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'decoration',
          ),
        ),
      );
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
    getNativeChar: (x, y) {
      calls.add(('getChar', x, y));
      return 64;
    },
    getNativeForeground: (x, y) {
      calls.add(('getForeground', x, y));
      return const TcodColor(r: 1, g: 2, b: 3);
    },
    getNativeBackground: (x, y) {
      calls.add(('getBackground', x, y));
      return const TcodColor(r: 4, g: 5, b: 6);
    },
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
          decoration,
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
          decoration,
          title,
          foreground,
          background,
          backgroundFlag,
          clear,
        )),
    rectNativeConsole:
        (
          x,
          y,
          width,
          height, {
          clear = true,
          backgroundFlag = TcodBackgroundFlag.set,
        }) => calls.add(('rect', x, y, width, height, clear, backgroundFlag)),
    hLineNativeConsole:
        (x, y, length, {backgroundFlag = TcodBackgroundFlag.set}) =>
            calls.add(('hLine', x, y, length, backgroundFlag)),
    vLineNativeConsole:
        (x, y, length, {backgroundFlag = TcodBackgroundFlag.set}) =>
            calls.add(('vLine', x, y, length, backgroundFlag)),
  );
}

_AllocatedConsoleWithTiles _allocateConsoleWithTiles({
  required int width,
  required int height,
}) {
  final nativeConsole = pkg_ffi.calloc<bindings.TCOD_Console>();
  final nativeTiles = pkg_ffi.calloc<bindings.TCOD_ConsoleTile>(width * height);
  nativeConsole.ref
    ..w = width
    ..h = height
    ..tiles = nativeTiles
    ..elements = width * height;

  var freed = false;
  final console = internal.createTcodConsoleForTest(
    width: width,
    height: height,
    createNativeConsole: ({required int width, required int height}) =>
        nativeConsole,
    deleteNativeConsole: (_) {
      if (freed) {
        return;
      }
      freed = true;
      pkg_ffi.calloc.free(nativeTiles);
      pkg_ffi.calloc.free(nativeConsole);
    },
  );

  return _AllocatedConsoleWithTiles(console: console, nativeTiles: nativeTiles);
}

final class _CapturedCreateArgs {
  const _CapturedCreateArgs({required this.width, required this.height});

  final int width;
  final int height;
}

final class _AllocatedConsoleWithTiles {
  const _AllocatedConsoleWithTiles({
    required this.console,
    required this.nativeTiles,
  });

  final TcodConsole console;
  final ffi.Pointer<bindings.TCOD_ConsoleTile> nativeTiles;
}
