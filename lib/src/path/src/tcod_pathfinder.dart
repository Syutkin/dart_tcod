import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart' as pkg_ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../map/src/tcod_map_validation.dart';
import '../../wrapper/src/owned_native_resource.dart';
import '../../wrapper/src/pathfinder_native_calls.dart';
import 'tcod_path_types.dart';

const int _maxDistance = 0x7fffffff;

typedef CreateNativePathfinderCallback =
    ffi.Pointer<bindings.TCOD_Pathfinder> Function({
      required int width,
      required int height,
    });
typedef DeleteNativePathfinderCallback =
    void Function(ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder);
typedef ConfigureNativePathfinderCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
      ffi.Pointer<ffi.Int32> buffer, {
      required int width,
    });
typedef ConfigureNativeGraph2dCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
      ffi.Pointer<ffi.Int32> costs, {
      required int width,
      required int cardinalCost,
      required int diagonalCost,
    });
typedef NativePathfinderVoidCallback = void Function();

/// Safe owner for a native libtcod 2D pathfinder.
final class TcodPathfinder extends OwnedNativeResource {
  TcodPathfinder._(
    this.width,
    this.height,
    this._nativePathfinder,
    this._costs,
    this._distance,
    this._traversal,
    this._deleteNativePathfinder,
    this._rebuildNativeFrontier,
    this._computeNativePathfinder,
    this._computeStepNativePathfinder,
  );

  /// Create a 2D grid pathfinder from row-major movement [costs].
  factory TcodPathfinder.create2d({
    required int width,
    required int height,
    required List<int> costs,
    int cardinalCost = 2,
    int diagonalCost = 3,
  }) {
    final nativeCalls = TcodPathfinderNativeCalls.forDefaultRuntime();
    return _createTcodPathfinder(
      width: width,
      height: height,
      costs: costs,
      cardinalCost: cardinalCost,
      diagonalCost: diagonalCost,
      nativeCalls: nativeCalls,
      createNativePathfinder: nativeCalls.createPathfinder2d,
      deleteNativePathfinder: nativeCalls.deletePathfinder,
      configureNativeDistance: nativeCalls.setDistanceBuffer2d,
      configureNativeGraph2d: nativeCalls.setGraph2dBuffer,
      configureNativeTraversal: nativeCalls.setTraversalBuffer2d,
      rebuildNativeFrontier: null,
      computeNativePathfinder: null,
      computeStepNativePathfinder: null,
    );
  }

  /// Return the shortest path from [start] to the nearest reachable goal.
  ///
  /// This is a single-call helper over [TcodPathfinder.create2d]. The returned
  /// path includes [start] and the selected goal. Returns an empty list when no
  /// goal is reachable.
  static List<TcodPathPoint> path2d({
    required int width,
    required int height,
    required List<int> costs,
    required TcodPathPoint start,
    required List<TcodPathPoint> goals,
    int cardinalCost = 2,
    int diagonalCost = 3,
  }) {
    _requireNonEmptyGoals(goals);
    final pathfinder = TcodPathfinder.create2d(
      width: width,
      height: height,
      costs: costs,
      cardinalCost: cardinalCost,
      diagonalCost: diagonalCost,
    );
    return _path2dWithPathfinder(
      pathfinder: pathfinder,
      start: start,
      goals: goals,
    );
  }

  /// Grid width in public `(x, y)` coordinates.
  final int width;

  /// Grid height in public `(x, y)` coordinates.
  final int height;

  ffi.Pointer<bindings.TCOD_Pathfinder> _nativePathfinder;
  ffi.Pointer<ffi.Int32> _costs;
  ffi.Pointer<ffi.Int32> _distance;
  ffi.Pointer<ffi.Int32> _traversal;
  final DeleteNativePathfinderCallback _deleteNativePathfinder;
  final NativePathfinderVoidCallback _rebuildNativeFrontier;
  final NativePathfinderVoidCallback _computeNativePathfinder;
  final NativePathfinderVoidCallback _computeStepNativePathfinder;
  bool _frontierDirty = true;
  bool _resolved = false;

