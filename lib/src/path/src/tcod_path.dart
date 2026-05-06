import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../map/src/tcod_map.dart';
import '../../map/src/tcod_map_validation.dart';
import '../../wrapper/src/owned_native_resource.dart';
import '../../wrapper/src/path_native_calls.dart';
import 'tcod_path_types.dart';

typedef CreateNativePathCallback =
    ffi.Pointer<bindings.TCOD_Path> Function(
      ffi.Pointer<bindings.TCOD_Map> nativeMap, {
      required double diagonalCost,
    });
typedef DeleteNativePathCallback =
    void Function(ffi.Pointer<bindings.TCOD_Path> nativePath);
typedef ComputeNativePathCallback =
    bool Function(int originX, int originY, int destinationX, int destinationY);
typedef NativePathPointCallback = TcodPathPoint Function();
typedef GetNativePathPointCallback = TcodPathPoint Function(int index);
typedef WalkNativePathCallback =
    TcodPathPoint? Function({required bool recalculateWhenNeeded});
typedef NativePathBoolCallback = bool Function();
typedef NativePathIntCallback = int Function();
typedef NativePathVoidCallback = void Function();

/// Safe owner for a native libtcod path.
final class TcodPath extends OwnedNativeResource {
  TcodPath._(
    this._map,
    this._nativePath,
    this._deleteNativePath,
    this._computeNativePath,
    this._nativePathSize,
    this._nativePathIsEmpty,
    this._getNativePathPoint,
    this._nativePathOrigin,
    this._nativePathDestination,
    this._walkNativePath,
    this._reverseNativePath,
  );

  /// Create a map-backed path using [map] walkability data.
  factory TcodPath.createFromMap(TcodMap map, {double diagonalCost = 1.41}) {
    final nativeCalls = TcodPathNativeCalls.forDefaultRuntime();
    return _createTcodPath(
      map: map,
      diagonalCost: diagonalCost,
      nativeCalls: nativeCalls,
      createNativePath:
          (
            ffi.Pointer<bindings.TCOD_Map> nativeMap, {
            required double diagonalCost,
          }) => nativeCalls.createPathUsingMap(
            nativeMap,
            diagonalCost: diagonalCost,
          ),
      deleteNativePath: nativeCalls.deletePath,
    );
  }

  final TcodMap _map;
  ffi.Pointer<bindings.TCOD_Path> _nativePath;
  final DeleteNativePathCallback _deleteNativePath;
  final ComputeNativePathCallback _computeNativePath;
  final NativePathIntCallback _nativePathSize;
  final NativePathBoolCallback _nativePathIsEmpty;
  final GetNativePathPointCallback _getNativePathPoint;
  final NativePathPointCallback _nativePathOrigin;
  final NativePathPointCallback _nativePathDestination;
  final WalkNativePathCallback _walkNativePath;
  final NativePathVoidCallback _reverseNativePath;

  /// Compute a path from origin to destination.
  bool compute(int originX, int originY, int destinationX, int destinationY) {
    ensureReady('compute');
    _requireCoordinates(originX, originY);
    _requireCoordinates(destinationX, destinationY);
    return _computeNativePath(originX, originY, destinationX, destinationY);
  }

  /// The current number of steps in this path.
  int get size {
    ensureReady('size');
    return _nativePathSize();
  }

  /// Whether this path has no remaining steps.
  bool get isEmpty {
    ensureReady('isEmpty');
    return _nativePathIsEmpty();
  }

  /// Return the path step at [index].
  TcodPathPoint get(int index) {
    ensureReady('get');
    final currentSize = _nativePathSize();
    if (currentSize == 0) {
      throw RangeError.value(index, 'index', 'path is empty');
    }
    if (index < 0 || index >= currentSize) {
      throw RangeError.range(index, 0, currentSize - 1, 'index');
    }
    return _getNativePathPoint(index);
  }

  /// Return the current path origin.
  TcodPathPoint get origin {
    ensureReady('origin');
    return _nativePathOrigin();
  }

