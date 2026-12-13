import 'dart:typed_data';

import '../../map/src/tcod_map_validation.dart';
import '../../runtime/src/tcod_library.dart';
import '../../wrapper/src/owned_native_resource.dart';
import '../../wrapper/src/pathfinder_native_calls.dart';
import 'tcod_path_types.dart';

const _maxDistance = 0x7fffffff;

/// A rectangular, weighted 2D grid for [TcodPathfinder].
final class TcodSimpleGraph {
  /// Copy a rectangular cost grid indexed as `cost[x][y]`.
  factory TcodSimpleGraph({
    required List<List<int>> cost,
    int cardinal = 2,
    int diagonal = 3,
  }) {
    final width = cost.length;
    final height = cost.isEmpty ? 0 : cost.first.length;
    if (cost.any((column) => column.length != height)) {
      throw ArgumentError.value(cost, 'cost', 'must be rectangular');
    }
    return TcodSimpleGraph.fromFlat(
      width: width,
      height: height,
      costs: [
        for (var y = 0; y < height; y++)
          for (var x = 0; x < width; x++) cost[x][y],
      ],
      cardinal: cardinal,
      diagonal: diagonal,
    );
  }

  /// Copy a flat grid in row-major order.
  factory TcodSimpleGraph.fromFlat({
    required int width,
    required int height,
    required List<int> costs,
    int cardinal = 2,
    int diagonal = 3,
  }) {
    requirePositiveTcodMapDimension(width, 'width');
    requirePositiveTcodMapDimension(height, 'height');
    if (width > _maxDistance ~/ height || costs.length != width * height) {
      throw ArgumentError.value(
        costs.length,
        'costs.length',
        'must match a supported grid size',
      );
    }
    if (cardinal < 0) throw RangeError.value(cardinal, 'cardinal');
    if (diagonal < 0) throw RangeError.value(diagonal, 'diagonal');
    for (var i = 0; i < costs.length; i++) {
      if (costs[i] < -0x80000000 || costs[i] > _maxDistance) {
        throw RangeError.range(
          costs[i],
          -0x80000000,
          _maxDistance,
          'costs[$i]',
        );
      }
    }
    return TcodSimpleGraph._(
      width,
      height,
      Int32List.fromList(costs),
      cardinal,
      diagonal,
    );
  }

  TcodSimpleGraph._(
    this.width,
    this.height,
    this._cost,
    this.cardinal,
    this.diagonal,
  );

  final int width;
  final int height;
  final Int32List _cost;

  /// Move multipliers. Zero disables that direction.
  final int cardinal;
  final int diagonal;

  /// The cost to enter [point]. Zero or negative values block movement.
  int costAt(TcodPathPoint point) => _cost[_checkedOffset(point)];

  int _checkedOffset(TcodPathPoint point) {
    requireValidTcodMapCoordinates(
      width: width,
      height: height,
      x: point.x,
      y: point.y,
    );
    return _offset(point);
  }

  int _offset(TcodPathPoint point) => point.y * width + point.x;

  TcodPathPoint _point(int offset) => (x: offset % width, y: offset ~/ width);
}

/// An incremental, multi-root search using libtcod's native priority queue.
final class TcodPathfinder extends OwnedNativeResource {
  /// Create a search over [graph], initially without roots.
  factory TcodPathfinder(TcodSimpleGraph graph) {
    final distance = Int32List(graph._cost.length);
    final traversal = Int32List(distance.length);
    return TcodPathfinder._(
      graph,
      TcodNativeFrontier(tcodDefaultBindings()),
      distance,
      traversal,
    );
  }

  TcodPathfinder._(
    this.graph,
    this._frontier,
    this._distance,
    this._traversal,
  ) {
    _resetFields();
  }

  /// Create a pathfinder from a row-major cost grid.
  factory TcodPathfinder.create2d({
    required int width,
    required int height,
    required List<int> costs,
    int cardinalCost = 2,
    int diagonalCost = 3,
  }) => TcodPathfinder(
    TcodSimpleGraph.fromFlat(
      width: width,
      height: height,
      costs: costs,
      cardinal: cardinalCost,
      diagonal: diagonalCost,
    ),
  );

  /// Find an inclusive path to the cheapest reachable goal.
  ///
  /// Goals of equal cost are selected in input order. Returns an empty list
  /// when all goals are unreachable.
  static List<TcodPathPoint> path2d({
    required int width,
    required int height,
    required List<int> costs,
    required TcodPathPoint start,
    required List<TcodPathPoint> goals,
    int cardinalCost = 2,
    int diagonalCost = 3,
  }) {
    if (goals.isEmpty) {
      throw ArgumentError.value(goals, 'goals', 'must not be empty');
    }
    final pathfinder = TcodPathfinder.create2d(
      width: width,
      height: height,
      costs: costs,
      cardinalCost: cardinalCost,
      diagonalCost: diagonalCost,
    );
    try {
      for (final goal in goals) {
        pathfinder.graph._checkedOffset(goal);
      }
      pathfinder.addRoot(start);
      pathfinder.resolve();
      TcodPathPoint? best;
      var bestDistance = _maxDistance;
      for (final goal in goals) {
        final distance = pathfinder._distance[pathfinder.graph._offset(goal)];
        if (distance < bestDistance) {
          best = goal;
          bestDistance = distance;
        }
      }
      return best == null ? const [] : pathfinder.pathTo(best);
    } finally {
      pathfinder.dispose();
    }
  }

  final TcodSimpleGraph graph;
  final PathfinderFrontier _frontier;
  final Int32List _distance;
  final Int32List _traversal;
  PathfinderNode? _pending;
  bool _needsRebuild = false;

