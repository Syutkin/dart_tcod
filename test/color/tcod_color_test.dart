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

    test('toString includes RGB channels', () {
      const color = TcodColor(r: 7, g: 8, b: 9);

      expect(color.toString(), 'TcodColor(r: 7, g: 8, b: 9)');
    });
  });
}
