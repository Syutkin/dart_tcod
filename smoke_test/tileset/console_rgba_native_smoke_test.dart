import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'console RGBA rendering',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test(
        'packed reads survive edits and disposal and can be copied to another tile',
        () {
          final tileset = TcodTileset.create(tileWidth: 2, tileHeight: 1);
          addTearDown(tileset.dispose);
          final expected = Uint8List.fromList([20, 10, 30, 0, 4, 5, 6, 128]);
          tileset.setTileBytes(65, expected);
          final bytes = tileset.getTileBytes(65)!;
          tileset.setTileBytes(66, bytes);
          bytes[0] = 0;
          expect(tileset.getTileBytes(65), expected);
          final copy = tileset.getTileBytes(66)!;
          tileset.setTileBytes(66, Uint8List.fromList([0, 255]));
          expect(tileset.getTileBytes(66), [
            255,
            255,
            255,
            0,
            255,
            255,
            255,
            255,
          ]);
          tileset.dispose();
          expect(copy, expected);
        },
      );

      test('mixed writes copy each tile before the next write', () {
        final tileset = TcodTileset.create(tileWidth: 2, tileHeight: 1);
        addTearDown(tileset.dispose);
        const first = TcodColor(r: 8, g: 50, b: 200, a: 70);
        const second = TcodColor(r: 1, g: 2, b: 3, a: 4);
        final data = Uint8List.fromList([99, 8, 50, 200, 70, 1, 2, 3, 4]);
        tileset.setTileBytes(65, Uint8List.sublistView(data, 1));
        tileset.setTile(66, const [second, first]);
        tileset.setTileBytes(67, Uint8List.sublistView(data, 0, 2));
        data.fillRange(0, data.length, 0);
        expect(tileset.getTile(65), [first, second]);
        expect(tileset.getTile(66), [second, first]);
        expect(tileset.getTile(67), [
          TcodColor.white.withAlpha(99),
          TcodColor.white.withAlpha(8),
        ]);
        tileset.setTileBytes(65, Uint8List.fromList([0, 255]));
        expect(tileset.getTile(65), [
          TcodColor.white.withAlpha(0),
          TcodColor.white,
        ]);
      });

      test('renders glyphs and backgrounds to a standalone pixel buffer', () {
        final tileset = TcodTileset.create(tileWidth: 2, tileHeight: 1);
        addTearDown(tileset.dispose);
        final console = TcodConsole.create(width: 2, height: 2);
        addTearDown(console.dispose);
        const glyph = 65;
        const space = 32;
        const red = TcodColor(r: 200, g: 10, b: 20);
        const green = TcodColor(r: 30, g: 190, b: 40);
        const blue = TcodColor(r: 50, g: 60, b: 180);
        tileset.setTile(glyph, const [
          TcodColor(r: 255, g: 255, b: 255, a: 255),
          TcodColor(r: 0, g: 0, b: 0, a: 0),
        ]);
        console.putCharEx(0, 0, glyph, red, blue);
        console.putCharEx(1, 0, space, red, green);
        console.putCharEx(0, 1, space, red, blue);
        console.putCharEx(1, 1, glyph, green, red);

        final first = tileset.renderToRgba(console);
        console.putCharEx(0, 0, space, red, green);
        final second = tileset.renderToRgba(console);
        console.dispose();
        tileset.dispose();

        expect((first.width, first.height), (4, 2));
        const redPixel = [200, 10, 20, 255];
        const greenPixel = [30, 190, 40, 255];
        const bluePixel = [50, 60, 180, 255];
        expect(first.pixels, [
          ...redPixel,
          ...bluePixel,
          ...greenPixel,
          ...greenPixel,
          ...bluePixel,
          ...bluePixel,
          ...greenPixel,
          ...redPixel,
        ]);
        expect(second.pixels.sublist(0, 8), [...greenPixel, ...greenPixel]);
      });

      test('rejects a disposed console or tileset', () {
        final tileset = TcodTileset.create(tileWidth: 1, tileHeight: 1);
        addTearDown(tileset.dispose);
        final console = TcodConsole.create(width: 1, height: 1);
        addTearDown(console.dispose);
        final disposedConsole = TcodConsole.create(width: 1, height: 1)
          ..dispose();

        final disposed = throwsA(isA<TcodDisposedException>());
        expect(() => tileset.renderToRgba(disposedConsole), disposed);
        tileset.dispose();
        expect(() => tileset.renderToRgba(console), disposed);
      });
    },
  );
}
