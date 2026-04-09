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
}
