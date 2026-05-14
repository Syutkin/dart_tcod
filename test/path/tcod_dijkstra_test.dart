import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/map/src/tcod_map.dart' as map_internal;
import 'package:dart_tcod/src/path/src/tcod_dijkstra.dart' as dijkstra_internal;
import 'package:test/test.dart';

void main() {
  group('TcodDijkstra', () {
    test('is available from the public package entrypoint', () {
      final dijkstra = _createDijkstra(_createMap());

      expect(dijkstra, isA<TcodDijkstra>());
    });

    test('create seam passes map handle and dispose calls cleanup once', () {
      final map = _createMap(nativeAddress: 0xB12);
      ffi.Pointer<bindings.TCOD_Map>? capturedMap;
      double? capturedDiagonalCost;
      ffi.Pointer<bindings.TCOD_Dijkstra>? deletedDijkstra;
      var deleteCalls = 0;

      final dijkstra = dijkstra_internal.createTcodDijkstraForTest(
        map: map,
        diagonalCost: 1.0,
        createNativeDijkstra: (nativeMap, {required diagonalCost}) {
          capturedMap = nativeMap;
          capturedDiagonalCost = diagonalCost;
          return ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE12);
        },
        deleteNativeDijkstra: (nativeDijkstra) {
          deleteCalls++;
          deletedDijkstra = nativeDijkstra;
        },
      );

      expect(capturedMap?.address, 0xB12);
      expect(capturedDiagonalCost, 1.0);

      dijkstra.dispose();
      dijkstra.dispose();

      expect(deleteCalls, 1);
      expect(deletedDijkstra?.address, 0xE12);
    });

    test('rejects invalid diagonal cost before native creation', () {
      final map = _createMap();
      var createCalls = 0;

      expect(
        () => dijkstra_internal.createTcodDijkstraForTest(
          map: map,
          diagonalCost: 0,
          createNativeDijkstra: (nativeMap, {required diagonalCost}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE13);
          },
          deleteNativeDijkstra: (_) {},
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'diagonalCost',
          ),
        ),
      );
      expect(
        () => dijkstra_internal.createTcodDijkstraForTest(
          map: map,
          diagonalCost: double.infinity,
          createNativeDijkstra: (nativeMap, {required diagonalCost}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE14);
          },
          deleteNativeDijkstra: (_) {},
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'diagonalCost',
          ),
        ),
      );

      expect(createCalls, 0);
    });

    test('rejects disposed map during creation', () {
      final map = _createMap();
      map.dispose();

      expect(
        () => dijkstra_internal.createTcodDijkstraForTest(
          map: map,
          createNativeDijkstra: (nativeMap, {required diagonalCost}) =>
              ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE15),
          deleteNativeDijkstra: (_) {},
        ),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test('compute distanceTo and setPath validate coordinates and route', () {
      final map = _createMap(width: 5, height: 4);
      ({int x, int y})? capturedCompute;
      ({int x, int y})? capturedDistance;
      ({int x, int y})? capturedSetPath;
      final dijkstra = _createDijkstra(
        map,
        computeNativeDijkstra: (rootX, rootY) {
          capturedCompute = (x: rootX, y: rootY);
        },
        nativeDistanceTo: (x, y) {
          capturedDistance = (x: x, y: y);
          return x == 4 ? -1 : 3.5;
        },
        setNativePath: (destinationX, destinationY) {
          capturedSetPath = (x: destinationX, y: destinationY);
          return true;
        },
      );

      dijkstra.compute(0, 1);
      expect(dijkstra.distanceTo(2, 3), 3.5);
      expect(dijkstra.distanceTo(4, 3), isNull);
      expect(dijkstra.setPath(4, 3), isTrue);
      expect(capturedCompute, (x: 0, y: 1));
      expect(capturedDistance, (x: 4, y: 3));
      expect(capturedSetPath, (x: 4, y: 3));

      final invalidCalls = <({void Function() invoke, String name})>[
        (invoke: () => dijkstra.compute(-1, 0), name: 'x'),
        (invoke: () => dijkstra.compute(5, 0), name: 'x'),
        (invoke: () => dijkstra.compute(0, -1), name: 'y'),
        (invoke: () => dijkstra.compute(0, 4), name: 'y'),
        (invoke: () => dijkstra.distanceTo(-1, 0), name: 'x'),
        (invoke: () => dijkstra.distanceTo(0, 4), name: 'y'),
        (invoke: () => dijkstra.setPath(5, 0), name: 'x'),
        (invoke: () => dijkstra.setPath(0, -1), name: 'y'),
      ];

      for (final invalidCall in invalidCalls) {
        expect(
          invalidCall.invoke,
          throwsA(
            isA<RangeError>().having(
              (error) => error.name,
              'name',
              invalidCall.name,
            ),
          ),
        );
      }
      expect(capturedCompute, (x: 0, y: 1));
      expect(capturedSetPath, (x: 4, y: 3));
    });

    test('query and traversal methods route through callbacks', () {
      int? capturedGetIndex;
      var walkCalls = 0;
      var reverseCalls = 0;
      final dijkstra = _createDijkstra(
        _createMap(),
        nativePathSize: () => 3,
        nativePathIsEmpty: () => false,
        getNativePathPoint: (index) {
          capturedGetIndex = index;
          return (x: index + 1, y: index + 2);
        },
        walkNativePath: () {
          walkCalls++;
          return (x: 1, y: 0);
        },
        reverseNativePath: () {
          reverseCalls++;
        },
      );

      expect(dijkstra.size, 3);
      expect(dijkstra.isEmpty, isFalse);
      expect(dijkstra.get(1), (x: 2, y: 3));
      expect(dijkstra.walk(), (x: 1, y: 0));
      dijkstra.reverse();

      expect(capturedGetIndex, 1);
      expect(walkCalls, 1);
      expect(reverseCalls, 1);
    });

    test('walk returns null when native callback cannot advance', () {
      final dijkstra = _createDijkstra(
        _createMap(),
        walkNativePath: () => null,
      );

      expect(dijkstra.walk(), isNull);
    });

    test('get validates index before native point callback', () {
      var getCalls = 0;
      final dijkstra = _createDijkstra(
        _createMap(),
        nativePathSize: () => 2,
        getNativePathPoint: (index) {
          getCalls++;
          return (x: index, y: index);
        },
      );

      expect(dijkstra.get(0), (x: 0, y: 0));
      expect(
        () => dijkstra.get(-1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(
        () => dijkstra.get(2),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(getCalls, 1);
    });

    test('get rejects empty paths before native point callback', () {
      var getCalls = 0;
      final dijkstra = _createDijkstra(
        _createMap(),
        nativePathSize: () => 0,
        getNativePathPoint: (index) {
          getCalls++;
          return (x: index, y: index);
        },
      );

      expect(
        () => dijkstra.get(0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(getCalls, 0);
    });

    test('methods reject disposed dijkstra before callbacks', () {
      var computeCalls = 0;
      var distanceCalls = 0;
      var setPathCalls = 0;
      var sizeCalls = 0;
      var isEmptyCalls = 0;
      var getCalls = 0;
      var walkCalls = 0;
      var reverseCalls = 0;
      final dijkstra = _createDijkstra(
        _createMap(),
        computeNativeDijkstra: (rootX, rootY) {
          computeCalls++;
        },
        nativeDistanceTo: (x, y) {
          distanceCalls++;
          return 1;
        },
        setNativePath: (destinationX, destinationY) {
          setPathCalls++;
          return true;
        },
        nativePathSize: () {
          sizeCalls++;
          return 2;
        },
        nativePathIsEmpty: () {
          isEmptyCalls++;
          return false;
        },
        getNativePathPoint: (index) {
          getCalls++;
          return (x: index, y: index);
        },
        walkNativePath: () {
          walkCalls++;
          return (x: 1, y: 0);
        },
        reverseNativePath: () {
          reverseCalls++;
        },
      );

      dijkstra.dispose();

      expect(
        () => dijkstra.compute(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => dijkstra.distanceTo(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => dijkstra.setPath(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => dijkstra.size, throwsA(isA<TcodDisposedException>()));
      expect(() => dijkstra.isEmpty, throwsA(isA<TcodDisposedException>()));
      expect(() => dijkstra.get(0), throwsA(isA<TcodDisposedException>()));
      expect(() => dijkstra.walk(), throwsA(isA<TcodDisposedException>()));
      expect(() => dijkstra.reverse(), throwsA(isA<TcodDisposedException>()));

      expect(computeCalls, 0);
      expect(distanceCalls, 0);
      expect(setPathCalls, 0);
      expect(sizeCalls, 0);
      expect(isEmptyCalls, 0);
      expect(getCalls, 0);
      expect(walkCalls, 0);
      expect(reverseCalls, 0);
    });

    test('methods reject disposed source map before callbacks', () {
      final map = _createMap();
      var sizeCalls = 0;
      final dijkstra = _createDijkstra(
        map,
        nativePathSize: () {
          sizeCalls++;
          return 0;
        },
      );

      map.dispose();

      expect(() => dijkstra.size, throwsA(isA<TcodDisposedException>()));
      expect(sizeCalls, 0);

      dijkstra.dispose();
    });
  });
}

map_internal.TcodMap _createMap({
  int width = 5,
  int height = 4,
  int nativeAddress = 0xB11,
}) {
  return map_internal.createTcodMapForTest(
    width: width,
    height: height,
    createNativeMap: ({required width, required height}) =>
        ffi.Pointer<bindings.TCOD_Map>.fromAddress(nativeAddress),
    deleteNativeMap: (_) {},
  );
}

dijkstra_internal.TcodDijkstra _createDijkstra(
  map_internal.TcodMap map, {
  dijkstra_internal.ComputeNativeDijkstraCallback computeNativeDijkstra =
      _noopComputeNativeDijkstra,
  dijkstra_internal.DijkstraDistanceCallback nativeDistanceTo =
      _noopNativeDistanceTo,
  dijkstra_internal.SetNativeDijkstraPathCallback setNativePath =
      _noopSetNativePath,
  dijkstra_internal.NativeDijkstraIntCallback nativePathSize =
      _noopNativePathSize,
  dijkstra_internal.NativeDijkstraBoolCallback nativePathIsEmpty =
      _noopNativePathIsEmpty,
  dijkstra_internal.GetNativeDijkstraPathPointCallback getNativePathPoint =
      _noopGetNativePathPoint,
  dijkstra_internal.WalkNativeDijkstraPathCallback walkNativePath =
      _noopWalkNativePath,
  dijkstra_internal.NativeDijkstraVoidCallback reverseNativePath =
      _noopReverseNativePath,
}) {
  return dijkstra_internal.createTcodDijkstraForTest(
    map: map,
    createNativeDijkstra: (nativeMap, {required diagonalCost}) =>
        ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE11),
    deleteNativeDijkstra: (_) {},
    computeNativeDijkstra: computeNativeDijkstra,
    nativeDistanceTo: nativeDistanceTo,
    setNativePath: setNativePath,
    nativePathSize: nativePathSize,
    nativePathIsEmpty: nativePathIsEmpty,
    getNativePathPoint: getNativePathPoint,
    walkNativePath: walkNativePath,
    reverseNativePath: reverseNativePath,
  );
}

void _noopComputeNativeDijkstra(int rootX, int rootY) {}

double _noopNativeDistanceTo(int x, int y) => -1;

bool _noopSetNativePath(int destinationX, int destinationY) => false;

int _noopNativePathSize() => 0;

bool _noopNativePathIsEmpty() => true;

TcodPathPoint _noopGetNativePathPoint(int index) => (x: 0, y: 0);

TcodPathPoint? _noopWalkNativePath() => null;

void _noopReverseNativePath() {}