  /// Add a root node used as a source for distance and path queries.
  void addRoot(int x, int y, {int distance = 0}) {
    ensureReady('addRoot');
    _requireCoordinates(x, y);
    _requireRootDistance(distance);
    final offset = _offset(x, y);
    _distance[offset] = distance;
    _setTraversalPoint(x, y, x, y);
    _frontierDirty = true;
    _resolved = false;
  }

  /// Reset all distances and traversal data.
  void clear() {
    ensureReady('clear');
    _initializeDistanceAndTraversal();
    _frontierDirty = true;
    _resolved = false;
  }

  /// Rebuild the native frontier from the current distance buffer.
  void rebuildFrontier() {
    ensureReady('rebuildFrontier');
    _rebuildNativeFrontier();
    _frontierDirty = false;
    _resolved = false;
  }

  /// Fully compute the distance and traversal fields.
  void resolve() {
    ensureReady('resolve');
    _rebuildFrontierIfNeeded();
    _computeNativePathfinder();
    _resolved = true;
  }

  /// Compute one incremental pathfinder step.
  ///
  /// This keeps the pathfinder unresolved; [pathFrom] and [pathTo] will still
  /// perform a full [resolve] before returning paths.
  void computeStep() {
    ensureReady('computeStep');
    _rebuildFrontierIfNeeded();
    _computeStepNativePathfinder();
    _resolved = false;
  }

  /// Return the computed distance at [x], [y], or `null` when unreachable.
  int? distanceAt(int x, int y) {
    ensureReady('distanceAt');
    _requireCoordinates(x, y);
    final value = _distance[_offset(x, y)];
    if (value == _maxDistance) {
      return null;
    }
    return value;
  }

  /// Return an inclusive path from [x], [y] to the nearest root.
  List<TcodPathPoint> pathFrom(int x, int y) {
    ensureReady('pathFrom');
    _requireCoordinates(x, y);
    _resolveIfNeeded();

    final start = (x: x, y: y);
    if (distanceAt(x, y) == null) {
      return <TcodPathPoint>[start];
    }

    final path = <TcodPathPoint>[start];
    var currentX = x;
    var currentY = y;
    for (var i = 0; i < width * height; i++) {
      final next = _traversalPoint(currentX, currentY);
      if (next.x == currentX && next.y == currentY) {
        return path;
      }
      path.add(next);
      currentX = next.x;
      currentY = next.y;
    }

    throw StateError('Pathfinder traversal contains a cycle.');
  }

  /// Return an inclusive path from the nearest root to [x], [y].
  List<TcodPathPoint> pathTo(int x, int y) {
    final path = pathFrom(x, y);
    return path.reversed.toList(growable: false);
  }

  @override
  void disposeResource() {
    final nativePathfinder = _nativePathfinder;
    final costs = _costs;
    final distance = _distance;
    final traversal = _traversal;
    _nativePathfinder = ffi.nullptr;
    _costs = ffi.nullptr;
    _distance = ffi.nullptr;
    _traversal = ffi.nullptr;

    _deleteNativePathfinder(nativePathfinder);
    pkg_ffi.calloc.free(costs.cast<ffi.Void>());
    pkg_ffi.calloc.free(distance.cast<ffi.Void>());
    pkg_ffi.calloc.free(traversal.cast<ffi.Void>());
  }

  void ensureReady(String operation) {
    ensureNotDisposed(operation);
  }

  void _resolveIfNeeded() {
    if (!_resolved) {
      resolve();
    }
  }

  void _rebuildFrontierIfNeeded() {
    if (_frontierDirty) {
      rebuildFrontier();
    }
  }

  int _offset(int x, int y) => y * width + x;

  int _traversalOffset(int x, int y) => (y * width + x) * 2;

  void _setTraversalPoint(int x, int y, int nextX, int nextY) {
    final offset = _traversalOffset(x, y);
    _traversal[offset] = nextY;
    _traversal[offset + 1] = nextX;
  }

  TcodPathPoint _traversalPoint(int x, int y) {
    final offset = _traversalOffset(x, y);
    return (x: _traversal[offset + 1], y: _traversal[offset]);
  }

