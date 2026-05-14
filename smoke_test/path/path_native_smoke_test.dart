import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'native path smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test(
        'open corridor computes and walks a deterministic straight path',
        () {
          _configureNativeRuntime();

          final map = _createMapFromRows(const <String>['.....']);
          final path = TcodPath.createFromMap(
            map,
            diagonalCost: _discouragedDiagonalCost,
          );

          try {
            expect(path.compute(0, 0, 4, 0), isTrue);
            expect(path.origin, (x: 0, y: 0));
            expect(path.destination, (x: 4, y: 0));
            expect(path.size, 4);
            expect(path.isEmpty, isFalse);
            expect(_pathPoints(path), <TcodPathPoint>[
              (x: 1, y: 0),
              (x: 2, y: 0),
              (x: 3, y: 0),
              (x: 4, y: 0),
            ]);

            expect(_walkPoints(path), <TcodPathPoint>[
              (x: 1, y: 0),
              (x: 2, y: 0),
              (x: 3, y: 0),
              (x: 4, y: 0),
            ]);
            expect(path.isEmpty, isTrue);
            expect(path.origin, (x: 4, y: 0));
          } finally {
            path.dispose();
            map.dispose();
          }
        },
      );

      test('single-corridor maze follows the only walkable route', () {
        _configureNativeRuntime();

        final map = _createMapFromRows(const <String>[
          '#######',
          '#######',
          '...#...',
          '##.#.##',
          '##...##',
        ]);
        final path = TcodPath.createFromMap(
          map,
          diagonalCost: _discouragedDiagonalCost,
        );

        try {
          expect(path.compute(0, 2, 6, 2), isTrue);

          const expectedForward = <TcodPathPoint>[
            (x: 1, y: 2),
            (x: 2, y: 2),
            (x: 2, y: 3),
            (x: 2, y: 4),
            (x: 3, y: 4),
            (x: 4, y: 4),
            (x: 4, y: 3),
            (x: 4, y: 2),
            (x: 5, y: 2),
            (x: 6, y: 2),
          ];
          expect(_pathPoints(path), expectedForward);

          expect(_walkPoints(path), expectedForward);
          expect(path.isEmpty, isTrue);
        } finally {
          path.dispose();
          map.dispose();
        }
      });

      test('separated regions report no path', () {
        _configureNativeRuntime();

        final map = _createMapFromRows(const <String>['...', '###', '...']);
        final path = TcodPath.createFromMap(
          map,
          diagonalCost: _discouragedDiagonalCost,
        );

        try {
          expect(path.compute(0, 0, 2, 2), isFalse);
          expect(path.size, 0);
          expect(path.isEmpty, isTrue);
        } finally {
          path.dispose();
          map.dispose();
        }
      });

      test('dijkstra computes distances and walks a selected path', () {
        _configureNativeRuntime();

        final map = _createMapFromRows(const <String>['.....']);
        final dijkstra = TcodDijkstra.create(
          map,
          diagonalCost: _discouragedDiagonalCost,
        );

        try {
          dijkstra.compute(0, 0);

          expect(dijkstra.distanceTo(0, 0), closeTo(0, 0.000001));
          expect(dijkstra.distanceTo(4, 0), closeTo(4, 0.000001));
          expect(dijkstra.setPath(4, 0), isTrue);
          expect(dijkstra.size, 4);
          expect(dijkstra.isEmpty, isFalse);
          expect(_dijkstraPathPoints(dijkstra), <TcodPathPoint>[
            (x: 1, y: 0),
            (x: 2, y: 0),
            (x: 3, y: 0),
            (x: 4, y: 0),
          ]);

          expect(_dijkstraWalkPoints(dijkstra), <TcodPathPoint>[
            (x: 1, y: 0),
            (x: 2, y: 0),
            (x: 3, y: 0),
            (x: 4, y: 0),
          ]);
          expect(dijkstra.isEmpty, isTrue);
        } finally {
          dijkstra.dispose();
          map.dispose();
        }
      });

      test('dijkstra reports unreachable targets', () {
        _configureNativeRuntime();

        final map = _createMapFromRows(const <String>['...', '###', '...']);
        final dijkstra = TcodDijkstra.create(
          map,
          diagonalCost: _discouragedDiagonalCost,
        );

        try {
          dijkstra.compute(0, 0);

          expect(dijkstra.distanceTo(2, 2), isNull);
          expect(dijkstra.setPath(2, 2), isFalse);
          expect(dijkstra.size, 0);
          expect(dijkstra.isEmpty, isTrue);
        } finally {
          dijkstra.dispose();
          map.dispose();
        }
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

TcodMap _createMapFromRows(List<String> rows) {
  if (rows.isEmpty) {
    throw ArgumentError.value(rows, 'rows', 'must not be empty');
  }

  final width = rows.first.length;
  final height = rows.length;
  final map = TcodMap.create(width: width, height: height);
  map.clear(transparent: false, walkable: false);

  for (var y = 0; y < height; y++) {
    final row = rows[y];
    if (row.length != width) {
      map.dispose();
      throw ArgumentError.value(rows, 'rows', 'must be rectangular');
    }

    for (var x = 0; x < width; x++) {
      if (row.codeUnitAt(x) == _walkableCodeUnit) {
        map.setProperties(x, y, transparent: true, walkable: true);
      }
    }
  }

  return map;
}

List<TcodPathPoint> _pathPoints(TcodPath path) {
  return List<TcodPathPoint>.generate(path.size, path.get, growable: false);
}

List<TcodPathPoint> _walkPoints(TcodPath path) {
  final points = <TcodPathPoint>[];
  while (true) {
    final point = path.walk();
    if (point == null) {
      return points;
    }
    points.add(point);
  }
}

List<TcodPathPoint> _dijkstraPathPoints(TcodDijkstra dijkstra) {
  return List<TcodPathPoint>.generate(
    dijkstra.size,
    dijkstra.get,
    growable: false,
  );
}

List<TcodPathPoint> _dijkstraWalkPoints(TcodDijkstra dijkstra) {
  final points = <TcodPathPoint>[];
  while (true) {
    final point = dijkstra.walk();
    if (point == null) {
      return points;
    }
    points.add(point);
  }
}

const int _walkableCodeUnit = 46;
const double _discouragedDiagonalCost = 100;
