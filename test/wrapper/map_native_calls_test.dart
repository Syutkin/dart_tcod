import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _MapNewNative =
    ffi.Pointer<bindings.TCOD_Map> Function(ffi.Int, ffi.Int);
typedef _MapDeleteNative = ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>);
typedef _MapClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Uint8, ffi.Uint8);
typedef _MapSetPropertiesNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Uint8,
      ffi.Uint8,
    );
typedef _MapComputeFovNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Uint8,
      ffi.Int,
    );
typedef _MapIsInFovNative =
    ffi.Uint8 Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Int, ffi.Int);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Map> _createdMapPointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Map>? _deletedMap;
({int address, int transparent, int walkable})? _capturedClearArgs;
({int address, int x, int y, int transparent, int walkable})?
_capturedSetPropertiesArgs;
({int address, int x, int y, int maxRadius, int lightWalls, int algorithm})?
_capturedComputeFovArgs;
({int address, int x, int y})? _capturedIsInFovArgs;
int _nextComputeFovResult = 0;
int _nextIsInFovResult = 0;
String? _nextMapErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodMapNativeCalls', () {
    test('createMap routes to TCOD_map_new', () {
      _createdMapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB21);
      final calls = TcodMapNativeCalls(_fakeBindings);

      final map = calls.createMap(width: 10, height: 8);

      expect(map.address, 0xB21);
      expect(_capturedCreateArgs, (width: 10, height: 8));
    });

    test('deleteMap routes to TCOD_map_delete', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB22);

      calls.deleteMap(mapPointer);

      expect(_deletedMap?.address, 0xB22);
    });

    test('clearMap routes bools to TCOD_map_clear', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB23);

      calls.clearMap(mapPointer, transparent: true, walkable: false);

      expect(_capturedClearArgs, (address: 0xB23, transparent: 1, walkable: 0));
    });

    test('setProperties routes bools to TCOD_map_set_properties', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB24);

      calls.setProperties(mapPointer, 2, 3, transparent: false, walkable: true);

      expect(_capturedSetPropertiesArgs, (
        address: 0xB24,
        x: 2,
        y: 3,
        transparent: 0,
        walkable: 1,
      ));
    });

    test('computeFov routes arguments to TCOD_map_compute_fov', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB25);

      calls.computeFov(
        mapPointer,
        4,
        5,
        maxRadius: 9,
        lightWalls: false,
        algorithm: bindings.TCOD_fov_algorithm_t.FOV_SYMMETRIC_SHADOWCAST,
      );

      expect(_capturedComputeFovArgs, (
        address: 0xB25,
        x: 4,
        y: 5,
        maxRadius: 9,
        lightWalls: 0,
        algorithm: 13,
      ));
    });

    test('isInFov routes query and returns native bool result', () {
      _nextIsInFovResult = 1;
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB26);

      final isInFov = calls.isInFov(mapPointer, 6, 7);

      expect(isInFov, isTrue);
      expect(_capturedIsInFovArgs, (address: 0xB26, x: 6, y: 7));
    });

    test('createMap converts null creation into TcodNativeException', () {
      _nextMapErrorMessage = 'Could not allocate map.';
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.createMap(width: 10, height: 8),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_map_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not allocate map.',
              ),
        ),
      );
    });

    test('computeFov converts native failures into TcodNativeException', () {
      _nextComputeFovResult = bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT.value;
      _nextMapErrorMessage = 'Point of view is out of bounds.';
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB27);

      expect(
        () => calls.computeFov(mapPointer, 99, 1),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_map_compute_fov',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Point of view is out of bounds.',
              ),
        ),
      );
    });

    test('createMap rejects invalid dimensions before native FFI calls', () {
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.createMap(width: 0, height: 8),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => calls.createMap(width: 10, height: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );

      expect(_capturedCreateArgs, isNull);
    });

    test('deleteMap rejects null pointers', () {
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.deleteMap(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(_deletedMap, isNull);
    });

    test('map operation methods reject null pointers', () {
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.clearMap(ffi.nullptr, transparent: true, walkable: true),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.setProperties(
          ffi.nullptr,
          0,
          0,
          transparent: true,
          walkable: true,
        ),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.computeFov(ffi.nullptr, 0, 0),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.isInFov(ffi.nullptr, 0, 0),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
    });

    test('computeFov rejects negative radius before FFI calls', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB28);

      expect(
        () => calls.computeFov(mapPointer, 0, 0, maxRadius: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'maxRadius'),
        ),
      );
      expect(_capturedComputeFovArgs, isNull);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_map_new' => ffi.Pointer.fromFunction<_MapNewNative>(
      _fakeMapNew,
    ).cast<T>(),
    'TCOD_map_delete' => ffi.Pointer.fromFunction<_MapDeleteNative>(
      _fakeMapDelete,
    ).cast<T>(),
    'TCOD_map_clear' => ffi.Pointer.fromFunction<_MapClearNative>(
      _fakeMapClear,
    ).cast<T>(),
    'TCOD_map_set_properties' =>
      ffi.Pointer.fromFunction<_MapSetPropertiesNative>(
        _fakeMapSetProperties,
      ).cast<T>(),
    'TCOD_map_compute_fov' => ffi.Pointer.fromFunction<_MapComputeFovNative>(
      _fakeMapComputeFov,
      -1,
    ).cast<T>(),
    'TCOD_map_is_in_fov' => ffi.Pointer.fromFunction<_MapIsInFovNative>(
      _fakeMapIsInFov,
      0,
    ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<bindings.TCOD_Map> _fakeMapNew(int width, int height) {
  _capturedCreateArgs = (width: width, height: height);
  if (_nextMapErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdMapPointer;
}

void _fakeMapDelete(ffi.Pointer<bindings.TCOD_Map> map) {
  _deletedMap = map;
}

void _fakeMapClear(
  ffi.Pointer<bindings.TCOD_Map> map,
  int transparent,
  int walkable,
) {
  _capturedClearArgs = (
    address: map.address,
    transparent: transparent,
    walkable: walkable,
  );
}

void _fakeMapSetProperties(
  ffi.Pointer<bindings.TCOD_Map> map,
  int x,
  int y,
  int transparent,
  int walkable,
) {
  _capturedSetPropertiesArgs = (
    address: map.address,
    x: x,
    y: y,
    transparent: transparent,
    walkable: walkable,
  );
}

int _fakeMapComputeFov(
  ffi.Pointer<bindings.TCOD_Map> map,
  int x,
  int y,
  int maxRadius,
  int lightWalls,
  int algorithm,
) {
  _capturedComputeFovArgs = (
    address: map.address,
    x: x,
    y: y,
    maxRadius: maxRadius,
    lightWalls: lightWalls,
    algorithm: algorithm,
  );
  if (_nextMapErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextComputeFovResult;
}

int _fakeMapIsInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
  _capturedIsInFovArgs = (address: map.address, x: x, y: y);
  return _nextIsInFovResult;
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
}

void _setFakeErrorMessage(String message) {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
  }

  _fakeErrorPointer = message
      .toNativeUtf8(allocator: pkg_ffi.calloc)
      .cast<ffi.Char>();
}

void _resetFakeState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }

  _createdMapPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedMap = null;
  _capturedClearArgs = null;
  _capturedSetPropertiesArgs = null;
  _capturedComputeFovArgs = null;
  _capturedIsInFovArgs = null;
  _nextComputeFovResult = 0;
  _nextIsInFovResult = 0;
  _nextMapErrorMessage = null;
}