  void _initializeDistanceAndTraversal() {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        _distance[_offset(x, y)] = _maxDistance;
        _setTraversalPoint(x, y, x, y);
      }
    }
  }

  void _requireCoordinates(int x, int y) {
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
  }
}

TcodPathfinder createTcodPathfinderForTest({
  required int width,
  required int height,
  required List<int> costs,
  int cardinalCost = 2,
  int diagonalCost = 3,
  required CreateNativePathfinderCallback createNativePathfinder,
  required DeleteNativePathfinderCallback deleteNativePathfinder,
  ConfigureNativePathfinderCallback configureNativeDistance =
      _noopConfigureNativePathfinder,
  ConfigureNativeGraph2dCallback configureNativeGraph2d =
      _noopConfigureNativeGraph2d,
  ConfigureNativePathfinderCallback configureNativeTraversal =
      _noopConfigureNativePathfinder,
  NativePathfinderVoidCallback rebuildNativeFrontier =
      _noopNativePathfinderVoid,
  NativePathfinderVoidCallback computeNativePathfinder =
      _noopNativePathfinderVoid,
  NativePathfinderVoidCallback computeStepNativePathfinder =
      _noopNativePathfinderVoid,
}) {
  return _createTcodPathfinder(
    width: width,
    height: height,
    costs: costs,
    cardinalCost: cardinalCost,
    diagonalCost: diagonalCost,
    createNativePathfinder: createNativePathfinder,
    deleteNativePathfinder: deleteNativePathfinder,
    configureNativeDistance: configureNativeDistance,
    configureNativeGraph2d: configureNativeGraph2d,
    configureNativeTraversal: configureNativeTraversal,
    rebuildNativeFrontier: rebuildNativeFrontier,
    computeNativePathfinder: computeNativePathfinder,
    computeStepNativePathfinder: computeStepNativePathfinder,
  );
}

List<TcodPathPoint> createTcodPath2dForTest({
  required TcodPathfinder pathfinder,
  required TcodPathPoint start,
  required List<TcodPathPoint> goals,
}) {
  return _path2dWithPathfinder(
    pathfinder: pathfinder,
    start: start,
    goals: goals,
  );
}

List<TcodPathPoint> _path2dWithPathfinder({
  required TcodPathfinder pathfinder,
  required TcodPathPoint start,
  required List<TcodPathPoint> goals,
}) {
  _requireNonEmptyGoals(goals);
  try {
    pathfinder.addRoot(start.x, start.y);
    pathfinder.resolve();

    TcodPathPoint? bestGoal;
    int? bestDistance;
    for (final goal in goals) {
      final distance = pathfinder.distanceAt(goal.x, goal.y);
      if (distance == null) {
        continue;
      }
      if (bestDistance == null || distance < bestDistance) {
        bestGoal = goal;
        bestDistance = distance;
      }
    }

    if (bestGoal == null) {
      return const <TcodPathPoint>[];
    }
    return pathfinder.pathTo(bestGoal.x, bestGoal.y);
  } finally {
    pathfinder.dispose();
  }
}

