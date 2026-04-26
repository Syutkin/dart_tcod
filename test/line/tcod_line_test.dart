import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('TcodLine.bresenham', () {
    test('matches the python-tcod reference example', () {
      expect(
        TcodLine.bresenham((x: 3, y: 5), (x: 7, y: 7)),
        equals([
          (x: 3, y: 5),
          (x: 4, y: 5),
          (x: 5, y: 6),
          (x: 6, y: 6),
          (x: 7, y: 7),
        ]),
      );
    });

    test('returns a single point when endpoints match', () {
      expect(
        TcodLine.bresenham((x: 4, y: -2), (x: 4, y: -2)),
        equals([(x: 4, y: -2)]),
      );
    });

    test('returns horizontal lines including both endpoints', () {
      expect(
        TcodLine.bresenham((x: 1, y: 2), (x: 4, y: 2)),
        equals([(x: 1, y: 2), (x: 2, y: 2), (x: 3, y: 2), (x: 4, y: 2)]),
      );
    });

    test('returns vertical lines including both endpoints', () {
      expect(
        TcodLine.bresenham((x: 2, y: 1), (x: 2, y: 4)),
        equals([(x: 2, y: 1), (x: 2, y: 2), (x: 2, y: 3), (x: 2, y: 4)]),
      );
    });

    test('reversed endpoints return reversed point order', () {
      final forward = TcodLine.bresenham((x: 3, y: 5), (x: 7, y: 7));

      expect(
        TcodLine.bresenham((x: 7, y: 7), (x: 3, y: 5)),
        equals(forward.reversed.toList()),
      );
    });

    test('handles steep lines', () {
      expect(
        TcodLine.bresenham((x: 2, y: 1), (x: 4, y: 6)),
        equals([
          (x: 2, y: 1),
          (x: 2, y: 2),
          (x: 3, y: 3),
          (x: 3, y: 4),
          (x: 4, y: 5),
          (x: 4, y: 6),
        ]),
      );
    });

    test('handles negative coordinates', () {
      expect(
        TcodLine.bresenham((x: -4, y: -2), (x: 1, y: -4)),
        equals([
          (x: -4, y: -2),
          (x: -3, y: -2),
          (x: -2, y: -3),
          (x: -1, y: -3),
          (x: 0, y: -4),
          (x: 1, y: -4),
        ]),
      );
    });
  });
}
