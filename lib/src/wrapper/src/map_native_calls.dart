import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Native operations used by TcodMap.
abstract interface class TcodMapOperations {
  ffi.Pointer<bindings.TCOD_Map> createMap({
    required int width,
    required int height,
  });

  void deleteMap(ffi.Pointer<bindings.TCOD_Map> map);

  void clearMap(
    ffi.Pointer<bindings.TCOD_Map> map, {
    required bool transparent,
    required bool walkable,
  });

  void copyMap(
    ffi.Pointer<bindings.TCOD_Map> source,
    ffi.Pointer<bindings.TCOD_Map> dest,
  );

  void setProperties(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    required bool transparent,
    required bool walkable,
  });

  void computeFov(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    int maxRadius = 0,
    bool lightWalls = true,
    bindings.TCOD_fov_algorithm_t algorithm =
        bindings.TCOD_fov_algorithm_t.FOV_BASIC,
  });

  bool isInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y);

  void setInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y, bool fov);

  bool isTransparent(ffi.Pointer<bindings.TCOD_Map> map, int x, int y);

  bool isWalkable(ffi.Pointer<bindings.TCOD_Map> map, int x, int y);
}

/// Marshals native map calls and converts libtcod errors.
final class TcodMapNativeCalls implements TcodMapOperations {
  TcodMapNativeCalls(this._bindingsLibrary);

  factory TcodMapNativeCalls.forDefaultRuntime() {
    return TcodMapNativeCalls(tcodDefaultBindings());
  }

  factory TcodMapNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodMapNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  @override
  ffi.Pointer<bindings.TCOD_Map> createMap({
    required int width,
    required int height,
  }) {
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_new(width, height),
      operation: 'create map',
      nativeSymbol: 'TCOD_map_new',
      fallbackMessage: 'Map allocation returned NULL.',
    );
  }

  @override
  void deleteMap(ffi.Pointer<bindings.TCOD_Map> map) {
    requireNonNullPointer(
      map,
      operation: 'delete map',
      nativeSymbol: 'TCOD_map_delete',
    );
    _bindingsLibrary.TCOD_map_delete(map);
  }

  @override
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
    _bindingsLibrary.TCOD_map_clear(map, transparent, walkable);
  }

  @override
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

  @override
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
    _bindingsLibrary.TCOD_map_set_properties(map, x, y, transparent, walkable);
  }

  @override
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
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_compute_fov(
        map,
        x,
        y,
        maxRadius,
        lightWalls,
        algorithm,
      ),
      operation: 'compute map FOV',
      nativeSymbol: 'TCOD_map_compute_fov',
    );
  }

  @override
  bool isInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map FOV',
      nativeSymbol: 'TCOD_map_is_in_fov',
    );
    return _bindingsLibrary.TCOD_map_is_in_fov(map, x, y);
  }

  @override
  void setInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y, bool fov) {
    requireNonNullPointer(
      map,
      operation: 'set map FOV',
      nativeSymbol: 'TCOD_map_set_in_fov',
    );
    _bindingsLibrary.TCOD_map_set_in_fov(map, x, y, fov);
  }

  @override
  bool isTransparent(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map transparency',
      nativeSymbol: 'TCOD_map_is_transparent',
    );
    return _bindingsLibrary.TCOD_map_is_transparent(map, x, y);
  }

  @override
  bool isWalkable(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
    requireNonNullPointer(
      map,
      operation: 'query map walkability',
      nativeSymbol: 'TCOD_map_is_walkable',
    );
    return _bindingsLibrary.TCOD_map_is_walkable(map, x, y);
  }
}