  /// Return the current path destination.
  TcodPathPoint get destination {
    ensureReady('destination');
    return _nativePathDestination();
  }

  /// Walk one step along this path.
  TcodPathPoint? walk({bool recalculateWhenNeeded = true}) {
    ensureReady('walk');
    return _walkNativePath(recalculateWhenNeeded: recalculateWhenNeeded);
  }

  /// Reverse this path in-place.
  void reverse() {
    ensureReady('reverse');
    _reverseNativePath();
  }

  @override
  void disposeResource() {
    final nativePath = _nativePath;
    _nativePath = ffi.nullptr;
    _deleteNativePath(nativePath);
  }

  void ensureReady(String operation) {
    ensureNotDisposed(operation);
    nativeMapHandleForOperation(_map, operation: '$operation path map');
  }

  void _requireCoordinates(int x, int y) {
    requireValidTcodMapCoordinates(
      width: _map.width,
      height: _map.height,
      x: x,
      y: y,
    );
  }
}

TcodPath createTcodPathForTest({
  required TcodMap map,
  double diagonalCost = 1.41,
  required CreateNativePathCallback createNativePath,
  required DeleteNativePathCallback deleteNativePath,
  ComputeNativePathCallback computeNativePath = _noopComputeNativePath,
  NativePathIntCallback nativePathSize = _noopNativePathSize,
  NativePathBoolCallback nativePathIsEmpty = _noopNativePathIsEmpty,
  GetNativePathPointCallback getNativePathPoint = _noopGetNativePathPoint,
  NativePathPointCallback nativePathOrigin = _noopNativePathPoint,
  NativePathPointCallback nativePathDestination = _noopNativePathPoint,
  WalkNativePathCallback walkNativePath = _noopWalkNativePath,
  NativePathVoidCallback reverseNativePath = _noopReverseNativePath,
}) {
  return _createTcodPath(
    map: map,
    diagonalCost: diagonalCost,
    createNativePath: createNativePath,
    deleteNativePath: deleteNativePath,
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

TcodPath _createTcodPath({
  required TcodMap map,
  required double diagonalCost,
  TcodPathNativeCalls? nativeCalls,
  required CreateNativePathCallback createNativePath,
  required DeleteNativePathCallback deleteNativePath,
  ComputeNativePathCallback? computeNativePath,
  NativePathIntCallback? nativePathSize,
  NativePathBoolCallback? nativePathIsEmpty,
  GetNativePathPointCallback? getNativePathPoint,
  NativePathPointCallback? nativePathOrigin,
  NativePathPointCallback? nativePathDestination,
  WalkNativePathCallback? walkNativePath,
  NativePathVoidCallback? reverseNativePath,
}) {
  requireValidTcodPathDiagonalCost(diagonalCost);
  final nativeMap = nativeMapHandleForOperation(map, operation: 'create path');
  final nativePath = createNativePath(nativeMap, diagonalCost: diagonalCost);

  final path = TcodPath._(
    map,
    nativePath,
    deleteNativePath,
    computeNativePath ??
        (originX, originY, destinationX, destinationY) =>
            nativeCalls!.computePath(
              nativePath,
              originX,
              originY,
              destinationX,
              destinationY,
            ),
    nativePathSize ?? (() => nativeCalls!.pathSize(nativePath)),
    nativePathIsEmpty ?? (() => nativeCalls!.pathIsEmpty(nativePath)),
    getNativePathPoint ??
        ((index) => nativeCalls!.getPathPoint(nativePath, index)),
    nativePathOrigin ?? (() => nativeCalls!.getPathOrigin(nativePath)),
    nativePathDestination ??
        (() => nativeCalls!.getPathDestination(nativePath)),
    walkNativePath ??
        ({required bool recalculateWhenNeeded}) => nativeCalls!.walkPath(
          nativePath,
          recalculateWhenNeeded: recalculateWhenNeeded,
        ),
    reverseNativePath ?? (() => nativeCalls!.reversePath(nativePath)),
  );
  path.registerNativeFinalizer(nativePath, deleteNativePath);
  return path;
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
