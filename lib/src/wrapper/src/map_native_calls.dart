import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../map/src/tcod_map_validation.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for map create/delete calls.
final class TcodMapNativeCalls {
  TcodMapNativeCalls(this._bindingsLibrary);

  factory TcodMapNativeCalls.forDefaultRuntime() {
    return TcodMapNativeCalls(tcodDefaultBindings());
  }

  factory TcodMapNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodMapNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Map> createMap({
    required int width,
    required int height,
  }) {
    requirePositiveTcodMapDimension(width, 'width');
    requirePositiveTcodMapDimension(height, 'height');

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_new(width, height),
      operation: 'create map',
      nativeSymbol: 'TCOD_map_new',
      fallbackMessage: 'Map allocation returned NULL.',
    );
  }

  void deleteMap(ffi.Pointer<bindings.TCOD_Map> map) {
    requireNonNullPointer(
      map,
      operation: 'delete map',
      nativeSymbol: 'TCOD_map_delete',
    );
    _bindingsLibrary.TCOD_map_delete(map);
  }

  void clearMap(
    ffi.Pointer<bindings.TCOD_Map> map, {
    required bool transparent,
    required bool walkable,
  }) {
    requireNonNullPointer(
      map,
      operation: 'clear map',
      nativeSymbol: 'TCOD_map_clear',
    );
    _bindingsLibrary.TCOD_map_clear(
      map,
      _nativeBool(transparent),
      _nativeBool(walkable),
    );
  }

  void copyMap(
    ffi.Pointer<bindings.TCOD_Map> source,
    ffi.Pointer<bindings.TCOD_Map> dest,
  ) {
    requireNonNullPointer(
      source,
      operation: 'copy map',
      nativeSymbol: 'TCOD_map_copy',
    );
    requireNonNullPointer(
      dest,
      operation: 'copy map',
      nativeSymbol: 'TCOD_map_copy',
    );
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_copy(source, dest),
      operation: 'copy map',
      nativeSymbol: 'TCOD_map_copy',
    );
  }

  void setProperties(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    required bool transparent,
    required bool walkable,
  }) {
    requireNonNullPointer(
      map,
      operation: 'set map properties',
      nativeSymbol: 'TCOD_map_set_properties',
    );
    _bindingsLibrary.TCOD_map_set_properties(
      map,
      x,
      y,
      _nativeBool(transparent),
      _nativeBool(walkable),
    );
  }

  void computeFov(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    int maxRadius = 0,
    bool lightWalls = true,
    bindings.TCOD_fov_algorithm_t algorithm =
        bindings.TCOD_fov_algorithm_t.FOV_BASIC,
  }) {
    requireNonNullPointer(
      map,
      operation: 'compute map FOV',
      nativeSymbol: 'TCOD_map_compute_fov',
    );
    requireNonNegativeTcodMapRadius(maxRadius, 'maxRadius');
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_compute_fov(
        map,
        x,
        y,
        maxRadius,
        _nativeBool(lightWalls),
        algorithm,
      ),
      operation: 'compute map FOV',
      nativeSymbol: 'TCOD_map_compute_fov',
    );
  }

  bool isInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map FOV',
      nativeSymbol: 'TCOD_map_is_in_fov',
    );
    return _bindingsLibrary.TCOD_map_is_in_fov(map, x, y) != 0;
  }

  void setInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y, bool fov) {
    requireNonNullPointer(
      map,
      operation: 'set map FOV',
      nativeSymbol: 'TCOD_map_set_in_fov',
    );
    _bindingsLibrary.TCOD_map_set_in_fov(map, x, y, _nativeBool(fov));
  }

  bool isTransparent(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map transparency',
      nativeSymbol: 'TCOD_map_is_transparent',
    );
    return _bindingsLibrary.TCOD_map_is_transparent(map, x, y) != 0;
  }

  bool isWalkable(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map walkability',
      nativeSymbol: 'TCOD_map_is_walkable',
    );
    return _bindingsLibrary.TCOD_map_is_walkable(map, x, y) != 0;
  }
}

int _nativeBool(bool value) => value ? 1 : 0;
