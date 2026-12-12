import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/src/map_native_calls.dart';
import '../../wrapper/src/owned_native_resource.dart';
import 'tcod_fov_algorithm.dart';
import 'tcod_map_validation.dart';

/// Safe owner for a native libtcod map.
final class TcodMap extends OwnedNativeResource {
  TcodMap._(int width, int height, this._nativeMap, this._nativeCalls)
    : _width = width,
      _height = height;

  /// Create a map with the given tile [width] and [height].
  factory TcodMap.create({required int width, required int height}) {
    return _createTcodMap(width: width, height: height);
  }

  /// The number of tile columns in this map.
  int get width => _width;

  /// The number of tile rows in this map.
  int get height => _height;

  int _width;
  int _height;
  ffi.Pointer<bindings.TCOD_Map> _nativeMap;
  final TcodMapOperations _nativeCalls;

  /// The total number of cells in this map.
  int get cellCount => width * height;

  /// Set all cells to the given transparency and walkability values.
  void clear({bool transparent = false, bool walkable = false}) {
    ensureNotDisposed('clear');
    _nativeCalls.clearMap(
      _nativeMap,
      transparent: transparent,
      walkable: walkable,
    );
  }

  /// Copy all map data from [source] into this map.
  void copyFrom(TcodMap source) {
    ensureNotDisposed('copyFrom');
    if (identical(this, source)) {
      return;
    }

    final sourceNativeMap = nativeMapHandleForOperation(
      source,
      operation: 'copyFrom source',
    );
    _nativeCalls.copyMap(sourceNativeMap, _nativeMap);
    _width = source.width;
    _height = source.height;
  }

  /// Set the transparency and walkability of one cell.
  void setProperties(
    int x,
    int y, {
    required bool transparent,
    required bool walkable,
  }) {
    ensureNotDisposed('setProperties');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    _nativeCalls.setProperties(
      _nativeMap,
      x,
      y,
      transparent: transparent,
      walkable: walkable,
    );
  }

  /// Compute field-of-view from [x], [y].
  void computeFov(
    int x,
    int y, {
    int maxRadius = 0,
    bool lightWalls = true,
    TcodFovAlgorithm algorithm = TcodFovAlgorithm.basic,
  }) {
    ensureNotDisposed('computeFov');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    requireNonNegativeTcodMapRadius(maxRadius, 'maxRadius');
    _nativeCalls.computeFov(
      _nativeMap,
      x,
      y,
      maxRadius: maxRadius,
      lightWalls: lightWalls,
      algorithm: algorithm.nativeValue,
    );
  }

  /// Compute field-of-view from [x], [y] and return the visible cells.
  ///
  /// The returned grid follows the map coordinate convention: [x][y].
  List<List<bool>> computeVisibleFov(
    int x,
    int y, {
    int maxRadius = 0,
    bool lightWalls = true,
    TcodFovAlgorithm algorithm = TcodFovAlgorithm.basic,
  }) {
    computeFov(
      x,
      y,
      maxRadius: maxRadius,
      lightWalls: lightWalls,
      algorithm: algorithm,
    );

    return List.generate(
      width,
      (mapX) => List.generate(height, (mapY) => isInFov(mapX, mapY)),
    );
  }

  /// Return whether the cell at [x], [y] is in the last computed FOV.
  bool isInFov(int x, int y) {
    ensureNotDisposed('isInFov');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    return _nativeCalls.isInFov(_nativeMap, x, y);
  }

  /// Set whether the cell at [x], [y] is in the current FOV.
  void setInFov(int x, int y, {required bool fov}) {
    ensureNotDisposed('setInFov');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    _nativeCalls.setInFov(_nativeMap, x, y, fov);
  }

  /// Return whether the cell at [x], [y] is transparent.
  bool isTransparent(int x, int y) {
    ensureNotDisposed('isTransparent');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    return _nativeCalls.isTransparent(_nativeMap, x, y);
  }

  /// Return whether the cell at [x], [y] is walkable.
  bool isWalkable(int x, int y) {
    ensureNotDisposed('isWalkable');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    return _nativeCalls.isWalkable(_nativeMap, x, y);
  }

  @override
  void disposeResource() {
    final nativeMap = _nativeMap;
    _nativeMap = ffi.nullptr;
    _nativeCalls.deleteMap(nativeMap);
  }
}

TcodMap createTcodMapForTest({
  required int width,
  required int height,
  required TcodMapOperations nativeCalls,
}) => _createTcodMap(width: width, height: height, nativeCalls: nativeCalls);

TcodMap _createTcodMap({
  required int width,
  required int height,
  TcodMapOperations? nativeCalls,
}) {
  requirePositiveTcodMapDimension(width, 'width');
  requirePositiveTcodMapDimension(height, 'height');

  final calls = nativeCalls ?? TcodMapNativeCalls.forDefaultRuntime();
  final nativeMap = calls.createMap(width: width, height: height);
  final map = TcodMap._(width, height, nativeMap, calls);
  map.registerNativeFinalizer(nativeMap, calls.deleteMap);
  return map;
}

ffi.Pointer<bindings.TCOD_Map> nativeMapHandleForOperation(
  TcodMap map, {
  required String operation,
}) {
  map.ensureNotDisposed(operation);
  return map._nativeMap;
}
