import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/map/src/tcod_map.dart' as map_internal;
import 'package:dart_tcod/src/path/src/tcod_path.dart' as path_internal;
import 'package:test/test.dart';

void main() {
  group('TcodPath', () {
    test('is available from the public package entrypoint', () {
      final map = _createMap();
      final path = path_internal.createTcodPathForTest(
        map: map,
        createNativePath: (nativeMap, {required diagonalCost}) =>
            bindings.TCOD_path_t.fromAddress(0xC11),
        deleteNativePath: (_) {},
      );

      expect(path, isA<TcodPath>());
    });

    test('create seam passes map handle and dispose calls cleanup once', () {
      final map = _createMap(nativeAddress: 0xB12);
      ffi.Pointer<bindings.TCOD_Map>? capturedMap;
      double? capturedDiagonalCost;
      bindings.TCOD_path_t? deletedPath;
      var deleteCalls = 0;

      final path = path_internal.createTcodPathForTest(
        map: map,
        diagonalCost: 1.0,
        createNativePath: (nativeMap, {required diagonalCost}) {
          capturedMap = nativeMap;
          capturedDiagonalCost = diagonalCost;
          return bindings.TCOD_path_t.fromAddress(0xC12);
        },
        deleteNativePath: (nativePath) {
          deleteCalls++;
          deletedPath = nativePath;
        },
      );

      expect(capturedMap?.address, 0xB12);
      expect(capturedDiagonalCost, 1.0);

      path.dispose();
      path.dispose();

      expect(deleteCalls, 1);
      expect(deletedPath?.address, 0xC12);
    });

    test('rejects invalid diagonal cost before native creation', () {
      final map = _createMap();
      var createCalls = 0;

      expect(
        () => path_internal.createTcodPathForTest(
          map: map,
          diagonalCost: 0,
          createNativePath: (nativeMap, {required diagonalCost}) {
            createCalls++;
            return bindings.TCOD_path_t.fromAddress(0xC13);
          },
          deleteNativePath: (_) {},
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
        () => path_internal.createTcodPathForTest(
          map: map,
          diagonalCost: double.infinity,
          createNativePath: (nativeMap, {required diagonalCost}) {
            createCalls++;
            return bindings.TCOD_path_t.fromAddress(0xC14);
          },
          deleteNativePath: (_) {},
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
        () => path_internal.createTcodPathForTest(
          map: map,
          createNativePath: (nativeMap, {required diagonalCost}) =>
              bindings.TCOD_path_t.fromAddress(0xC15),
          deleteNativePath: (_) {},
        ),
        throwsA(isA<TcodDisposedException>()),
      );
    });

    test(
      'compute validates coordinates and routes through native callback',
      () {
        final map = _createMap(width: 5, height: 4);
        ({int ox, int oy, int dx, int dy})? capturedCompute;
        final path = _createPath(
          map,
          computeNativePath: (originX, originY, destinationX, destinationY) {
            capturedCompute = (
              ox: originX,
              oy: originY,
              dx: destinationX,
              dy: destinationY,
            );
            return true;
          },
        );

        expect(path.compute(0, 1, 4, 3), isTrue);
        expect(capturedCompute, (ox: 0, oy: 1, dx: 4, dy: 3));

        final invalidComputes = <({void Function() invoke, String name})>[
          (invoke: () => path.compute(-1, 0, 4, 3), name: 'x'),
          (invoke: () => path.compute(5, 0, 4, 3), name: 'x'),
          (invoke: () => path.compute(0, -1, 4, 3), name: 'y'),
          (invoke: () => path.compute(0, 4, 4, 3), name: 'y'),
          (invoke: () => path.compute(0, 0, -1, 3), name: 'x'),
          (invoke: () => path.compute(0, 0, 5, 3), name: 'x'),
          (invoke: () => path.compute(0, 0, 4, -1), name: 'y'),
          (invoke: () => path.compute(0, 0, 4, 4), name: 'y'),
        ];

        for (final invalidCompute in invalidComputes) {
          expect(
            invalidCompute.invoke,
            throwsA(
              isA<RangeError>().having(
                (error) => error.name,
                'name',
                invalidCompute.name,
              ),
            ),
          );
        }
        expect(capturedCompute, (ox: 0, oy: 1, dx: 4, dy: 3));
      },
    );

    test('query and traversal methods route through native callbacks', () {
      final map = _createMap();
      int? capturedGetIndex;
      bool? capturedWalkRecalculate;
      var reverseCalls = 0;
      final path = _createPath(
        map,
        nativePathSize: () => 3,
        nativePathIsEmpty: () => false,
        getNativePathPoint: (index) {
          capturedGetIndex = index;
          return (x: index + 1, y: index + 2);
        },
        nativePathOrigin: () => (x: 0, y: 0),
        nativePathDestination: () => (x: 4, y: 3),
        walkNativePath: ({required recalculateWhenNeeded}) {
          capturedWalkRecalculate = recalculateWhenNeeded;
          return (x: 1, y: 0);
        },
        reverseNativePath: () {
          reverseCalls++;
        },
      );

      expect(path.size, 3);
      expect(path.isEmpty, isFalse);
      expect(path.get(1), (x: 2, y: 3));
      expect(path.origin, (x: 0, y: 0));
      expect(path.destination, (x: 4, y: 3));
      expect(path.walk(recalculateWhenNeeded: false), (x: 1, y: 0));
      path.reverse();

      expect(capturedGetIndex, 1);
      expect(capturedWalkRecalculate, isFalse);
      expect(reverseCalls, 1);
    });

    test('walk returns null when native callback cannot advance', () {
      final path = _createPath(
        _createMap(),
        walkNativePath: ({required recalculateWhenNeeded}) => null,
      );

      expect(path.walk(), isNull);
    });

    test('get validates index before native point callback', () {
      var getCalls = 0;
      final path = _createPath(
        _createMap(),
        nativePathSize: () => 2,
        getNativePathPoint: (index) {
          getCalls++;
          return (x: index, y: index);
        },
      );

      expect(path.get(0), (x: 0, y: 0));
      expect(
        () => path.get(-1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(
        () => path.get(2),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(getCalls, 1);
    });

    test('get rejects empty paths before native point callback', () {
      var getCalls = 0;
      final path = _createPath(
        _createMap(),
        nativePathSize: () => 0,
        getNativePathPoint: (index) {
          getCalls++;
          return (x: index, y: index);
        },
      );

      expect(
        () => path.get(0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'index'),
        ),
      );
      expect(getCalls, 0);
    });

    test('methods reject disposed path before callbacks', () {
      var computeCalls = 0;
      var sizeCalls = 0;
      var isEmptyCalls = 0;
      var getCalls = 0;
      var originCalls = 0;
      var destinationCalls = 0;
      var walkCalls = 0;
      var reverseCalls = 0;
      final path = _createPath(
        _createMap(),
        computeNativePath: (originX, originY, destinationX, destinationY) {
          computeCalls++;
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
        nativePathOrigin: () {
          originCalls++;
          return (x: 0, y: 0);
        },
        nativePathDestination: () {
          destinationCalls++;
          return (x: 1, y: 1);
        },
        walkNativePath: ({required recalculateWhenNeeded}) {
          walkCalls++;
          return (x: 1, y: 0);
        },
        reverseNativePath: () {
          reverseCalls++;
        },
      );

      path.dispose();

      expect(() => path.size, throwsA(isA<TcodDisposedException>()));
      expect(() => path.isEmpty, throwsA(isA<TcodDisposedException>()));
      expect(
        () => path.compute(0, 0, 1, 1),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => path.get(0), throwsA(isA<TcodDisposedException>()));
      expect(() => path.origin, throwsA(isA<TcodDisposedException>()));
      expect(() => path.destination, throwsA(isA<TcodDisposedException>()));
      expect(() => path.walk(), throwsA(isA<TcodDisposedException>()));
      expect(() => path.reverse(), throwsA(isA<TcodDisposedException>()));

      expect(computeCalls, 0);
      expect(sizeCalls, 0);
      expect(isEmptyCalls, 0);
      expect(getCalls, 0);
      expect(originCalls, 0);
      expect(destinationCalls, 0);
      expect(walkCalls, 0);
      expect(reverseCalls, 0);
    });

    test('methods reject disposed source map before callbacks', () {
      final map = _createMap();
      var sizeCalls = 0;
      final path = _createPath(
        map,
        nativePathSize: () {
          sizeCalls++;
          return 0;
        },
      );

      map.dispose();

      expect(() => path.size, throwsA(isA<TcodDisposedException>()));
      expect(sizeCalls, 0);

      path.dispose();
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

path_internal.TcodPath _createPath(
  map_internal.TcodMap map, {
  path_internal.ComputeNativePathCallback computeNativePath =
      _noopComputeNativePath,
  path_internal.NativePathIntCallback nativePathSize = _noopNativePathSize,
  path_internal.NativePathBoolCallback nativePathIsEmpty =
      _noopNativePathIsEmpty,
  path_internal.GetNativePathPointCallback getNativePathPoint =
      _noopGetNativePathPoint,
  path_internal.NativePathPointCallback nativePathOrigin = _noopNativePathPoint,
  path_internal.NativePathPointCallback nativePathDestination =
      _noopNativePathPoint,
  path_internal.WalkNativePathCallback walkNativePath = _noopWalkNativePath,
  path_internal.NativePathVoidCallback reverseNativePath =
      _noopReverseNativePath,
}) {
  return path_internal.createTcodPathForTest(
    map: map,
    createNativePath: (nativeMap, {required diagonalCost}) =>
        bindings.TCOD_path_t.fromAddress(0xC11),
    deleteNativePath: (_) {},
    computeNativePath: computeNativePath,
    nativePathSize: nativePathSize,
    nativePathIsEmpty: nativePathIsEmpty,
    getNativePathPoint: getNativePathPoint,
    nativePathOrigin: nativePathOrigin,
    nativePathDestination: nativePathDestination,
    walkNativePath: walkNativePath,
    reverseNativePath: reverseNativePath,
  );
}

bool _noopComputeNativePath(
  int originX,
  int originY,
  int destinationX,
  int destinationY,
) => false;

int _noopNativePathSize() => 0;

bool _noopNativePathIsEmpty() => true;

TcodPathPoint _noopGetNativePathPoint(int index) => (x: 0, y: 0);

TcodPathPoint _noopNativePathPoint() => (x: 0, y: 0);

TcodPathPoint? _noopWalkNativePath({required bool recalculateWhenNeeded}) =>
    null;

void _noopReverseNativePath() {}
