import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/path/src/tcod_pathfinder.dart' as internal;
import 'package:dart_tcod/src/wrapper/src/pathfinder_native_calls.dart';
import 'package:test/test.dart';

void main() {
  test(
    'cost, distance, and traversal use column order on a rectangular map',
    () {
      final cost = [
        [1, 4],
        [2, 5],
        [3, 6],
      ];
      final graph = TcodSimpleGraph(cost: cost, cardinal: 0, diagonal: 1);
      cost[2][1] = 9;
      expect(graph.width, 3);
      expect(graph.height, 2);
      expect(graph.costAt((x: 2, y: 1)), 6);
      expect(graph.cardinal, 0);
      expect(graph.diagonal, 1);
      expect(
        () => TcodSimpleGraph(
          cost: [
            [1],
            [1, 2],
          ],
        ),
        throwsArgumentError,
      );
      expect(() => TcodSimpleGraph(cost: []), throwsRangeError);
      expect(
        () => TcodSimpleGraph(
          cost: [
            [1],
          ],
          diagonal: -1,
        ),
        throwsRangeError,
      );
      expect(() => graph.costAt((x: 3, y: 0)), throwsRangeError);

      final path = internal.createTcodPathfinderForTest(graph, _FakeFrontier());
      addTearDown(path.dispose);
      path.addRoot((x: 0, y: 0));
      path.resolve();
      expect(path.distance, [
        [0, null],
        [null, 5],
        [8, null],
      ]);
      expect(path.traversal[2][0], (x: 1, y: 1));
      expect(path.traversal[1][1], (x: 0, y: 0));
    },
  );

  test('resolve up to a goal preserves work for another search', () {
    final path = _pathfinder([1, 1, 1, 1, 1]);
    path.addRoot((x: 0, y: 0));
    path.resolve(goal: (x: 1, y: 0));

    expect(path.distance, [
      [0],
      [2],
      [null],
      [null],
      [null],
    ]);
    expect(path.pathTo((x: 2, y: 0)), [
      (x: 0, y: 0),
      (x: 1, y: 0),
      (x: 2, y: 0),
    ]);
    path.resolve();
    expect(path.distance, [
      [0],
      [2],
      [4],
      [6],
      [8],
    ]);
    expect(path.traversal[4][0], (x: 3, y: 0));

    final snapshot = path.distance;
    snapshot[0][0] = 100;
    expect(path.distanceAt(0, 0), 0);
  });

  test('a new cheaper root improves an earlier route', () {
    final path = _pathfinder([1, 1, 1, 1, 1]);
    path.addRoot((x: 0, y: 0));
    expect(path.pathTo((x: 3, y: 0)).first, (x: 0, y: 0));
    path.addRoot((x: 4, y: 0));
    expect(path.pathTo((x: 3, y: 0)), [(x: 4, y: 0), (x: 3, y: 0)]);
    expect(path.distanceAt(3, 0), 2);

    path.addRoot((x: 3, y: 0), distance: 4);
    expect(path.pathFrom((x: 3, y: 0)).last, (x: 4, y: 0));
  });

  test('skips stale queue entries before expanding a cell', () {
    final path = _pathfinder([1, 1, 1, 1]);
    path.addRoot((x: 0, y: 0), distance: 4);
    path.addRoot((x: 0, y: 0));
    path.computeStep();
    path.computeStep();
    path.computeStep();
    expect(path.distanceAt(3, 0), 6);
  });

  test('frontier rebuild preserves paths and clear drops the roots', () {
    final path = _pathfinder([1, 3, 0, 1]);
    path.addRoot((x: 0, y: 0));
    path.computeStep();
    path.rebuildFrontier();
    path.resolve();
    expect(path.distance, [
      [0],
      [6],
      [null],
      [null],
    ]);
    expect(path.pathFrom((x: 3, y: 0)), [(x: 3, y: 0)]);
    path.clear();
    path.resolve();
    expect(path.distance, [
      [null],
      [null],
      [null],
      [null],
    ]);
  });

  test('validates roots and releases the frontier exactly once', () {
    final frontier = _FakeFrontier();
    final path = _pathfinder([1, 1], frontier: frontier);
    expect(() => path.addRoot((x: 2, y: 0)), throwsRangeError);
    expect(() => path.addRoot((x: 0, y: 0), distance: -1), throwsRangeError);
    expect(() => path.resolve(goal: (x: -1, y: 0)), throwsRangeError);
    path.dispose();
    path.dispose();
    expect(frontier.disposeCount, 1);
    expect(path.resolve, throwsA(isA<TcodDisposedException>()));
    expect(() => path.distance, throwsA(isA<TcodDisposedException>()));
    expect(
      () => path.pathTo((x: 0, y: 0)),
      throwsA(isA<TcodDisposedException>()),
    );
  });

  test('path2d rejects an empty goal list before loading libtcod', () {
    expect(
      () => TcodPathfinder.path2d(
        width: 1,
        height: 1,
        costs: [1],
        start: (x: 0, y: 0),
        goals: [],
      ),
      throwsArgumentError,
    );
  });
}

TcodPathfinder _pathfinder(List<int> costs, {_FakeFrontier? frontier}) {
  final path = internal.createTcodPathfinderForTest(
    TcodSimpleGraph.fromFlat(width: costs.length, height: 1, costs: costs),
    frontier ?? _FakeFrontier(),
  );
  addTearDown(path.dispose);
  return path;
}

final class _FakeFrontier implements PathfinderFrontier {
  final _nodes = <PathfinderNode>[];
  int disposeCount = 0;

  @override
  void push(TcodPathPoint point, int distance) {
    _nodes.add((point: point, distance: distance));
    _nodes.sort((a, b) => a.distance.compareTo(b.distance));
  }

  @override
  PathfinderNode? pop() => _nodes.isEmpty ? null : _nodes.removeAt(0);

  @override
  void clear() => _nodes.clear();

  @override
  void dispose() => disposeCount++;
}