  int get width => graph.width;
  int get height => graph.height;

  /// Snapshot of the distance field, indexed as `distance[x][y]`.
  ///
  /// Undiscovered cells are null. Values may be tentative during a search.
  List<List<int?>> get distance {
    ensureNotDisposed('distance');
    return [
      for (var x = 0; x < width; x++)
        [for (var y = 0; y < height; y++) _distanceOrNull(y * width + x)],
    ];
  }

  /// Snapshot of the predecessors, indexed as `traversal[x][y]`.
  ///
  /// A root or an undiscovered cell points to itself.
  List<List<TcodPathPoint>> get traversal {
    ensureNotDisposed('traversal');
    return [
      for (var x = 0; x < width; x++)
        [
          for (var y = 0; y < height; y++)
            graph._point(_traversal[y * width + x]),
        ],
    ];
  }

  /// Seed [point] if [distance] improves the current distance at that cell.
  void addRoot(TcodPathPoint point, {int distance = 0}) {
    ensureNotDisposed('addRoot');
    final offset = graph._checkedOffset(point);
    if (distance < 0 || distance >= _maxDistance) {
      throw RangeError.range(distance, 0, _maxDistance - 1, 'distance');
    }
    if (distance >= _distance[offset]) return;
    if (_needsRebuild) rebuildFrontier();
    if (_pending case final node?) {
      _frontier.push(node.point, node.distance);
      _pending = null;
    }
    _frontier.push(point, distance);
    _distance[offset] = distance;
    _traversal[offset] = offset;
  }

  /// Reset the search, including all roots.
  void clear() {
    ensureNotDisposed('clear');
    _frontier.clear();
    _pending = null;
    _needsRebuild = false;
    _resetFields();
  }

  /// Requeue all finite distances while keeping their predecessors.
  void rebuildFrontier() {
    ensureNotDisposed('rebuildFrontier');
    _needsRebuild = true;
    _pending = null;
    _frontier.clear();
    for (var i = 0; i < _distance.length; i++) {
      final distance = _distance[i];
      if (distance != _maxDistance) _frontier.push(graph._point(i), distance);
    }
    _needsRebuild = false;
  }

  /// Settle the distance to [goal], or compute the whole field if omitted.
  void resolve({TcodPathPoint? goal}) {
    ensureNotDisposed('resolve');
    final goalOffset = goal == null ? null : graph._checkedOffset(goal);
    while (true) {
      final node = _nextNode();
      if (node == null) return;
      if (goalOffset != null && node.distance >= _distance[goalOffset]) return;
      _expand(node);
    }
  }

  /// Expand one cell of the pending search, if any.
  void computeStep() {
    ensureNotDisposed('computeStep');
    if (_nextNode() case final node?) _expand(node);
  }

  /// Return the current distance at (x, y), or null if undiscovered.
  int? distanceAt(int x, int y) {
    ensureNotDisposed('distanceAt');
    return _distanceOrNull(graph._checkedOffset((x: x, y: y)));
  }

  /// Return the inclusive path from [point] to its cheapest root.
  ///
  /// Returns only [point] when no root can reach it.
  List<TcodPathPoint> pathFrom(TcodPathPoint point) {
    ensureNotDisposed('pathFrom');
    resolve(goal: point);
    var offset = graph._offset(point);
    final path = [point];
    while (_traversal[offset] != offset) {
      offset = _traversal[offset];
      path.add(graph._point(offset));
    }
    return path;
  }

  /// Return the inclusive path from the cheapest root to [point].
  List<TcodPathPoint> pathTo(TcodPathPoint point) =>
      pathFrom(point).reversed.toList(growable: false);

  @override
  void disposeResource() => _frontier.dispose();

  int? _distanceOrNull(int offset) {
    final value = _distance[offset];
    return value == _maxDistance ? null : value;
  }

  void _resetFields() {
    _distance.fillRange(0, _distance.length, _maxDistance);
    for (var i = 0; i < _traversal.length; i++) {
      _traversal[i] = i;
    }
  }

  PathfinderNode? _nextNode() {
    if (_needsRebuild) rebuildFrontier();
    while (true) {
      final node = _pending ??= _frontier.pop();
      if (node == null) return null;
      if (_distance[graph._offset(node.point)] == node.distance) return node;
      _pending = null;
    }
  }

  void _expand(PathfinderNode node) {
    final point = node.point;
    final parent = graph._offset(point);
    final maxEdgeCost = _maxDistance - 1 - node.distance;
    for (var dy = -1; dy <= 1; dy++) {
      final y = point.y + dy;
      if (y < 0 || y >= height) continue;
      for (var dx = -1; dx <= 1; dx++) {
        final x = point.x + dx;
        if ((dx == 0 && dy == 0) || x < 0 || x >= width) continue;
        final multiplier = dx != 0 && dy != 0 ? graph.diagonal : graph.cardinal;
        if (multiplier == 0) continue;
        final offset = y * width + x;
        final cost = graph._cost[offset];
        if (cost <= 0 || cost > maxEdgeCost ~/ multiplier) continue;
        final distance = node.distance + cost * multiplier;
        if (distance >= _distance[offset]) continue;
        _frontier.push((x: x, y: y), distance);
        _distance[offset] = distance;
        _traversal[offset] = parent;
      }
    }
    _pending = null;
  }
}

TcodPathfinder createTcodPathfinderForTest(
  TcodSimpleGraph graph,
  PathfinderFrontier frontier,
) => TcodPathfinder._(
  graph,
  frontier,
  Int32List(graph._cost.length),
  Int32List(graph._cost.length),
);
