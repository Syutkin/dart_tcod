import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/src/map_native_calls.dart';
import '../../wrapper/src/owned_native_resource.dart';
import 'tcod_fov_algorithm.dart';
import 'tcod_map_validation.dart';

typedef CreateNativeMapCallback =
    ffi.Pointer<bindings.TCOD_Map> Function({
      required int width,
      required int height,
    });
typedef DeleteNativeMapCallback =
    void Function(ffi.Pointer<bindings.TCOD_Map> nativeMap);
typedef ClearNativeMapCallback =
    void Function({required bool transparent, required bool walkable});
typedef SetNativeMapPropertiesCallback =
    void Function(
      int x,
      int y, {
      required bool transparent,
      required bool walkable,
    });
typedef ComputeNativeMapFovCallback =
    void Function(
      int x,
      int y, {
      required int maxRadius,
      required bool lightWalls,
      required TcodFovAlgorithm algorithm,
    });
typedef IsNativeMapInFovCallback = bool Function(int x, int y);

/// Safe owner for a native libtcod map.
final class TcodMap extends OwnedNativeResource {
  TcodMap._(
    this.width,
    this.height,
    this._nativeMap,
    this._deleteNativeMap,
    this._clearNativeMap,
    this._setNativeProperties,
    this._computeNativeFov,
    this._isNativeInFov,
  );

  /// Create a map with the given tile [width] and [height].
  factory TcodMap.create({required int width, required int height}) {
    final nativeCalls = TcodMapNativeCalls.forDefaultRuntime();
    return _createTcodMap(
      nativeCalls: nativeCalls,
      width: width,
      height: height,
      createNativeMap: ({required int width, required int height}) {
        return nativeCalls.createMap(width: width, height: height);
      },
      deleteNativeMap: nativeCalls.deleteMap,
    );
  }

  /// The number of tile columns in this map.
  final int width;

  /// The number of tile rows in this map.
  final int height;

  ffi.Pointer<bindings.TCOD_Map> _nativeMap;
  final DeleteNativeMapCallback _deleteNativeMap;
  final ClearNativeMapCallback _clearNativeMap;
  final SetNativeMapPropertiesCallback _setNativeProperties;
  final ComputeNativeMapFovCallback _computeNativeFov;
  final IsNativeMapInFovCallback _isNativeInFov;

  /// The total number of cells in this map.
  int get cellCount => width * height;

  /// Set all cells to the given transparency and walkability values.
  void clear({bool transparent = false, bool walkable = false}) {
    ensureNotDisposed('clear');
    _clearNativeMap(transparent: transparent, walkable: walkable);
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
    _setNativeProperties(x, y, transparent: transparent, walkable: walkable);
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
    _computeNativeFov(
      x,
      y,
      maxRadius: maxRadius,
      lightWalls: lightWalls,
      algorithm: algorithm,
    );
  }

  /// Return whether the cell at [x], [y] is in the last computed FOV.
  bool isInFov(int x, int y) {
    ensureNotDisposed('isInFov');
    requireValidTcodMapCoordinates(width: width, height: height, x: x, y: y);
    return _isNativeInFov(x, y);
  }

  @override
  void disposeResource() {
    final nativeMap = _nativeMap;
    _nativeMap = ffi.nullptr;
    _deleteNativeMap(nativeMap);
  }
}

TcodMap createTcodMapForTest({
  required int width,
  required int height,
  required CreateNativeMapCallback createNativeMap,
  required DeleteNativeMapCallback deleteNativeMap,
  ClearNativeMapCallback clearNativeMap = _noopClearNativeMap,
  SetNativeMapPropertiesCallback setNativeProperties = _noopSetNativeProperties,
  ComputeNativeMapFovCallback computeNativeFov = _noopComputeNativeFov,
  IsNativeMapInFovCallback isNativeInFov = _noopIsNativeInFov,
}) {
  return _createTcodMap(
    width: width,
    height: height,
    createNativeMap: createNativeMap,
    deleteNativeMap: deleteNativeMap,
    clearNativeMap: clearNativeMap,
    setNativeProperties: setNativeProperties,
    computeNativeFov: computeNativeFov,
    isNativeInFov: isNativeInFov,
  );
}

TcodMap _createTcodMap({
  TcodMapNativeCalls? nativeCalls,
  required int width,
  required int height,
  required CreateNativeMapCallback createNativeMap,
  required DeleteNativeMapCallback deleteNativeMap,
  ClearNativeMapCallback? clearNativeMap,
  SetNativeMapPropertiesCallback? setNativeProperties,
  ComputeNativeMapFovCallback? computeNativeFov,
  IsNativeMapInFovCallback? isNativeInFov,
}) {
  requirePositiveTcodMapDimension(width, 'width');
  requirePositiveTcodMapDimension(height, 'height');

  final nativeMap = createNativeMap(width: width, height: height);
  return TcodMap._(
    width,
    height,
    nativeMap,
    deleteNativeMap,
    clearNativeMap ??
        ({required bool transparent, required bool walkable}) => nativeCalls!
            .clearMap(nativeMap, transparent: transparent, walkable: walkable),
    setNativeProperties ??
        ((int x, int y, {required bool transparent, required bool walkable}) =>
            nativeCalls!.setProperties(
              nativeMap,
              x,
              y,
              transparent: transparent,
              walkable: walkable,
            )),
    computeNativeFov ??
        ((
          x,
          y, {
          int maxRadius = 0,
          bool lightWalls = true,
          TcodFovAlgorithm algorithm = TcodFovAlgorithm.basic,
        }) => nativeCalls!.computeFov(
          nativeMap,
          x,
          y,
          maxRadius: maxRadius,
          lightWalls: lightWalls,
          algorithm: algorithm.nativeValue,
        )),
    isNativeInFov ?? ((x, y) => nativeCalls!.isInFov(nativeMap, x, y)),
  );
}

ffi.Pointer<bindings.TCOD_Map> nativeMapHandleForOperation(
  TcodMap map, {
  required String operation,
}) {
  map.ensureNotDisposed(operation);
  return map._nativeMap;
}

void _noopClearNativeMap({required bool transparent, required bool walkable}) {}

void _noopSetNativeProperties(
  int x,
  int y, {
  required bool transparent,
  required bool walkable,
}) {}

void _noopComputeNativeFov(
  int x,
  int y, {
  required int maxRadius,
  required bool lightWalls,
  required TcodFovAlgorithm algorithm,
}) {}

bool _noopIsNativeInFov(int x, int y) => false;