TcodPathfinder _createTcodPathfinder({
  required int width,
  required int height,
  required List<int> costs,
  required int cardinalCost,
  required int diagonalCost,
  TcodPathfinderNativeCalls? nativeCalls,
  required CreateNativePathfinderCallback createNativePathfinder,
  required DeleteNativePathfinderCallback deleteNativePathfinder,
  required ConfigureNativePathfinderCallback configureNativeDistance,
  required ConfigureNativeGraph2dCallback configureNativeGraph2d,
  required ConfigureNativePathfinderCallback configureNativeTraversal,
  NativePathfinderVoidCallback? rebuildNativeFrontier,
  NativePathfinderVoidCallback? computeNativePathfinder,
  NativePathfinderVoidCallback? computeStepNativePathfinder,
}) {
  _requirePositiveDimension(width, 'width');
  _requirePositiveDimension(height, 'height');
  _requireCostLength(costs, width: width, height: height);
  _requireMovementCosts(cardinalCost, diagonalCost);
  for (var i = 0; i < costs.length; i++) {
    _requireInt32(costs[i], 'costs[$i]');
  }

  final nativePathfinder = createNativePathfinder(width: width, height: height);
  final cellCount = width * height;
  final costBuffer = pkg_ffi.calloc<ffi.Int32>(cellCount);
  final distanceBuffer = pkg_ffi.calloc<ffi.Int32>(cellCount);
  final traversalBuffer = pkg_ffi.calloc<ffi.Int32>(cellCount * 2);

  try {
    for (var i = 0; i < costs.length; i++) {
      costBuffer[i] = costs[i];
    }

    configureNativeDistance(nativePathfinder, distanceBuffer, width: width);
    configureNativeGraph2d(
      nativePathfinder,
      costBuffer,
      width: width,
      cardinalCost: cardinalCost,
      diagonalCost: diagonalCost,
    );
    configureNativeTraversal(nativePathfinder, traversalBuffer, width: width);

    final pathfinder = TcodPathfinder._(
      width,
      height,
      nativePathfinder,
      costBuffer,
      distanceBuffer,
      traversalBuffer,
      deleteNativePathfinder,
      rebuildNativeFrontier ??
          () => nativeCalls!.rebuildFrontier(nativePathfinder),
      computeNativePathfinder ?? (() => nativeCalls!.compute(nativePathfinder)),
      computeStepNativePathfinder ??
          (() => nativeCalls!.computeStep(nativePathfinder)),
    );
    pathfinder._initializeDistanceAndTraversal();
    pathfinder.registerNativeFinalizer(nativePathfinder, (pointer) {
      deleteNativePathfinder(pointer);
      pkg_ffi.calloc.free(costBuffer.cast<ffi.Void>());
      pkg_ffi.calloc.free(distanceBuffer.cast<ffi.Void>());
      pkg_ffi.calloc.free(traversalBuffer.cast<ffi.Void>());
    });
    return pathfinder;
  } catch (_) {
    deleteNativePathfinder(nativePathfinder);
    pkg_ffi.calloc.free(costBuffer.cast<ffi.Void>());
    pkg_ffi.calloc.free(distanceBuffer.cast<ffi.Void>());
    pkg_ffi.calloc.free(traversalBuffer.cast<ffi.Void>());
    rethrow;
  }
}

void _requireNonEmptyGoals(List<TcodPathPoint> goals) {
  if (goals.isEmpty) {
    throw ArgumentError.value(goals.length, 'goals.length', 'must be positive');
  }
}

void _requirePositiveDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void _requireCostLength(
  List<int> costs, {
  required int width,
  required int height,
}) {
  final expectedLength = width * height;
  if (costs.length != expectedLength) {
    throw ArgumentError.value(
      costs.length,
      'costs',
      'must contain exactly $expectedLength entries',
    );
  }
}

void _requireMovementCosts(int cardinalCost, int diagonalCost) {
  if (cardinalCost <= 0) {
    throw RangeError.range(cardinalCost, 1, null, 'cardinalCost');
  }
  if (diagonalCost < 0) {
    throw RangeError.range(diagonalCost, 0, null, 'diagonalCost');
  }
}

void _requireRootDistance(int distance) {
  _requireInt32(distance, 'distance');
  if (distance < 0) {
    throw RangeError.range(distance, 0, _maxDistance, 'distance');
  }
}

void _requireInt32(int value, String name) {
  if (value < -0x80000000 || value > _maxDistance) {
    throw RangeError.range(value, -0x80000000, _maxDistance, name);
  }
}

void _noopConfigureNativePathfinder(
  ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
  ffi.Pointer<ffi.Int32> buffer, {
  required int width,
}) {}

void _noopConfigureNativeGraph2d(
  ffi.Pointer<bindings.TCOD_Pathfinder> nativePathfinder,
  ffi.Pointer<ffi.Int32> costs, {
  required int width,
  required int cardinalCost,
  required int diagonalCost,
}) {}

void _noopNativePathfinderVoid() {}
