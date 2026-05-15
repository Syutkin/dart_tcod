import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/path/src/tcod_pathfinder.dart'
    as pathfinder_internal;
import 'package:test/test.dart';

void main() {
  group('TcodPathfinder', () {
    test('is available from the public package entrypoint', () {
      final pathfinder = _createPathfinder();

      expect(pathfinder, isA<TcodPathfinder>());
      expect(TcodPathfinder.path2d, isA<Function>());

      pathfinder.dispose();
    });

    test(
      'create seam configures native buffers and dispose cleans up once',
      () {
        final calls = <String>[];
        ffi.Pointer<bindings.TCOD_Pathfinder>? deletedPathfinder;

        final pathfinder = pathfinder_internal.createTcodPathfinderForTest(
          width: 3,
          height: 2,
          costs: <int>[1, 2, 3, 4, 5, 6],
          cardinalCost: 2,
          diagonalCost: 3,
          createNativePathfinder: ({required width, required height}) {
            calls.add('create:$width:$height');
            return ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(0xD11);
          },
          deleteNativePathfinder: (nativePathfinder) {
            calls.add('delete:${nativePathfinder.address}');
            deletedPathfinder = nativePathfinder;
          },
          configureNativeDistance:
              (nativePathfinder, buffer, {required width}) {
                calls.add('distance:${nativePathfinder.address}:$width');
              },
          configureNativeGraph2d:
              (
                nativePathfinder,
                costs, {
                required width,
                required cardinalCost,
                required diagonalCost,
              }) {
                calls.add(
                  'graph:${nativePathfinder.address}:$width:'
                  '$cardinalCost:$diagonalCost:${costs[4]}',
                );
              },
          configureNativeTraversal:
              (nativePathfinder, buffer, {required width}) {
                calls.add('traversal:${nativePathfinder.address}:$width');
              },
        );

        pathfinder.dispose();
        pathfinder.dispose();

        expect(deletedPathfinder?.address, 0xD11);
        expect(calls, <String>[
          'create:3:2',
          'distance:3345:3',
          'graph:3345:3:2:3:5',
          'traversal:3345:3',
          'delete:3345',
        ]);
      },
    );

    test(
      'validates dimensions, costs, and movement weights before creation',
      () {
        var createCalls = 0;

        pathfinder_internal.TcodPathfinder create({
          int width = 2,
          int height = 2,
          List<int> costs = const <int>[1, 1, 1, 1],
          int cardinalCost = 2,
          int diagonalCost = 3,
        }) {
          return pathfinder_internal.createTcodPathfinderForTest(
            width: width,
            height: height,
            costs: costs,
            cardinalCost: cardinalCost,
            diagonalCost: diagonalCost,
            createNativePathfinder: ({required width, required height}) {
              createCalls++;
              return ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(0xD12);
            },
            deleteNativePathfinder: (_) {},
          );
        }

        expect(() => create(width: 0), throwsA(isA<RangeError>()));
        expect(() => create(height: 0), throwsA(isA<RangeError>()));
        expect(
          () => create(costs: const <int>[1, 1, 1]),
          throwsA(
            isA<ArgumentError>().having((error) => error.name, 'name', 'costs'),
          ),
        );
        expect(() => create(cardinalCost: 0), throwsA(isA<RangeError>()));
        expect(() => create(diagonalCost: -1), throwsA(isA<RangeError>()));
        expect(
          () => create(costs: const <int>[0x80000000, 1, 1, 1]),
          throwsA(isA<RangeError>()),
        );
        expect(createCalls, 0);
      },
    );

    test('addRoot, clear, rebuildFrontier, and resolve route native calls', () {
      final calls = <String>[];
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        rebuildNativeFrontier: () {
          calls.add('rebuild');
        },
        computeNativePathfinder: () {
          calls.add('compute');
        },
      );

      pathfinder.addRoot(1, 1, distance: 7);
      expect(distanceBuffer[4], 7);

      pathfinder.resolve();
      pathfinder.resolve();
      pathfinder.rebuildFrontier();
      pathfinder.clear();
      expect(pathfinder.distanceAt(1, 1), isNull);
      pathfinder.resolve();

      expect(calls, <String>[
        'rebuild',
        'compute',
        'compute',
        'rebuild',
        'rebuild',
        'compute',
      ]);

      pathfinder.dispose();
    });

    test('computeStep rebuilds dirty frontier and stays unresolved', () {
      final calls = <String>[];
      final pathfinder = _createPathfinder(
        rebuildNativeFrontier: () {
          calls.add('rebuild');
        },
        computeNativePathfinder: () {
          calls.add('compute');
        },
        computeStepNativePathfinder: () {
          calls.add('step');
        },
      );

      pathfinder.addRoot(0, 0);
      pathfinder.computeStep();
      pathfinder.computeStep();
      pathfinder.addRoot(1, 1);
      pathfinder.computeStep();
      pathfinder.rebuildFrontier();
      pathfinder.computeStep();
      pathfinder.clear();
      pathfinder.computeStep();
      pathfinder.pathFrom(0, 0);

      expect(calls, <String>[
        'rebuild',
        'step',
        'step',
        'rebuild',
        'step',
        'rebuild',
        'step',
        'rebuild',
        'step',
        'compute',
      ]);

      pathfinder.dispose();
    });

    test('validates public coordinates and root distance', () {
      final pathfinder = _createPathfinder(width: 3, height: 2);

      expect(() => pathfinder.addRoot(-1, 0), throwsA(isA<RangeError>()));
      expect(() => pathfinder.addRoot(3, 0), throwsA(isA<RangeError>()));
      expect(() => pathfinder.addRoot(0, -1), throwsA(isA<RangeError>()));
      expect(() => pathfinder.addRoot(0, 2), throwsA(isA<RangeError>()));
      expect(
        () => pathfinder.addRoot(0, 0, distance: -1),
        throwsA(isA<RangeError>()),
      );
      expect(() => pathfinder.distanceAt(3, 0), throwsA(isA<RangeError>()));
      expect(() => pathfinder.pathFrom(3, 0), throwsA(isA<RangeError>()));
      expect(() => pathfinder.pathTo(3, 0), throwsA(isA<RangeError>()));

      pathfinder.dispose();
    });

    test('distanceAt maps max distance to null', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
      );

      distanceBuffer[5] = 12;

      expect(pathfinder.distanceAt(2, 1), 12);
      expect(pathfinder.distanceAt(0, 0), isNull);

      pathfinder.dispose();
    });

    test('pathFrom and pathTo reconstruct inclusive traversal paths', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      late ffi.Pointer<ffi.Int32> traversalBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        configureNativeTraversal: (_, buffer, {required width}) {
          traversalBuffer = buffer;
        },
        computeNativePathfinder: () {
          distanceBuffer[0] = 0;
          distanceBuffer[4] = 3;
          distanceBuffer[8] = 6;
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 1,
            y: 1,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 2,
            y: 2,
            nextX: 1,
            nextY: 1,
          );
        },
      );

      pathfinder.addRoot(0, 0);

      expect(pathfinder.pathFrom(2, 2), <TcodPathPoint>[
        (x: 2, y: 2),
        (x: 1, y: 1),
        (x: 0, y: 0),
      ]);
      expect(pathfinder.pathTo(2, 2), <TcodPathPoint>[
        (x: 0, y: 0),
        (x: 1, y: 1),
        (x: 2, y: 2),
      ]);
      expect(pathfinder.pathFrom(0, 2), <TcodPathPoint>[(x: 0, y: 2)]);

      pathfinder.dispose();
    });

    test('pathFrom rejects traversal cycles', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      late ffi.Pointer<ffi.Int32> traversalBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        configureNativeTraversal: (_, buffer, {required width}) {
          traversalBuffer = buffer;
        },
        computeNativePathfinder: () {
          distanceBuffer[0] = 1;
          distanceBuffer[1] = 2;
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 0,
            nextX: 1,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 1,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
        },
      );

      expect(() => pathfinder.pathFrom(0, 0), throwsA(isA<StateError>()));

      pathfinder.dispose();
    });

    test('path2d returns a path from start to a reachable goal', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      late ffi.Pointer<ffi.Int32> traversalBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        configureNativeTraversal: (_, buffer, {required width}) {
          traversalBuffer = buffer;
        },
        computeNativePathfinder: () {
          distanceBuffer[0] = 0;
          distanceBuffer[1] = 2;
          distanceBuffer[2] = 4;
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 1,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 2,
            y: 0,
            nextX: 1,
            nextY: 0,
          );
        },
      );

      final path = pathfinder_internal.createTcodPath2dForTest(
        pathfinder: pathfinder,
        start: (x: 0, y: 0),
        goals: <TcodPathPoint>[(x: 2, y: 0)],
      );

      expect(path, <TcodPathPoint>[(x: 0, y: 0), (x: 1, y: 0), (x: 2, y: 0)]);
      expect(
        () => pathfinder.distanceAt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('path2d selects the nearest reachable goal', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      late ffi.Pointer<ffi.Int32> traversalBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        configureNativeTraversal: (_, buffer, {required width}) {
          traversalBuffer = buffer;
        },
        computeNativePathfinder: () {
          distanceBuffer[0] = 0;
          distanceBuffer[2] = 6;
          distanceBuffer[6] = 2;
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 2,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 2,
            nextX: 0,
            nextY: 0,
          );
        },
      );

      expect(
        pathfinder_internal.createTcodPath2dForTest(
          pathfinder: pathfinder,
          start: (x: 0, y: 0),
          goals: <TcodPathPoint>[(x: 2, y: 0), (x: 0, y: 2)],
        ),
        <TcodPathPoint>[(x: 0, y: 0), (x: 0, y: 2)],
      );
    });

    test('path2d keeps goal order when distances tie', () {
      late ffi.Pointer<ffi.Int32> distanceBuffer;
      late ffi.Pointer<ffi.Int32> traversalBuffer;
      final pathfinder = _createPathfinder(
        configureNativeDistance: (_, buffer, {required width}) {
          distanceBuffer = buffer;
        },
        configureNativeTraversal: (_, buffer, {required width}) {
          traversalBuffer = buffer;
        },
        computeNativePathfinder: () {
          distanceBuffer[0] = 0;
          distanceBuffer[2] = 4;
          distanceBuffer[6] = 4;
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 2,
            y: 0,
            nextX: 0,
            nextY: 0,
          );
          _setTraversal(
            traversalBuffer,
            width: 3,
            x: 0,
            y: 2,
            nextX: 0,
            nextY: 0,
          );
        },
      );

      expect(
        pathfinder_internal.createTcodPath2dForTest(
          pathfinder: pathfinder,
          start: (x: 0, y: 0),
          goals: <TcodPathPoint>[(x: 0, y: 2), (x: 2, y: 0)],
        ),
        <TcodPathPoint>[(x: 0, y: 0), (x: 0, y: 2)],
      );
    });

    test('path2d returns an empty path when all goals are unreachable', () {
      final pathfinder = _createPathfinder();

      expect(
        pathfinder_internal.createTcodPath2dForTest(
          pathfinder: pathfinder,
          start: (x: 0, y: 0),
          goals: <TcodPathPoint>[(x: 2, y: 2)],
        ),
        isEmpty,
      );
      expect(
        () => pathfinder.distanceAt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('path2d validates goals and disposes after coordinate errors', () {
      final emptyGoalsPathfinder = _createPathfinder();
      expect(
        () => pathfinder_internal.createTcodPath2dForTest(
          pathfinder: emptyGoalsPathfinder,
          start: (x: 0, y: 0),
          goals: const <TcodPathPoint>[],
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(emptyGoalsPathfinder.distanceAt(0, 0), isNull);
      emptyGoalsPathfinder.dispose();

      final badStartPathfinder = _createPathfinder();
      expect(
        () => pathfinder_internal.createTcodPath2dForTest(
          pathfinder: badStartPathfinder,
          start: (x: -1, y: 0),
          goals: <TcodPathPoint>[(x: 0, y: 0)],
        ),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => badStartPathfinder.distanceAt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );

      final badGoalPathfinder = _createPathfinder();
      expect(
        () => pathfinder_internal.createTcodPath2dForTest(
          pathfinder: badGoalPathfinder,
          start: (x: 0, y: 0),
          goals: <TcodPathPoint>[(x: 3, y: 0)],
        ),
        throwsA(isA<RangeError>()),
      );
      expect(
        () => badGoalPathfinder.distanceAt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('methods reject disposed pathfinder before callbacks', () {
      var rebuildCalls = 0;
      var computeCalls = 0;
      var computeStepCalls = 0;
      final pathfinder = _createPathfinder(
        rebuildNativeFrontier: () {
          rebuildCalls++;
        },
        computeNativePathfinder: () {
          computeCalls++;
        },
        computeStepNativePathfinder: () {
          computeStepCalls++;
        },
      );

      pathfinder.dispose();

      expect(
        () => pathfinder.addRoot(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => pathfinder.clear(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => pathfinder.rebuildFrontier(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => pathfinder.resolve(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => pathfinder.computeStep(),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => pathfinder.distanceAt(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => pathfinder.pathFrom(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => pathfinder.pathTo(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(rebuildCalls, 0);
      expect(computeCalls, 0);
      expect(computeStepCalls, 0);
    });
  });
}

pathfinder_internal.TcodPathfinder _createPathfinder({
  int width = 3,
  int height = 3,
  pathfinder_internal.ConfigureNativePathfinderCallback
      configureNativeDistance =
      _noopConfigure,
  pathfinder_internal.ConfigureNativeGraph2dCallback configureNativeGraph2d =
      _noopConfigureGraph,
  pathfinder_internal.ConfigureNativePathfinderCallback
      configureNativeTraversal =
      _noopConfigure,
  pathfinder_internal.NativePathfinderVoidCallback rebuildNativeFrontier =
      _noopVoid,
  pathfinder_internal.NativePathfinderVoidCallback computeNativePathfinder =
      _noopVoid,
  pathfinder_internal.NativePathfinderVoidCallback computeStepNativePathfinder =
      _noopVoid,
}) {
  return pathfinder_internal.createTcodPathfinderForTest(
    width: width,
    height: height,
    costs: List<int>.filled(width * height, 1),
    createNativePathfinder: ({required width, required height}) =>
        ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(0xD10),
    deleteNativePathfinder: (_) {},
    configureNativeDistance: configureNativeDistance,
    configureNativeGraph2d: configureNativeGraph2d,
    configureNativeTraversal: configureNativeTraversal,
    rebuildNativeFrontier: rebuildNativeFrontier,
    computeNativePathfinder: computeNativePathfinder,
    computeStepNativePathfinder: computeStepNativePathfinder,
  );
}

void _setTraversal(
  ffi.Pointer<ffi.Int32> traversal, {
  required int width,
  required int x,
  required int y,
  required int nextX,
  required int nextY,
}) {
  final offset = (y * width + x) * 2;
  traversal[offset] = nextY;
  traversal[offset + 1] = nextX;
}

void _noopConfigure(
  ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
  ffi.Pointer<ffi.Int32> buffer, {
  required int width,
}) {}

void _noopConfigureGraph(
  ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
  ffi.Pointer<ffi.Int32> costs, {
  required int width,
  required int cardinalCost,
  required int diagonalCost,
}) {}

void _noopVoid() {}
