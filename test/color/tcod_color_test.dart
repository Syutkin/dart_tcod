import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('TcodColor', () {
    test('is available from the public package entrypoint', () {
      const color = TcodColor(r: 1, g: 2, b: 3);

      expect(color.r, 1);
      expect(color.g, 2);
      expect(color.b, 3);
    });

    test('exposes the libtcod palette from the public package entrypoint', () {
      const colors = <({TcodColor color, int r, int g, int b, int hex})>[
        (color: TcodColor.black, r: 0, g: 0, b: 0, hex: 0x000000),
        (color: TcodColor.darkestGrey, r: 31, g: 31, b: 31, hex: 0x1F1F1F),
        (color: TcodColor.white, r: 255, g: 255, b: 255, hex: 0xFFFFFF),
        (color: TcodColor.darkSepia, r: 94, g: 75, b: 47, hex: 0x5E4B2F),
        (color: TcodColor.lightestSepia, r: 222, g: 211, b: 195, hex: 0xDED3C3),
        (color: TcodColor.desaturatedRed, r: 127, g: 63, b: 63, hex: 0x7F3F3F),
        (
          color: TcodColor.desaturatedCyan,
          r: 63,
          g: 127,
          b: 127,
          hex: 0x3F7F7F,
        ),
        (
          color: TcodColor.desaturatedCrimson,
          r: 127,
          g: 63,
          b: 79,
          hex: 0x7F3F4F,
        ),
        (color: TcodColor.lightestBlue, r: 191, g: 191, b: 255, hex: 0xBFBFFF),
        (color: TcodColor.lighterOrange, r: 255, g: 191, b: 127, hex: 0xFFBF7F),
        (color: TcodColor.lightGreen, r: 63, g: 255, b: 63, hex: 0x3FFF3F),
        (color: TcodColor.red, r: 255, g: 0, b: 0, hex: 0xFF0000),
        (color: TcodColor.darkAzure, r: 0, g: 95, b: 191, hex: 0x005FBF),
        (color: TcodColor.darkerPurple, r: 95, g: 0, b: 127, hex: 0x5F007F),
        (color: TcodColor.darkestFlame, r: 63, g: 15, b: 0, hex: 0x3F0F00),
        (color: TcodColor.gold, r: 229, g: 191, b: 0, hex: 0xE5BF00),
        (color: TcodColor.silver, r: 203, g: 203, b: 203, hex: 0xCBCBCB),
        (color: TcodColor.celadon, r: 172, g: 255, b: 175, hex: 0xACFFAF),
        (color: TcodColor.peach, r: 255, g: 159, b: 127, hex: 0xFF9F7F),
      ];

      for (final (:color, :r, :g, :b, :hex) in colors) {
        expect(color.r, r);
        expect(color.g, g);
        expect(color.b, b);
        expect(color.hexValue, hex);
      }
    });

    test('supports value equality and hashCode', () {
      const left = TcodColor(r: 10, g: 20, b: 30);
      const right = TcodColor(r: 10, g: 20, b: 30);
      const different = TcodColor(r: 30, g: 20, b: 10);

      expect(left, right);
      expect(left.hashCode, right.hashCode);
      expect(left, isNot(different));
    });

    test('supports packed RGB hex round-tripping', () {
      final color = TcodColor.fromHex(0x123456);

      expect(color.r, 0x12);
      expect(color.g, 0x34);
      expect(color.b, 0x56);
      expect(color.hexValue, 0x123456);
    });

    test('fromHex rejects values outside 0x000000..0xFFFFFF', () {
      expect(
        () => TcodColor.fromHex(-1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'value'),
        ),
      );
      expect(
        () => TcodColor.fromHex(0x1000000),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'value'),
        ),
      );
    });

    test('constructor asserts when RGB channels are outside byte range', () {
      expect(
        () => TcodColor(r: -1, g: 2, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 256, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 2, b: -1),
        throwsA(isA<AssertionError>()),
      );
    });

    test('toString includes RGB channels', () {
      const color = TcodColor(r: 7, g: 8, b: 9);

      expect(color.toString(), 'TcodColor(r: 7, g: 8, b: 9)');
    });
  });

  group('TcodRgbaColor', () {
    test('is available from the public package entrypoint', () {
      const color = TcodRgbaColor(r: 1, g: 2, b: 3);

      expect(color.r, 1);
      expect(color.g, 2);
      expect(color.b, 3);
      expect(color.a, 255);
    });

    test('supports explicit alpha', () {
      const color = TcodRgbaColor(r: 1, g: 2, b: 3, a: 4);

      expect(color.a, 4);
    });

    test('creates RGBA values from RGB colors', () {
      final opaque = TcodRgbaColor.fromColor(
        const TcodColor(r: 10, g: 20, b: 30),
      );
      final translucent = TcodRgbaColor.fromColor(
        const TcodColor(r: 10, g: 20, b: 30),
        a: 128,
      );

      expect(opaque, const TcodRgbaColor(r: 10, g: 20, b: 30));
      expect(translucent, const TcodRgbaColor(r: 10, g: 20, b: 30, a: 128));
    });

    test('supports value equality and hashCode', () {
      const left = TcodRgbaColor(r: 10, g: 20, b: 30, a: 40);
      const right = TcodRgbaColor(r: 10, g: 20, b: 30, a: 40);
      const different = TcodRgbaColor(r: 10, g: 20, b: 30, a: 41);

      expect(left, right);
      expect(left.hashCode, right.hashCode);
      expect(left, isNot(different));
    });

    test('constructor asserts when RGBA channels are outside byte range', () {
      expect(
        () => TcodRgbaColor(r: -1, g: 2, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodRgbaColor(r: 1, g: 256, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodRgbaColor(r: 1, g: 2, b: 3, a: 256),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodRgbaColor.fromColor(const TcodColor(r: 1, g: 2, b: 3), a: -1),
        throwsA(isA<RangeError>()),
      );
    });

    test('toString includes RGBA channels', () {
      const color = TcodRgbaColor(r: 7, g: 8, b: 9, a: 10);

      expect(color.toString(), 'TcodRgbaColor(r: 7, g: 8, b: 9, a: 10)');
    });
  });
}
