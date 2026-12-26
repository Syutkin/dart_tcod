import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'native text and color smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('drawing after clearTransparent requires a visible foreground', () {
        _configureNativeRuntime();
        final console = TcodConsole.create(width: 6, height: 4);
        addTearDown(console.dispose);
        const ink = TcodColor(r: 30, g: 120, b: 200);
        console.clearTransparent();
        console.print(0, 0, 'Я', foreground: ink);
        console.printRect(1, 0, 1, 1, 'B', foreground: ink);
        console.drawRect(2, 0, 1, 1, codePoint: 35, foreground: ink);
        console.drawFrame(0, 1, 6, 3, foreground: ink);
        console.print(3, 0, 'C');
        console.setChar(4, 0, 64);

        final tiles = console.tilesRgb;
        for (final (x, y, glyph) in [
          (0, 0, 'Я'),
          (1, 0, 'B'),
          (2, 0, '#'),
          (0, 1, '┌'),
        ]) {
          expect(
            tiles[x][y],
            TcodConsoleTile(
              codePoint: glyph.codeUnitAt(0),
              foreground: ink,
              background: TcodColor.transparent,
            ),
          );
        }
        expect(tiles[3][0].foreground, TcodColor.transparent);
        expect(tiles[4][0].foreground, TcodColor.transparent);
        console.setForeground(4, 0, ink);
        expect(tiles[4][0].foreground, ink);
      });

      test('drawRect draws and clears lines with explicit colors', () {
        _configureNativeRuntime();
        final console = TcodConsole.create(width: 3, height: 3);
        addTearDown(console.dispose);
        const foreground = TcodColor(r: 245, g: 220, b: 200);
        const background = TcodColor(r: 20, g: 40, b: 60);
        const fill = TcodColor(r: 70, g: 80, b: 90);

        console.drawRect(
          0,
          0,
          2,
          1,
          codePoint: 0x2500,
          foreground: foreground,
          background: background,
        );
        console.drawRect(
          2,
          0,
          1,
          5,
          codePoint: 0x2502,
          foreground: foreground,
          background: background,
        );
        expect(console.getChar(0, 0), 0x2500);
        expect(console.getChar(1, 0), 0x2500);
        expect(
          console.tilesRgb[2][2],
          const TcodConsoleTile(
            codePoint: 0x2502,
            foreground: foreground,
            background: background,
          ),
        );
        expect(console.getChar(1, 1), 0x20);

        // Extending beyond the right edge still clears only the selected cells.
        console.drawRect(1, 0, 5, 1, codePoint: 0x20, background: fill);
        expect(
          console.tilesRgb[0][0],
          const TcodConsoleTile(
            codePoint: 0x2500,
            foreground: foreground,
            background: background,
          ),
        );
        for (final x in [1, 2]) {
          expect(
            console.tilesRgb[x][0],
            const TcodConsoleTile(
              codePoint: 0x20,
              foreground: foreground,
              background: fill,
            ),
          );
        }

        console.drawRect(2, 1, 1, 1, background: fill);
        expect(
          console.tilesRgb[2][1],
          const TcodConsoleTile(
            codePoint: 0x2502,
            foreground: foreground,
            background: fill,
          ),
        );
        expect(console.getBackground(2, 2), background);
      });

      test('prints text and draws colored shapes into a native console', () {
        _configureNativeRuntime();

        final console = TcodConsole.create(width: 12, height: 8);
        addTearDown(console.dispose);

        const printForeground = TcodColor(r: 250, g: 240, b: 230);
        const printBackground = TcodColor(r: 10, g: 20, b: 30);
        const rectForeground = TcodColor(r: 40, g: 180, b: 90);
        const rectBackground = TcodColor(r: 5, g: 15, b: 25);
        const shapeForeground = TcodColor(r: 200, g: 40, b: 60);
        const shapeBackground = TcodColor(r: 20, g: 80, b: 160);
        const frameForeground = TcodColor(r: 210, g: 210, b: 80);
        const frameBackground = TcodColor(r: 15, g: 35, b: 55);

        console.clear();

        console.print(
          1,
          1,
          'OK',
          foreground: printForeground,
          background: printBackground,
        );

        expect(
          console.tilesRgb[1][1],
          const TcodConsoleTile(
            codePoint: 79,
            foreground: printForeground,
            background: printBackground,
          ),
        );
        expect(console.tilesRgb[2][1].codePoint, 75);

        final measuredHeight = console.getHeightRect(0, 2, 4, 3, 'one two');
        final printedHeight = console.printRect(
          0,
          2,
          4,
          3,
          'one two',
          foreground: rectForeground,
          background: rectBackground,
        );

        expect(printedHeight, measuredHeight);
        expect(printedHeight, greaterThan(0));
        expect(
          console.tilesRgb[0][2],
          const TcodConsoleTile(
            codePoint: 111,
            foreground: rectForeground,
            background: rectBackground,
          ),
        );

        console.drawRect(
          0,
          5,
          3,
          2,
          codePoint: 35,
          foreground: shapeForeground,
          background: shapeBackground,
        );

        expect(
          console.tilesRgb[1][5],
          const TcodConsoleTile(
            codePoint: 35,
            foreground: shapeForeground,
            background: shapeBackground,
          ),
        );

        console.drawFrame(
          5,
          3,
          5,
          4,
          decoration: TcodFrameDecoration.fromString('+++++++++'),
          title: 'T',
          foreground: frameForeground,
          background: frameBackground,
        );

        expect(
          console.tilesRgb[5][3],
          const TcodConsoleTile(
            codePoint: 43,
            foreground: frameForeground,
            background: frameBackground,
          ),
        );
        expect(
          console.tilesRgb[7][3],
          const TcodConsoleTile(
            codePoint: 84,
            foreground: frameForeground,
            background: frameBackground,
          ),
        );

        console.drawSemigraphics(10, 0, [
          const [TcodColor(r: 0, g: 0, b: 0), TcodColor(r: 0, g: 0, b: 0)],
          const [TcodColor(r: 255, g: 0, b: 0), TcodColor(r: 0, g: 0, b: 0)],
        ]);

        expect(
          console.tilesRgb[10][0],
          const TcodConsoleTile(
            codePoint: 0x259D,
            foreground: TcodColor(r: 255, g: 0, b: 0),
            background: TcodColor(r: 0, g: 0, b: 0),
          ),
        );
      });

      test('runs representative native-backed color operations', () {
        _configureNativeRuntime();

        final red = TcodColor.fromHsv(hue: 0, saturation: 1, value: 1);
        expect(red, TcodColor.red);
        expect(red.hsvValues.hue, closeTo(0, 0.000001));
        expect(red.hsvValues.saturation, closeTo(1, 0.000001));
        expect(red.hsvValues.value, closeTo(1, 0.000001));

        const color = TcodColor(r: 100, g: 150, b: 200);
        const other = TcodColor(r: 80, g: 100, b: 120);

        expect(color.add(other), const TcodColor(r: 180, g: 250, b: 255));
        expect(color.subtract(other), const TcodColor(r: 20, g: 50, b: 80));
        expect(
          color.multiplyScalar(0.5),
          const TcodColor(r: 50, g: 75, b: 100),
        );
        expect(color.lerp(other, 0.5), const TcodColor(r: 90, g: 125, b: 160));

        expect(
          TcodColor.generateMap(
            colors: const [
              TcodColor(r: 0, g: 0, b: 0),
              TcodColor(r: 100, g: 50, b: 200),
            ],
            indexes: const [0, 2],
          ),
          const [
            TcodColor(r: 0, g: 0, b: 0),
            TcodColor(r: 50, g: 25, b: 100),
            TcodColor(r: 100, g: 50, b: 200),
          ],
        );
      });
    },
  );
}

void _configureNativeRuntime() {
  final environment = resolveSmokeEnvironment();
  final dynamicLibrary = ffi.DynamicLibrary.open(
    environment.host.packagedLibraryPath,
  );

  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(dynamicLibrary),
  );
}
