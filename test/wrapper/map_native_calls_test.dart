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
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Bool, ffi.Bool);
typedef _MapCopyNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Pointer<bindings.TCOD_Map>,
    );
typedef _MapSetPropertiesNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
      ffi.Bool,
    );
typedef _MapComputeFovNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
      ffi.Int,
    );
typedef _MapIsInFovNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Int, ffi.Int);
typedef _MapSetInFovNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
    );
typedef _MapIsTransparentNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Int, ffi.Int);
typedef _MapIsWalkableNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Int, ffi.Int);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Map> _createdMapPointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Map>? _deletedMap;
({int address, bool transparent, bool walkable})? _capturedClearArgs;
({int sourceAddress, int destAddress})? _capturedCopyArgs;
({int address, int x, int y, bool transparent, bool walkable})?
_capturedSetPropertiesArgs;
({int address, int x, int y, int maxRadius, bool lightWalls, int algorithm})?
_capturedComputeFovArgs;
({int address, int x, int y})? _capturedIsInFovArgs;
({int address, int x, int y, bool fov})? _capturedSetInFovArgs;
({int address, int x, int y})? _capturedIsTransparentArgs;
({int address, int x, int y})? _capturedIsWalkableArgs;
int _nextCopyResult = 0;
int _nextComputeFovResult = 0;
bool _nextIsInFovResult = false;
bool _nextIsTransparentResult = false;
bool _nextIsWalkableResult = false;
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

      expect(_capturedClearArgs, (
        address: 0xB23,
        transparent: true,
        walkable: false,
      ));
    });

    test('copyMap routes to TCOD_map_copy', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final sourcePointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2A);
      final destPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2B);

      calls.copyMap(sourcePointer, destPointer);

      expect(_capturedCopyArgs, (sourceAddress: 0xB2A, destAddress: 0xB2B));
    });

    test('setProperties routes bools to TCOD_map_set_properties', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB24);

      calls.setProperties(mapPointer, 2, 3, transparent: false, walkable: true);

      expect(_capturedSetPropertiesArgs, (
        address: 0xB24,
        x: 2,
        y: 3,
        transparent: false,
        walkable: true,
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
        lightWalls: false,
        algorithm: 13,
      ));
    });

    test('isInFov routes query and returns native bool result', () {
      _nextIsInFovResult = true;
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB26);

      final isInFov = calls.isInFov(mapPointer, 6, 7);

      expect(isInFov, isTrue);
      expect(_capturedIsInFovArgs, (address: 0xB26, x: 6, y: 7));
    });

    test('setInFov routes bool to TCOD_map_set_in_fov', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2F);

      calls.setInFov(mapPointer, 8, 9, true);

      expect(_capturedSetInFovArgs, (address: 0xB2F, x: 8, y: 9, fov: true));
    });

    test('isTransparent routes query and returns native bool result', () {
      _nextIsTransparentResult = true;
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB30);

      final isTransparent = calls.isTransparent(mapPointer, 1, 2);

      expect(isTransparent, isTrue);
      expect(_capturedIsTransparentArgs, (address: 0xB30, x: 1, y: 2));
    });

    test('isWalkable routes query and returns native bool result', () {
      _nextIsWalkableResult = true;
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB31);

      final isWalkable = calls.isWalkable(mapPointer, 3, 4);

      expect(isWalkable, isTrue);
      expect(_capturedIsWalkableArgs, (address: 0xB31, x: 3, y: 4));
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

    test('copyMap converts native failures into TcodNativeException', () {
      _nextCopyResult = bindings.TCOD_Error.TCOD_E_OUT_OF_MEMORY.value;
      _nextMapErrorMessage = 'Out of memory while reallocating dest.';
      final calls = TcodMapNativeCalls(_fakeBindings);
      final sourcePointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2C);
      final destPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2D);

      expect(
        () => calls.copyMap(sourcePointer, destPointer),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_map_copy',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Out of memory while reallocating dest.',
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
        () => calls.copyMap(
          ffi.nullptr,
          ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB29),
        ),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.copyMap(
          ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2E),
          ffi.nullptr,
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
      expect(
        () => calls.setInFov(ffi.nullptr, 0, 0, true),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.isTransparent(ffi.nullptr, 0, 0),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.isWalkable(ffi.nullptr, 0, 0),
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
    'TCOD_map_copy' => ffi.Pointer.fromFunction<_MapCopyNative>(
      _fakeMapCopy,
      -1,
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
      false,
    ).cast<T>(),
    'TCOD_map_set_in_fov' => ffi.Pointer.fromFunction<_MapSetInFovNative>(
      _fakeMapSetInFov,
    ).cast<T>(),
    'TCOD_map_is_transparent' =>
      ffi.Pointer.fromFunction<_MapIsTransparentNative>(
        _fakeMapIsTransparent,
        false,
      ).cast<T>(),
    'TCOD_map_is_walkable' => ffi.Pointer.fromFunction<_MapIsWalkableNative>(
      _fakeMapIsWalkable,
      false,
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
  bool transparent,
  bool walkable,
) {
  _capturedClearArgs = (
    address: map.address,
    transparent: transparent,
    walkable: walkable,
  );
}

int _fakeMapCopy(
  ffi.Pointer<bindings.TCOD_Map> source,
  ffi.Pointer<bindings.TCOD_Map> dest,
) {
  _capturedCopyArgs = (
    sourceAddress: source.address,
    destAddress: dest.address,
  );
  if (_nextMapErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextCopyResult;
}

void _fakeMapSetProperties(
  ffi.Pointer<bindings.TCOD_Map> map,
  int x,
  int y,
  bool transparent,
  bool walkable,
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
  bool lightWalls,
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

bool _fakeMapIsInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
  _capturedIsInFovArgs = (address: map.address, x: x, y: y);
  return _nextIsInFovResult;
}

void _fakeMapSetInFov(
  ffi.Pointer<bindings.TCOD_Map> map,
  int x,
  int y,
  bool fov,
) {
  _capturedSetInFovArgs = (address: map.address, x: x, y: y, fov: fov);
}

bool _fakeMapIsTransparent(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
  _capturedIsTransparentArgs = (address: map.address, x: x, y: y);
  return _nextIsTransparentResult;
}

bool _fakeMapIsWalkable(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
  _capturedIsWalkableArgs = (address: map.address, x: x, y: y);
  return _nextIsWalkableResult;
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
  _capturedCopyArgs = null;
  _capturedSetPropertiesArgs = null;
  _capturedComputeFovArgs = null;
  _capturedIsInFovArgs = null;
  _capturedSetInFovArgs = null;
  _capturedIsTransparentArgs = null;
  _capturedIsWalkableArgs = null;
  _nextCopyResult = 0;
  _nextComputeFovResult = 0;
  _nextIsInFovResult = false;
  _nextIsTransparentResult = false;
  _nextIsWalkableResult = false;
  _nextMapErrorMessage = null;
}
