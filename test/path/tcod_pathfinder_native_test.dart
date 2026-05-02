import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('TcodPathfinder native smoke', () {
    test('computes diagonal paths on an open grid', () {
      final pathfinder = _createOrSkip(
        width: 5,
        height: 5,
        costs: List<int>.filled(25, 1),
      );
      addTearDown(pathfinder.dispose);

      pathfinder.addRoot(0, 0);

      expect(pathfinder.pathTo(3, 3), <TcodPathPoint>[
        (x: 0, y: 0),
        (x: 1, y: 1),
        (x: 2, y: 2),
        (x: 3, y: 3),
      ]);
    });

    test('avoids blocked cells', () {
      final costs = List<int>.filled(25, 1);
      costs[1] = 0;
      costs[6] = 0;
      final pathfinder = _createOrSkip(width: 5, height: 5, costs: costs);
      addTearDown(pathfinder.dispose);

      pathfinder.addRoot(0, 0);

      expect(pathfinder.pathTo(2, 0), <TcodPathPoint>[
        (x: 0, y: 0),
        (x: 0, y: 1),
        (x: 1, y: 2),
        (x: 2, y: 1),
        (x: 2, y: 0),
      ]);
    });

    test('treats costs greater than one as weighted but passable', () {
      final costs = List<int>.filled(25, 1);
      costs[12] = 11;
      final pathfinder = _createOrSkip(width: 5, height: 5, costs: costs);
      addTearDown(pathfinder.dispose);

      pathfinder.addRoot(0, 2);

      final path = pathfinder.pathTo(4, 2);
      expect(path.first, (x: 0, y: 2));
      expect(path.last, (x: 4, y: 2));
      expect(path, isNot(contains((x: 2, y: 2))));
    });

    test('supports 4-way movement when diagonal cost is zero', () {
      final pathfinder = _createOrSkip(
        width: 5,
        height: 5,
        costs: List<int>.filled(25, 1),
        diagonalCost: 0,
      );
      addTearDown(pathfinder.dispose);

      pathfinder.addRoot(0, 0);

      final path = pathfinder.pathTo(2, 2);
      expect(path.first, (x: 0, y: 0));
      expect(path.last, (x: 2, y: 2));
      expect(path.length, 5);
      for (var i = 1; i < path.length; i++) {
        final dx = (path[i].x - path[i - 1].x).abs();
        final dy = (path[i].y - path[i - 1].y).abs();
        expect(dx + dy, 1);
      }
    });

    test('returns the target itself when unreachable', () {
      final costs = List<int>.filled(25, 0);
      costs[0] = 1;
      final pathfinder = _createOrSkip(width: 5, height: 5, costs: costs);
      addTearDown(pathfinder.dispose);

      pathfinder.addRoot(0, 0);

      expect(pathfinder.pathTo(4, 4), <TcodPathPoint>[(x: 4, y: 4)]);
    });
  });
}

TcodPathfinder _createOrSkip({
  required int width,
  required int height,
  required List<int> costs,
  int cardinalCost = 2,
  int diagonalCost = 3,
}) {
  try {
    return TcodPathfinder.create2d(
      width: width,
      height: height,
      costs: costs,
      cardinalCost: cardinalCost,
      diagonalCost: diagonalCost,
    );
  } on TcodLoadException catch (error) {
    markTestSkipped('Native libtcod is unavailable: $error');
  }
  throw StateError('markTestSkipped did not abort the test.');
}
