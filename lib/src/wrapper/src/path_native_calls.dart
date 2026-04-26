import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../path/src/tcod_path_types.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for map-backed path calls.
final class TcodPathNativeCalls {
  TcodPathNativeCalls(this._bindingsLibrary);

  factory TcodPathNativeCalls.forDefaultRuntime() {
    return TcodPathNativeCalls(tcodDefaultBindings());
  }

  factory TcodPathNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodPathNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Path> createPathUsingMap(
    ffi.Pointer<bindings.TCOD_Map> map, {
    required double diagonalCost,
  }) {
    requireNonNullPointer(
      map,
      operation: 'create path',
      nativeSymbol: 'TCOD_path_new_using_map',
    );
    requireValidTcodPathDiagonalCost(diagonalCost);

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_path_new_using_map(map, diagonalCost),
      operation: 'create path',
      nativeSymbol: 'TCOD_path_new_using_map',
      fallbackMessage: 'Path allocation returned NULL.',
    );
  }

  void deletePath(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'delete path',
      nativeSymbol: 'TCOD_path_delete',
    );
    _bindingsLibrary.TCOD_path_delete(path);
  }

  bool computePath(
    ffi.Pointer<bindings.TCOD_Path> path,
    int originX,
    int originY,
    int destinationX,
    int destinationY,
  ) {
    requireNonNullPointer(
      path,
      operation: 'compute path',
      nativeSymbol: 'TCOD_path_compute',
    );
    return _bindingsLibrary.TCOD_path_compute(
          path,
          originX,
          originY,
          destinationX,
          destinationY,
        ) !=
        0;
  }

  bool pathIsEmpty(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'query path empty state',
      nativeSymbol: 'TCOD_path_is_empty',
    );
    return _bindingsLibrary.TCOD_path_is_empty(path) != 0;
  }

  int pathSize(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'query path size',
      nativeSymbol: 'TCOD_path_size',
    );
    return _bindingsLibrary.TCOD_path_size(path);
  }

  TcodPathPoint getPathPoint(ffi.Pointer<bindings.TCOD_Path> path, int index) {
    requireNonNullPointer(
      path,
      operation: 'get path point',
      nativeSymbol: 'TCOD_path_get',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      _bindingsLibrary.TCOD_path_get(path, index, x, y);
      return (x: x.value, y: y.value);
    });
  }

  TcodPathPoint getPathOrigin(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'get path origin',
      nativeSymbol: 'TCOD_path_get_origin',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      _bindingsLibrary.TCOD_path_get_origin(path, x, y);
      return (x: x.value, y: y.value);
    });
  }

  TcodPathPoint getPathDestination(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'get path destination',
      nativeSymbol: 'TCOD_path_get_destination',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      _bindingsLibrary.TCOD_path_get_destination(path, x, y);
      return (x: x.value, y: y.value);
    });
  }

  TcodPathPoint? walkPath(
    ffi.Pointer<bindings.TCOD_Path> path, {
    required bool recalculateWhenNeeded,
  }) {
    requireNonNullPointer(
      path,
      operation: 'walk path',
      nativeSymbol: 'TCOD_path_walk',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      final walked = _bindingsLibrary.TCOD_path_walk(
        path,
        x,
        y,
        _nativeBool(recalculateWhenNeeded),
      );
      if (walked == 0) {
        return null;
      }
      return (x: x.value, y: y.value);
    });
  }

  void reversePath(ffi.Pointer<bindings.TCOD_Path> path) {
    requireNonNullPointer(
      path,
      operation: 'reverse path',
      nativeSymbol: 'TCOD_path_reverse',
    );
    _bindingsLibrary.TCOD_path_reverse(path);
  }
}

int _nativeBool(bool value) => value ? 1 : 0;
