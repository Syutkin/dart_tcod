import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _PathNewUsingMapNative =
    bindings.TCOD_path_t Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Float);
typedef _PathDeleteNative = ffi.Void Function(bindings.TCOD_path_t);
typedef _PathComputeNative =
    ffi.Bool Function(bindings.TCOD_path_t, ffi.Int, ffi.Int, ffi.Int, ffi.Int);
typedef _PathWalkNative =
    ffi.Bool Function(
      bindings.TCOD_path_t,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
      ffi.Bool,
    );
typedef _PathIsEmptyNative = ffi.Bool Function(bindings.TCOD_path_t);
typedef _PathSizeNative = ffi.Int Function(bindings.TCOD_path_t);
typedef _PathGetNative =
    ffi.Void Function(
      bindings.TCOD_path_t,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _PathGetEndpointNative =
    ffi.Void Function(
      bindings.TCOD_path_t,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _PathReverseNative = ffi.Void Function(bindings.TCOD_path_t);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
bindings.TCOD_path_t _createdPathPointer = ffi.nullptr;
({int mapAddress, double diagonalCost})? _capturedCreateArgs;
bindings.TCOD_path_t? _deletedPath;
({int pathAddress, int ox, int oy, int dx, int dy})? _capturedComputeArgs;
({int pathAddress, bool recalculateWhenNeeded})? _capturedWalkArgs;
({int pathAddress, int index})? _capturedGetArgs;
int? _capturedIsEmptyPathAddress;
int? _capturedSizePathAddress;
int? _capturedOriginPathAddress;
int? _capturedDestinationPathAddress;
int? _capturedReversePathAddress;
bool _nextComputeResult = false;
bool _nextWalkResult = false;
bool _nextIsEmptyResult = false;
int _nextSizeResult = 0;
String? _nextPathErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodPathNativeCalls', () {
    test('createPathUsingMap routes to TCOD_path_new_using_map', () {
      _createdPathPointer = bindings.TCOD_path_t.fromAddress(0xC21);
      final calls = TcodPathNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB21);

      final path = calls.createPathUsingMap(mapPointer, diagonalCost: 1.41);

      expect(path.address, 0xC21);
      expect(_capturedCreateArgs?.mapAddress, 0xB21);
      expect(_capturedCreateArgs?.diagonalCost, closeTo(1.41, 0.000001));
    });

    test('deletePath routes to TCOD_path_delete', () {
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC22);

      calls.deletePath(pathPointer);

      expect(_deletedPath?.address, 0xC22);
    });

    test('computePath routes coordinates and returns native bool result', () {
      _nextComputeResult = true;
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC23);

      final computed = calls.computePath(pathPointer, 1, 2, 3, 4);

      expect(computed, isTrue);
      expect(_capturedComputeArgs, (
        pathAddress: 0xC23,
        ox: 1,
        oy: 2,
        dx: 3,
        dy: 4,
      ));
    });

    test('pathIsEmpty and pathSize route queries', () {
      _nextIsEmptyResult = true;
      _nextSizeResult = 7;
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC24);

      expect(calls.pathIsEmpty(pathPointer), isTrue);
      expect(calls.pathSize(pathPointer), 7);
      expect(_capturedIsEmptyPathAddress, 0xC24);
      expect(_capturedSizePathAddress, 0xC24);
    });

    test('getPathPoint reads native out parameters', () {
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC25);

      final point = calls.getPathPoint(pathPointer, 2);

      expect(point, (x: 12, y: 22));
      expect(_capturedGetArgs, (pathAddress: 0xC25, index: 2));
    });

    test('getPathOrigin and getPathDestination read native out parameters', () {
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC26);

      final origin = calls.getPathOrigin(pathPointer);
      final destination = calls.getPathDestination(pathPointer);

      expect(origin, (x: 1, y: 2));
      expect(destination, (x: 8, y: 9));
      expect(_capturedOriginPathAddress, 0xC26);
      expect(_capturedDestinationPathAddress, 0xC26);
    });

    test('walkPath returns point when native walk advances', () {
      _nextWalkResult = true;
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC27);

      final point = calls.walkPath(pathPointer, recalculateWhenNeeded: false);

      expect(point, (x: 5, y: 6));
      expect(_capturedWalkArgs, (
        pathAddress: 0xC27,
        recalculateWhenNeeded: false,
      ));
    });

    test('walkPath returns null when native walk cannot advance', () {
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC28);

      final point = calls.walkPath(pathPointer, recalculateWhenNeeded: true);

      expect(point, isNull);
      expect(_capturedWalkArgs, (
        pathAddress: 0xC28,
        recalculateWhenNeeded: true,
      ));
    });

    test('reversePath routes to TCOD_path_reverse', () {
      final calls = TcodPathNativeCalls(_fakeBindings);
      final pathPointer = bindings.TCOD_path_t.fromAddress(0xC29);

      calls.reversePath(pathPointer);

      expect(_capturedReversePathAddress, 0xC29);
    });

    test(
      'createPathUsingMap converts null creation into TcodNativeException',
      () {
        _nextPathErrorMessage = 'Could not allocate path.';
        final calls = TcodPathNativeCalls(_fakeBindings);
        final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2A);

        expect(
          () => calls.createPathUsingMap(mapPointer, diagonalCost: 1.41),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_path_new_using_map',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not allocate path.',
                ),
          ),
        );
      },
    );

    test(
      'createPathUsingMap rejects invalid diagonal cost before FFI calls',
      () {
        final calls = TcodPathNativeCalls(_fakeBindings);
        final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB2B);

        expect(
          () => calls.createPathUsingMap(mapPointer, diagonalCost: 0),
          throwsA(
            isA<ArgumentError>().having(
              (error) => error.name,
              'name',
              'diagonalCost',
            ),
          ),
        );
        expect(
          () => calls.createPathUsingMap(mapPointer, diagonalCost: double.nan),
          throwsA(
            isA<ArgumentError>().having(
              (error) => error.name,
              'name',
              'diagonalCost',
            ),
          ),
        );
        expect(_capturedCreateArgs, isNull);
      },
    );

    test('path operation methods reject null pointers', () {
      final calls = TcodPathNativeCalls(_fakeBindings);

      expect(
        () => calls.createPathUsingMap(ffi.nullptr, diagonalCost: 1.41),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.deletePath(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.computePath(ffi.nullptr, 0, 0, 1, 1),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.pathIsEmpty(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.pathSize(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.getPathPoint(ffi.nullptr, 0),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.getPathOrigin(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.getPathDestination(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.walkPath(ffi.nullptr, recalculateWhenNeeded: true),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.reversePath(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_path_new_using_map' =>
      ffi.Pointer.fromFunction<_PathNewUsingMapNative>(
        _fakePathNewUsingMap,
      ).cast<T>(),
    'TCOD_path_delete' => ffi.Pointer.fromFunction<_PathDeleteNative>(
      _fakePathDelete,
    ).cast<T>(),
    'TCOD_path_compute' => ffi.Pointer.fromFunction<_PathComputeNative>(
      _fakePathCompute,
      false,
    ).cast<T>(),
    'TCOD_path_walk' => ffi.Pointer.fromFunction<_PathWalkNative>(
      _fakePathWalk,
      false,
    ).cast<T>(),
    'TCOD_path_is_empty' => ffi.Pointer.fromFunction<_PathIsEmptyNative>(
      _fakePathIsEmpty,
      false,
    ).cast<T>(),
    'TCOD_path_size' => ffi.Pointer.fromFunction<_PathSizeNative>(
      _fakePathSize,
      0,
    ).cast<T>(),
    'TCOD_path_get' => ffi.Pointer.fromFunction<_PathGetNative>(
      _fakePathGet,
    ).cast<T>(),
    'TCOD_path_get_origin' => ffi.Pointer.fromFunction<_PathGetEndpointNative>(
      _fakePathGetOrigin,
    ).cast<T>(),
    'TCOD_path_get_destination' =>
      ffi.Pointer.fromFunction<_PathGetEndpointNative>(
        _fakePathGetDestination,
      ).cast<T>(),
    'TCOD_path_reverse' => ffi.Pointer.fromFunction<_PathReverseNative>(
      _fakePathReverse,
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

bindings.TCOD_path_t _fakePathNewUsingMap(
  ffi.Pointer<bindings.TCOD_Map> map,
  double diagonalCost,
) {
  _capturedCreateArgs = (mapAddress: map.address, diagonalCost: diagonalCost);
  if (_nextPathErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdPathPointer;
}

void _fakePathDelete(bindings.TCOD_path_t path) {
  _deletedPath = path;
}

bool _fakePathCompute(
  bindings.TCOD_path_t path,
  int ox,
  int oy,
  int dx,
  int dy,
) {
  _capturedComputeArgs = (
    pathAddress: path.address,
    ox: ox,
    oy: oy,
    dx: dx,
    dy: dy,
  );
  return _nextComputeResult;
}

bool _fakePathWalk(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
  bool recalculateWhenNeeded,
) {
  _capturedWalkArgs = (
    pathAddress: path.address,
    recalculateWhenNeeded: recalculateWhenNeeded,
  );
  x.value = 5;
  y.value = 6;
  return _nextWalkResult;
}

bool _fakePathIsEmpty(bindings.TCOD_path_t path) {
  _capturedIsEmptyPathAddress = path.address;
  return _nextIsEmptyResult;
}

int _fakePathSize(bindings.TCOD_path_t path) {
  _capturedSizePathAddress = path.address;
  return _nextSizeResult;
}

void _fakePathGet(
  bindings.TCOD_path_t path,
  int index,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedGetArgs = (pathAddress: path.address, index: index);
  x.value = 10 + index;
  y.value = 20 + index;
}

void _fakePathGetOrigin(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedOriginPathAddress = path.address;
  x.value = 1;
  y.value = 2;
}

void _fakePathGetDestination(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedDestinationPathAddress = path.address;
  x.value = 8;
  y.value = 9;
}

void _fakePathReverse(bindings.TCOD_path_t path) {
  _capturedReversePathAddress = path.address;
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

  _createdPathPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedPath = null;
  _capturedComputeArgs = null;
  _capturedWalkArgs = null;
  _capturedGetArgs = null;
  _capturedIsEmptyPathAddress = null;
  _capturedSizePathAddress = null;
  _capturedOriginPathAddress = null;
  _capturedDestinationPathAddress = null;
  _capturedReversePathAddress = null;
  _nextComputeResult = false;
  _nextWalkResult = false;
  _nextIsEmptyResult = false;
  _nextSizeResult = 0;
  _nextPathErrorMessage = null;
}
