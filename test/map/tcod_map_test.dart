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
      expect(
        () => map.setProperties(0, 0, transparent: true, walkable: true),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(() => map.computeFov(0, 0), throwsA(isA<TcodDisposedException>()));
      expect(() => map.isInFov(0, 0), throwsA(isA<TcodDisposedException>()));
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
