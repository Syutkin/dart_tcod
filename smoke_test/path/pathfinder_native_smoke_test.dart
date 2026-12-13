import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'TcodPathfinder native smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('constructs from a graph and resolves only up to the goal', () {
        final graph = TcodSimpleGraph(
          cost: [
            [1],
            [1],
            [1],
            [1],
          ],
        );
        final pathfinder = TcodPathfinder(graph);
        addTearDown(pathfinder.dispose);
        pathfinder.addRoot((x: 0, y: 0));

        pathfinder.resolve(goal: (x: 1, y: 0));
        expect(pathfinder.distance, [
          [0],
          [2],
          [null],
          [null],
        ]);
        expect(pathfinder.pathTo((x: 2, y: 0)), [
          (x: 0, y: 0),
          (x: 1, y: 0),
          (x: 2, y: 0),
        ]);
        pathfinder.resolve();
        expect(pathfinder.distance, [
          [0],
          [2],
          [4],
          [6],
        ]);
      });

      test('computes diagonal paths on an open grid', () {
        final pathfinder = TcodPathfinder.create2d(
          width: 5,
          height: 5,
          costs: List<int>.filled(25, 1),
        );
        addTearDown(pathfinder.dispose);

        pathfinder.addRoot((x: 0, y: 0));

        expect(pathfinder.pathTo((x: 3, y: 3)), <TcodPathPoint>[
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
        final pathfinder = TcodPathfinder.create2d(
          width: 5,
          height: 5,
          costs: costs,
        );
        addTearDown(pathfinder.dispose);

        pathfinder.addRoot((x: 0, y: 0));

        expect(pathfinder.pathTo((x: 2, y: 0)), <TcodPathPoint>[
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
        final pathfinder = TcodPathfinder.create2d(
          width: 5,
          height: 5,
          costs: costs,
        );
        addTearDown(pathfinder.dispose);

        pathfinder.addRoot((x: 0, y: 2));

        final path = pathfinder.pathTo((x: 4, y: 2));
        expect(path.first, (x: 0, y: 2));
        expect(path.last, (x: 4, y: 2));
        expect(path, isNot(contains((x: 2, y: 2))));
      });

      test('supports 4-way movement when diagonal cost is zero', () {
        final pathfinder = TcodPathfinder.create2d(
          width: 5,
          height: 5,
          costs: List<int>.filled(25, 1),
          diagonalCost: 0,
        );
        addTearDown(pathfinder.dispose);

        pathfinder.addRoot((x: 0, y: 0));

        final path = pathfinder.pathTo((x: 2, y: 2));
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
        final pathfinder = TcodPathfinder.create2d(
          width: 5,
          height: 5,
          costs: costs,
        );
        addTearDown(pathfinder.dispose);

        pathfinder.addRoot((x: 0, y: 0));

        expect(pathfinder.pathTo((x: 4, y: 4)), <TcodPathPoint>[(x: 4, y: 4)]);
      });

      test('steps a weighted search from multiple roots and can reset', () {
        final pathfinder = TcodPathfinder.create2d(
          width: 6,
          height: 1,
          costs: [1, 2, 1, -1, 1, 1],
        );
        addTearDown(pathfinder.dispose);
        pathfinder.addRoot((x: 0, y: 0), distance: 3);
        pathfinder.addRoot((x: 5, y: 0));

        pathfinder.computeStep();
        expect(pathfinder.distanceAt(4, 0), 2);
        expect(pathfinder.distanceAt(1, 0), isNull);

        expect(pathfinder.pathTo((x: 2, y: 0)), [
          (x: 0, y: 0),
          (x: 1, y: 0),
          (x: 2, y: 0),
        ]);
        expect(pathfinder.distanceAt(2, 0), 9);
        expect(pathfinder.pathFrom((x: 4, y: 0)), [(x: 4, y: 0), (x: 5, y: 0)]);
        expect(pathfinder.distanceAt(3, 0), isNull);

        pathfinder.clear();
        pathfinder.resolve();
        expect(pathfinder.distanceAt(2, 0), isNull);
        pathfinder.addRoot((x: 2, y: 0));
        expect(pathfinder.pathTo((x: 0, y: 0)), [
          (x: 2, y: 0),
          (x: 1, y: 0),
          (x: 0, y: 0),
        ]);
      });

      test('distances outside the Int32 range stay unreachable', () {
        final pathfinder = TcodPathfinder.create2d(
          width: 3,
          height: 1,
          costs: [1, 1, 0x7fffffff],
          cardinalCost: 2,
        );
        addTearDown(pathfinder.dispose);
        pathfinder.addRoot((x: 0, y: 0), distance: 0x7ffffffc);
        pathfinder.resolve();
        expect(pathfinder.distanceAt(1, 0), 0x7ffffffe);
        expect(pathfinder.distanceAt(2, 0), isNull);
      });

      test('path2d selects the cheapest reachable goal', () {
        expect(
          TcodPathfinder.path2d(
            width: 3,
            height: 2,
            costs: [1, 20, 1, 1, 1, 1],
            start: (x: 0, y: 0),
            goals: [(x: 1, y: 0), (x: 2, y: 1)],
          ),
          [(x: 0, y: 0), (x: 1, y: 1), (x: 2, y: 1)],
        );
      });
    },
  );
}
