import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../map/src/tcod_map.dart';
import '../../map/src/tcod_map_validation.dart';
import '../../wrapper/src/dijkstra_native_calls.dart';
import '../../wrapper/src/owned_native_resource.dart';
import 'tcod_path_types.dart';

typedef CreateNativeDijkstraCallback =
    ffi.Pointer<bindings.TCOD_Dijkstra> Function(
      ffi.Pointer<bindings.TCOD_Map> nativeMap, {
      required double diagonalCost,
    });
typedef DeleteNativeDijkstraCallback =
    void Function(ffi.Pointer<bindings.TCOD_Dijkstra> nativeDijkstra);
typedef ComputeNativeDijkstraCallback = void Function(int rootX, int rootY);
typedef DijkstraDistanceCallback = double Function(int x, int y);
typedef SetNativeDijkstraPathCallback =
    bool Function(int destinationX, int destinationY);
typedef GetNativeDijkstraPathPointCallback = TcodPathPoint Function(int index);
typedef WalkNativeDijkstraPathCallback = TcodPathPoint? Function();
typedef NativeDijkstraBoolCallback = bool Function();
typedef NativeDijkstraIntCallback = int Function();
typedef NativeDijkstraVoidCallback = void Function();

/// Safe owner for a native libtcod Dijkstra pathfinder.
final class TcodDijkstra extends OwnedNativeResource {
  TcodDijkstra._(
    this._map,
    this._nativeDijkstra,
    this._deleteNativeDijkstra,
    this._computeNativeDijkstra,
    this._nativeDistanceTo,
    this._setNativePath,
    this._nativePathSize,
    this._nativePathIsEmpty,
    this._getNativePathPoint,
    this._walkNativePath,
    this._reverseNativePath,
  );

  /// Create a map-backed Dijkstra pathfinder using [map] walkability data.
  factory TcodDijkstra.create(TcodMap map, {double diagonalCost = 1.41}) {
    final nativeCalls = TcodDijkstraNativeCalls.forDefaultRuntime();
    return _createTcodDijkstra(
      map: map,
      diagonalCost: diagonalCost,
      nativeCalls: nativeCalls,
      createNativeDijkstra:
          (
            ffi.Pointer<bindings.TCOD_Map> nativeMap, {
            required double diagonalCost,
          }) => nativeCalls.createDijkstraUsingMap(
            nativeMap,
            diagonalCost: diagonalCost,
          ),
      deleteNativeDijkstra: nativeCalls.deleteDijkstra,
    );
  }

  final TcodMap _map;
  ffi.Pointer<bindings.TCOD_Dijkstra> _nativeDijkstra;
  final DeleteNativeDijkstraCallback _deleteNativeDijkstra;
  final ComputeNativeDijkstraCallback _computeNativeDijkstra;
  final DijkstraDistanceCallback _nativeDistanceTo;
  final SetNativeDijkstraPathCallback _setNativePath;
  final NativeDijkstraIntCallback _nativePathSize;
  final NativeDijkstraBoolCallback _nativePathIsEmpty;
  final GetNativeDijkstraPathPointCallback _getNativePathPoint;
  final WalkNativeDijkstraPathCallback _walkNativePath;
  final NativeDijkstraVoidCallback _reverseNativePath;

  /// Compute distances from the root at [rootX], [rootY].
  void compute(int rootX, int rootY) {
    ensureReady('compute');
    _requireCoordinates(rootX, rootY);
    _computeNativeDijkstra(rootX, rootY);
  }

  /// Return the distance to [x], [y], or `null` when unreachable.
  double? distanceTo(int x, int y) {
    ensureReady('distanceTo');
    _requireCoordinates(x, y);
    final distance = _nativeDistanceTo(x, y);
    return distance < 0 ? null : distance;
  }

