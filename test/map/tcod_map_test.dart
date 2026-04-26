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
