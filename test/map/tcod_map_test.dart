import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/map/src/tcod_map.dart' as internal;
import 'package:dart_tcod/src/map/src/tcod_map_validation.dart' as validation;
import 'package:test/test.dart';

void main() {
  group('TcodMap', () {
    test('is available from the public package entrypoint', () {
      final map = internal.createTcodMapForTest(
        width: 10,
        height: 8,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB11);
        },
        deleteNativeMap: (_) {},
      );

      expect(map, isA<TcodMap>());
      expect(map.width, 10);
      expect(map.height, 8);
      expect(map.cellCount, 80);
      expect(TcodFovAlgorithm.symmetricShadowcast, isA<TcodFovAlgorithm>());
    });

    test('test seam preserves dimensions and dispose calls cleanup once', () {
      final createdPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB12);
      ffi.Pointer<bindings.TCOD_Map>? deletedPointer;
      var deleteCalls = 0;

      final map = internal.createTcodMapForTest(
        width: 12,
        height: 9,
        createNativeMap: ({required int width, required int height}) {
          expect(width, 12);
          expect(height, 9);
          return createdPointer;
        },
        deleteNativeMap: (nativeMap) {
          deleteCalls++;
          deletedPointer = nativeMap;
        },
      );

      expect(map.width, 12);
      expect(map.height, 9);
      expect(map.cellCount, 108);

      map.dispose();
      map.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, createdPointer.address);
    });

    test('rejects invalid dimensions before native callbacks', () {
      var createCalls = 0;

      expect(
        () => internal.createTcodMapForTest(
          width: 0,
          height: 8,
          createNativeMap: ({required int width, required int height}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB13);
          },
          deleteNativeMap: (_) {},
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => internal.createTcodMapForTest(
          width: 10,
          height: -1,
          createNativeMap: ({required int width, required int height}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB14);
          },
          deleteNativeMap: (_) {},
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );

      expect(createCalls, 0);
    });

    test('coordinate validation rejects out-of-bounds cells', () {
      validation.requireValidTcodMapCoordinates(
        width: 3,
        height: 2,
        x: 2,
        y: 1,
      );

      expect(
        () => validation.requireValidTcodMapCoordinates(
          width: 3,
          height: 2,
          x: -1,
          y: 0,
        ),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => validation.requireValidTcodMapCoordinates(
          width: 3,
          height: 2,
          x: 3,
          y: 0,
        ),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => validation.requireValidTcodMapCoordinates(
          width: 3,
          height: 2,
          x: 0,
          y: -1,
        ),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => validation.requireValidTcodMapCoordinates(
          width: 3,
          height: 2,
          x: 0,
          y: 2,
        ),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('clear routes through the injected callback', () {
      ({bool transparent, bool walkable})? capturedClear;
      final map = internal.createTcodMapForTest(
        width: 10,
        height: 8,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB16);
        },
        deleteNativeMap: (_) {},
        clearNativeMap: ({required transparent, required walkable}) {
          capturedClear = (transparent: transparent, walkable: walkable);
        },
      );

      map.clear(transparent: true, walkable: false);

      expect(capturedClear, (transparent: true, walkable: false));
    });

    test('copyFrom routes source handle and updates dimensions', () {
      final source = internal.createTcodMapForTest(
        width: 6,
        height: 5,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB1B);
        },
        deleteNativeMap: (_) {},
      );
      ffi.Pointer<bindings.TCOD_Map>? capturedSource;
      final dest = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB1C);
        },
        deleteNativeMap: (_) {},
        copyNativeMap: (sourceNativeMap) {
          capturedSource = sourceNativeMap;
        },
      );

      dest.copyFrom(source);

      expect(capturedSource?.address, 0xB1B);
      expect(dest.width, 6);
      expect(dest.height, 5);
      expect(dest.cellCount, 30);
    });

    test('copyFrom validates destination and source lifecycle', () {
      var copyCalls = 0;
      final source = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB1D);
        },
        deleteNativeMap: (_) {},
      );
      final dest = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB1E);
        },
        deleteNativeMap: (_) {},
        copyNativeMap: (_) {
          copyCalls++;
        },
      );

      source.dispose();

      expect(
        () => dest.copyFrom(source),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(copyCalls, 0);

      dest.dispose();

      expect(() => dest.copyFrom(dest), throwsA(isA<TcodDisposedException>()));
      expect(copyCalls, 0);
    });

    test('setProperties validates coordinates and routes callback', () {
      ({int x, int y, bool transparent, bool walkable})? capturedProperties;
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB17);
        },
        deleteNativeMap: (_) {},
        setNativeProperties: (x, y, {required transparent, required walkable}) {
          capturedProperties = (
            x: x,
            y: y,
            transparent: transparent,
            walkable: walkable,
          );
        },
      );

      map.setProperties(3, 2, transparent: true, walkable: false);

      expect(capturedProperties, (
        x: 3,
        y: 2,
        transparent: true,
        walkable: false,
      ));
      expect(
        () => map.setProperties(4, 2, transparent: true, walkable: true),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.setProperties(3, 3, transparent: true, walkable: true),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('computeFov validates inputs and routes callback', () {
      ({
        int x,
        int y,
        int maxRadius,
        bool lightWalls,
        TcodFovAlgorithm algorithm,
      })?
      capturedFov;
      final map = internal.createTcodMapForTest(
        width: 5,
        height: 4,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB18);
        },
        deleteNativeMap: (_) {},
        computeNativeFov:
            (
              x,
              y, {
              required maxRadius,
              required lightWalls,
              required algorithm,
            }) {
              capturedFov = (
                x: x,
                y: y,
                maxRadius: maxRadius,
                lightWalls: lightWalls,
                algorithm: algorithm,
              );
            },
      );

      map.computeFov(
        2,
        1,
        maxRadius: 7,
        lightWalls: false,
        algorithm: TcodFovAlgorithm.symmetricShadowcast,
      );

      expect(capturedFov, (
        x: 2,
        y: 1,
        maxRadius: 7,
        lightWalls: false,
        algorithm: TcodFovAlgorithm.symmetricShadowcast,
      ));
      expect(
        () => map.computeFov(-1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.computeFov(2, 4),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => map.computeFov(2, 1, maxRadius: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'maxRadius'),
        ),
      );
    });

    test('computeVisibleFov returns coordinate-indexed visible cells', () {
      ({
        int x,
        int y,
        int maxRadius,
        bool lightWalls,
        TcodFovAlgorithm algorithm,
      })?
      capturedFov;
      final queriedCells = <({int x, int y})>[];
      final map = internal.createTcodMapForTest(
        width: 3,
        height: 2,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB34);
        },
        deleteNativeMap: (_) {},
        computeNativeFov:
            (
              x,
              y, {
              required maxRadius,
              required lightWalls,
              required algorithm,
            }) {
              capturedFov = (
                x: x,
                y: y,
                maxRadius: maxRadius,
                lightWalls: lightWalls,
                algorithm: algorithm,
              );
            },
        isNativeInFov: (x, y) {
          queriedCells.add((x: x, y: y));
          return (x == 0 && y == 1) || (x == 2 && y == 0);
        },
      );

      final visible = map.computeVisibleFov(
        1,
        1,
        maxRadius: 5,
        lightWalls: false,
        algorithm: TcodFovAlgorithm.symmetricShadowcast,
      );

      expect(capturedFov, (
        x: 1,
        y: 1,
        maxRadius: 5,
        lightWalls: false,
        algorithm: TcodFovAlgorithm.symmetricShadowcast,
      ));
      expect(visible, hasLength(3));
      expect(visible.map((column) => column.length), everyElement(2));
      expect(visible[0][0], isFalse);
      expect(visible[0][1], isTrue);
      expect(visible[1][0], isFalse);
      expect(visible[1][1], isFalse);
      expect(visible[2][0], isTrue);
      expect(visible[2][1], isFalse);
      expect(queriedCells, [
        (x: 0, y: 0),
        (x: 0, y: 1),
        (x: 1, y: 0),
        (x: 1, y: 1),
        (x: 2, y: 0),
        (x: 2, y: 1),
      ]);
    });

    test('computeVisibleFov validates inputs like computeFov', () {
      var computeCalls = 0;
      final map = internal.createTcodMapForTest(
        width: 3,
        height: 2,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB35);
        },
        deleteNativeMap: (_) {},
        computeNativeFov:
            (
              _,
              _, {
              required maxRadius,
              required lightWalls,
              required algorithm,
            }) {
              computeCalls++;
            },
      );

      expect(
        () => map.computeVisibleFov(-1, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.computeVisibleFov(2, 2),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
      expect(
        () => map.computeVisibleFov(2, 1, maxRadius: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'maxRadius'),
        ),
      );
      expect(computeCalls, 0);
    });

    test('isInFov validates coordinates and returns callback result', () {
      ({int x, int y})? capturedQuery;
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB19);
        },
        deleteNativeMap: (_) {},
        isNativeInFov: (x, y) {
          capturedQuery = (x: x, y: y);
          return x == 2 && y == 1;
        },
      );

      expect(map.isInFov(2, 1), isTrue);
      expect(capturedQuery, (x: 2, y: 1));
      expect(
        () => map.isInFov(4, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.isInFov(2, -1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('setInFov validates coordinates and routes callback', () {
      ({int x, int y, bool fov})? capturedFov;
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB20);
        },
        deleteNativeMap: (_) {},
        setNativeInFov: (x, y, {required fov}) {
          capturedFov = (x: x, y: y, fov: fov);
        },
      );

      map.setInFov(2, 1, fov: true);

      expect(capturedFov, (x: 2, y: 1, fov: true));
      expect(
        () => map.setInFov(4, 1, fov: false),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.setInFov(2, -1, fov: false),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('isTransparent validates coordinates and returns callback result', () {
      ({int x, int y})? capturedQuery;
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB32);
        },
        deleteNativeMap: (_) {},
        isNativeTransparent: (x, y) {
          capturedQuery = (x: x, y: y);
          return x == 1 && y == 2;
        },
      );

      expect(map.isTransparent(1, 2), isTrue);
      expect(capturedQuery, (x: 1, y: 2));
      expect(
        () => map.isTransparent(4, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.isTransparent(2, -1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('isWalkable validates coordinates and returns callback result', () {
      ({int x, int y})? capturedQuery;
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB33);
        },
        deleteNativeMap: (_) {},
        isNativeWalkable: (x, y) {
          capturedQuery = (x: x, y: y);
          return x == 3 && y == 0;
        },
      );

      expect(map.isWalkable(3, 0), isTrue);
      expect(capturedQuery, (x: 3, y: 0));
      expect(
        () => map.isWalkable(4, 1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
      );
      expect(
        () => map.isWalkable(2, -1),
        throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
      );
    });

    test('public methods throw after dispose', () {
      final map = internal.createTcodMapForTest(
        width: 4,
        height: 3,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB1A);
        },
        deleteNativeMap: (_) {},
      );

      map.dispose();

      expect(() => map.clear(), throwsA(isA<TcodDisposedException>()));
      expect(() => map.copyFrom(map), throwsA(isA<TcodDisposedException>()));
      expect(
        () => map.setProperties(0, 0, transparent: true, walkable: true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => map.computeFov(0, 0), throwsA(isA<TcodDisposedException>()));
      expect(
        () => map.computeVisibleFov(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => map.isInFov(0, 0), throwsA(isA<TcodDisposedException>()));
      expect(
        () => map.setInFov(0, 0, fov: true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => map.isTransparent(0, 0),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => map.isWalkable(0, 0), throwsA(isA<TcodDisposedException>()));
    });

    test('internal handle helper throws after dispose', () {
      final map = internal.createTcodMapForTest(
        width: 10,
        height: 8,
        createNativeMap: ({required int width, required int height}) {
          return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB15);
        },
        deleteNativeMap: (_) {},
      );

      expect(
        internal.nativeMapHandleForOperation(map, operation: 'test').address,
        0xB15,
      );

      map.dispose();

      expect(
        () => internal.nativeMapHandleForOperation(map, operation: 'test'),
        throwsA(isA<TcodDisposedException>()),
      );
    });
  });
}