  /// Set the current path to [destinationX], [destinationY].
  bool setPath(int destinationX, int destinationY) {
    ensureReady('setPath');
    _requireCoordinates(destinationX, destinationY);
    return _setNativePath(destinationX, destinationY);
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

  /// Walk one step along this path.
  TcodPathPoint? walk() {
    ensureReady('walk');
    return _walkNativePath();
  }

  /// Reverse this path in-place.
  void reverse() {
    ensureReady('reverse');
    _reverseNativePath();
  }

  @override
  void disposeResource() {
    final nativeDijkstra = _nativeDijkstra;
    _nativeDijkstra = ffi.nullptr;
    _deleteNativeDijkstra(nativeDijkstra);
  }

  void ensureReady(String operation) {
    ensureNotDisposed(operation);
    nativeMapHandleForOperation(_map, operation: '$operation dijkstra map');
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

TcodDijkstra createTcodDijkstraForTest({
  required TcodMap map,
  double diagonalCost = 1.41,
  required CreateNativeDijkstraCallback createNativeDijkstra,
  required DeleteNativeDijkstraCallback deleteNativeDijkstra,
  ComputeNativeDijkstraCallback computeNativeDijkstra =
      _noopComputeNativeDijkstra,
  DijkstraDistanceCallback nativeDistanceTo = _noopNativeDistanceTo,
  SetNativeDijkstraPathCallback setNativePath = _noopSetNativePath,
  NativeDijkstraIntCallback nativePathSize = _noopNativePathSize,
  NativeDijkstraBoolCallback nativePathIsEmpty = _noopNativePathIsEmpty,
  GetNativeDijkstraPathPointCallback getNativePathPoint =
      _noopGetNativePathPoint,
  WalkNativeDijkstraPathCallback walkNativePath = _noopWalkNativePath,
  NativeDijkstraVoidCallback reverseNativePath = _noopReverseNativePath,
}) {
  return _createTcodDijkstra(
    map: map,
    diagonalCost: diagonalCost,
    createNativeDijkstra: createNativeDijkstra,
    deleteNativeDijkstra: deleteNativeDijkstra,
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

TcodDijkstra _createTcodDijkstra({
  required TcodMap map,
  required double diagonalCost,
  TcodDijkstraNativeCalls? nativeCalls,
  required CreateNativeDijkstraCallback createNativeDijkstra,
  required DeleteNativeDijkstraCallback deleteNativeDijkstra,
  ComputeNativeDijkstraCallback? computeNativeDijkstra,
  DijkstraDistanceCallback? nativeDistanceTo,
  SetNativeDijkstraPathCallback? setNativePath,
  NativeDijkstraIntCallback? nativePathSize,
  NativeDijkstraBoolCallback? nativePathIsEmpty,
  GetNativeDijkstraPathPointCallback? getNativePathPoint,
  WalkNativeDijkstraPathCallback? walkNativePath,
  NativeDijkstraVoidCallback? reverseNativePath,
}) {
  requireValidTcodPathDiagonalCost(diagonalCost);
  final nativeMap = nativeMapHandleForOperation(
    map,
    operation: 'create dijkstra',
  );
  final nativeDijkstra = createNativeDijkstra(
    nativeMap,
    diagonalCost: diagonalCost,
  );

  final dijkstra = TcodDijkstra._(
    map,
    nativeDijkstra,
    deleteNativeDijkstra,
    computeNativeDijkstra ??
        (rootX, rootY) =>
            nativeCalls!.computeDijkstra(nativeDijkstra, rootX, rootY),
    nativeDistanceTo ??
        ((x, y) => nativeCalls!.distanceTo(nativeDijkstra, x, y)),
    setNativePath ??
        ((destinationX, destinationY) =>
            nativeCalls!.setPath(nativeDijkstra, destinationX, destinationY)),
    nativePathSize ?? (() => nativeCalls!.pathSize(nativeDijkstra)),
    nativePathIsEmpty ?? (() => nativeCalls!.pathIsEmpty(nativeDijkstra)),
    getNativePathPoint ??
        ((index) => nativeCalls!.getPathPoint(nativeDijkstra, index)),
    walkNativePath ?? (() => nativeCalls!.walkPath(nativeDijkstra)),
    reverseNativePath ?? (() => nativeCalls!.reversePath(nativeDijkstra)),
  );
  dijkstra.registerNativeFinalizer(nativeDijkstra, deleteNativeDijkstra);
  return dijkstra;
}

void _noopComputeNativeDijkstra(int rootX, int rootY) {}

double _noopNativeDistanceTo(int x, int y) => -1;

bool _noopSetNativePath(int destinationX, int destinationY) => false;

int _noopNativePathSize() => 0;

bool _noopNativePathIsEmpty() => true;

TcodPathPoint _noopGetNativePathPoint(int index) => (x: 0, y: 0);

TcodPathPoint? _noopWalkNativePath() => null;

void _noopReverseNativePath() {}
