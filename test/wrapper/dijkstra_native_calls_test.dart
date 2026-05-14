import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _DijkstraNewNative =
    ffi.Pointer<bindings.TCOD_Dijkstra> Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Float,
    );
typedef _DijkstraDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Dijkstra>);
typedef _DijkstraComputeNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Dijkstra>, ffi.Int, ffi.Int);
typedef _DijkstraDistanceNative =
    ffi.Float Function(ffi.Pointer<bindings.TCOD_Dijkstra>, ffi.Int, ffi.Int);
typedef _DijkstraPathSetNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Dijkstra>, ffi.Int, ffi.Int);
typedef _DijkstraIsEmptyNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Dijkstra>);
typedef _DijkstraSizeNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Dijkstra>);
typedef _DijkstraGetNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Dijkstra>,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _DijkstraWalkNative =
    ffi.Bool Function(
      ffi.Pointer<bindings.TCOD_Dijkstra>,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _DijkstraReverseNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Dijkstra>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Dijkstra> _createdDijkstra = ffi.nullptr;
({int mapAddress, double diagonalCost})? _capturedCreateArgs;
int? _deletedDijkstraAddress;
({int dijkstraAddress, int rootX, int rootY})? _capturedComputeArgs;
({int dijkstraAddress, int x, int y})? _capturedDistanceArgs;
({int dijkstraAddress, int x, int y})? _capturedPathSetArgs;
int? _capturedIsEmptyAddress;
int? _capturedSizeAddress;
({int dijkstraAddress, int index})? _capturedGetArgs;
int? _capturedWalkAddress;
int? _capturedReverseAddress;
double _nextDistance = -1;
bool _nextPathSetResult = false;
bool _nextIsEmptyResult = false;
int _nextSizeResult = 0;
bool _nextWalkResult = false;
String? _nextDijkstraErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodDijkstraNativeCalls', () {
    test('createDijkstraUsingMap routes to TCOD_dijkstra_new', () {
      _createdDijkstra = ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE21);
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final map = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB21);

      final dijkstra = calls.createDijkstraUsingMap(map, diagonalCost: 1.41);

      expect(dijkstra.address, 0xE21);
      expect(_capturedCreateArgs?.mapAddress, 0xB21);
      expect(_capturedCreateArgs?.diagonalCost, closeTo(1.41, 0.000001));
    });

    test('deleteDijkstra routes to TCOD_dijkstra_delete', () {
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final dijkstra = ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE22);

      calls.deleteDijkstra(dijkstra);

      expect(_deletedDijkstraAddress, 0xE22);
    });

    test('createDijkstraUsingMap converts null allocation to exception', () {
      _nextDijkstraErrorMessage = 'Could not allocate dijkstra.';
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final map = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB22);

      expect(
        () => calls.createDijkstraUsingMap(map, diagonalCost: 1.41),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_dijkstra_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not allocate dijkstra.',
              ),
        ),
      );
    });

    test('createDijkstraUsingMap rejects invalid diagonal cost before FFI', () {
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final map = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB23);

      expect(
        () => calls.createDijkstraUsingMap(map, diagonalCost: 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.createDijkstraUsingMap(map, diagonalCost: double.nan),
        throwsA(isA<ArgumentError>()),
      );
      expect(_capturedCreateArgs, isNull);
    });

    test('compute distance and path_set route arguments', () {
      _nextDistance = 12.5;
      _nextPathSetResult = true;
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final dijkstra = ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE24);

      calls.computeDijkstra(dijkstra, 1, 2);
      expect(calls.distanceTo(dijkstra, 3, 4), 12.5);
      expect(calls.setPath(dijkstra, 5, 6), isTrue);

      expect(_capturedComputeArgs, (
        dijkstraAddress: 0xE24,
        rootX: 1,
        rootY: 2,
      ));
      expect(_capturedDistanceArgs, (dijkstraAddress: 0xE24, x: 3, y: 4));
      expect(_capturedPathSetArgs, (dijkstraAddress: 0xE24, x: 5, y: 6));
    });

    test('path queries and reverse route to native symbols', () {
      _nextIsEmptyResult = true;
      _nextSizeResult = 7;
      _nextWalkResult = true;
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final dijkstra = ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE25);

      expect(calls.pathIsEmpty(dijkstra), isTrue);
      expect(calls.pathSize(dijkstra), 7);
      expect(calls.getPathPoint(dijkstra, 2), (x: 12, y: 22));
      expect(calls.walkPath(dijkstra), (x: 5, y: 6));
      calls.reversePath(dijkstra);

      expect(_capturedIsEmptyAddress, 0xE25);
      expect(_capturedSizeAddress, 0xE25);
      expect(_capturedGetArgs, (dijkstraAddress: 0xE25, index: 2));
      expect(_capturedWalkAddress, 0xE25);
      expect(_capturedReverseAddress, 0xE25);
    });

    test('walkPath returns null when native walk cannot advance', () {
      final calls = TcodDijkstraNativeCalls(_fakeBindings);
      final dijkstra = ffi.Pointer<bindings.TCOD_Dijkstra>.fromAddress(0xE26);

      expect(calls.walkPath(dijkstra), isNull);
      expect(_capturedWalkAddress, 0xE26);
    });

    test('methods reject null pointers', () {
      final calls = TcodDijkstraNativeCalls(_fakeBindings);

      expect(
        () => calls.createDijkstraUsingMap(ffi.nullptr, diagonalCost: 1.41),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.deleteDijkstra(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.computeDijkstra(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.distanceTo(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.setPath(ffi.nullptr, 0, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.pathIsEmpty(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
      expect(() => calls.pathSize(ffi.nullptr), throwsA(isA<ArgumentError>()));
      expect(
        () => calls.getPathPoint(ffi.nullptr, 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(() => calls.walkPath(ffi.nullptr), throwsA(isA<ArgumentError>()));
      expect(
        () => calls.reversePath(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_dijkstra_new' => ffi.Pointer.fromFunction<_DijkstraNewNative>(
      _fakeDijkstraNew,
    ).cast<T>(),
    'TCOD_dijkstra_delete' => ffi.Pointer.fromFunction<_DijkstraDeleteNative>(
      _fakeDijkstraDelete,
    ).cast<T>(),
    'TCOD_dijkstra_compute' => ffi.Pointer.fromFunction<_DijkstraComputeNative>(
      _fakeDijkstraCompute,
    ).cast<T>(),
    'TCOD_dijkstra_get_distance' =>
      ffi.Pointer.fromFunction<_DijkstraDistanceNative>(
        _fakeDijkstraDistance,
        -1.0,
      ).cast<T>(),
    'TCOD_dijkstra_path_set' =>
      ffi.Pointer.fromFunction<_DijkstraPathSetNative>(
        _fakeDijkstraPathSet,
        false,
      ).cast<T>(),
    'TCOD_dijkstra_is_empty' =>
      ffi.Pointer.fromFunction<_DijkstraIsEmptyNative>(
        _fakeDijkstraIsEmpty,
        false,
      ).cast<T>(),
    'TCOD_dijkstra_size' => ffi.Pointer.fromFunction<_DijkstraSizeNative>(
      _fakeDijkstraSize,
      0,
    ).cast<T>(),
    'TCOD_dijkstra_get' => ffi.Pointer.fromFunction<_DijkstraGetNative>(
      _fakeDijkstraGet,
    ).cast<T>(),
    'TCOD_dijkstra_path_walk' => ffi.Pointer.fromFunction<_DijkstraWalkNative>(
      _fakeDijkstraWalk,
      false,
    ).cast<T>(),
    'TCOD_dijkstra_reverse' => ffi.Pointer.fromFunction<_DijkstraReverseNative>(
      _fakeDijkstraReverse,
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

ffi.Pointer<bindings.TCOD_Dijkstra> _fakeDijkstraNew(
  ffi.Pointer<bindings.TCOD_Map> map,
  double diagonalCost,
) {
  _capturedCreateArgs = (mapAddress: map.address, diagonalCost: diagonalCost);
  if (_nextDijkstraErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdDijkstra;
}

void _fakeDijkstraDelete(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
  _deletedDijkstraAddress = dijkstra.address;
}

void _fakeDijkstraCompute(
  ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
  int rootX,
  int rootY,
) {
  _capturedComputeArgs = (
    dijkstraAddress: dijkstra.address,
    rootX: rootX,
    rootY: rootY,
  );
}

double _fakeDijkstraDistance(
  ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
  int x,
  int y,
) {
  _capturedDistanceArgs = (dijkstraAddress: dijkstra.address, x: x, y: y);
  return _nextDistance;
}

bool _fakeDijkstraPathSet(
  ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
  int x,
  int y,
) {
  _capturedPathSetArgs = (dijkstraAddress: dijkstra.address, x: x, y: y);
  return _nextPathSetResult;
}

bool _fakeDijkstraIsEmpty(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
  _capturedIsEmptyAddress = dijkstra.address;
  return _nextIsEmptyResult;
}

int _fakeDijkstraSize(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
  _capturedSizeAddress = dijkstra.address;
  return _nextSizeResult;
}

void _fakeDijkstraGet(
  ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
  int index,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedGetArgs = (dijkstraAddress: dijkstra.address, index: index);
  x.value = index + 10;
  y.value = index + 20;
}

bool _fakeDijkstraWalk(
  ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  _capturedWalkAddress = dijkstra.address;
  x.value = 5;
  y.value = 6;
  return _nextWalkResult;
}

void _fakeDijkstraReverse(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
  _capturedReverseAddress = dijkstra.address;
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

  _createdDijkstra = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedDijkstraAddress = null;
  _capturedComputeArgs = null;
  _capturedDistanceArgs = null;
  _capturedPathSetArgs = null;
  _capturedIsEmptyAddress = null;
  _capturedSizeAddress = null;
  _capturedGetArgs = null;
  _capturedWalkAddress = null;
  _capturedReverseAddress = null;
  _nextDistance = -1;
  _nextPathSetResult = false;
  _nextIsEmptyResult = false;
  _nextSizeResult = 0;
  _nextWalkResult = false;
  _nextDijkstraErrorMessage = null;
}
