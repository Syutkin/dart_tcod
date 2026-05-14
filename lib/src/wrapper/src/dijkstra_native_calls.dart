import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../path/src/tcod_path_types.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for map-backed Dijkstra calls.
final class TcodDijkstraNativeCalls {
  TcodDijkstraNativeCalls(this._bindingsLibrary);

  factory TcodDijkstraNativeCalls.forDefaultRuntime() {
    return TcodDijkstraNativeCalls(tcodDefaultBindings());
  }

  factory TcodDijkstraNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodDijkstraNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Dijkstra> createDijkstraUsingMap(
    ffi.Pointer<bindings.TCOD_Map> map, {
    required double diagonalCost,
  }) {
    requireNonNullPointer(
      map,
      operation: 'create dijkstra',
      nativeSymbol: 'TCOD_dijkstra_new',
    );
    requireValidTcodPathDiagonalCost(diagonalCost);

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_dijkstra_new(map, diagonalCost),
      operation: 'create dijkstra',
      nativeSymbol: 'TCOD_dijkstra_new',
      fallbackMessage: 'Dijkstra allocation returned NULL.',
    );
  }

  void deleteDijkstra(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
    requireNonNullPointer(
      dijkstra,
      operation: 'delete dijkstra',
      nativeSymbol: 'TCOD_dijkstra_delete',
    );
    _bindingsLibrary.TCOD_dijkstra_delete(dijkstra);
  }

  void computeDijkstra(
    ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
    int rootX,
    int rootY,
  ) {
    requireNonNullPointer(
      dijkstra,
      operation: 'compute dijkstra',
      nativeSymbol: 'TCOD_dijkstra_compute',
    );
    _bindingsLibrary.TCOD_dijkstra_compute(dijkstra, rootX, rootY);
  }

  double distanceTo(
    ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
    int x,
    int y,
  ) {
    requireNonNullPointer(
      dijkstra,
      operation: 'query dijkstra distance',
      nativeSymbol: 'TCOD_dijkstra_get_distance',
    );
    return _bindingsLibrary.TCOD_dijkstra_get_distance(dijkstra, x, y);
  }

  bool setPath(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra, int x, int y) {
    requireNonNullPointer(
      dijkstra,
      operation: 'set dijkstra path',
      nativeSymbol: 'TCOD_dijkstra_path_set',
    );
    return _bindingsLibrary.TCOD_dijkstra_path_set(dijkstra, x, y);
  }

  bool pathIsEmpty(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
    requireNonNullPointer(
      dijkstra,
      operation: 'query dijkstra path empty state',
      nativeSymbol: 'TCOD_dijkstra_is_empty',
    );
    return _bindingsLibrary.TCOD_dijkstra_is_empty(dijkstra);
  }

  int pathSize(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
    requireNonNullPointer(
      dijkstra,
      operation: 'query dijkstra path size',
      nativeSymbol: 'TCOD_dijkstra_size',
    );
    return _bindingsLibrary.TCOD_dijkstra_size(dijkstra);
  }

  TcodPathPoint getPathPoint(
    ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra,
    int index,
  ) {
    requireNonNullPointer(
      dijkstra,
      operation: 'get dijkstra path point',
      nativeSymbol: 'TCOD_dijkstra_get',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      _bindingsLibrary.TCOD_dijkstra_get(dijkstra, index, x, y);
      return (x: x.value, y: y.value);
    });
  }

  TcodPathPoint? walkPath(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
    requireNonNullPointer(
      dijkstra,
      operation: 'walk dijkstra path',
      nativeSymbol: 'TCOD_dijkstra_path_walk',
    );
    return withNativeAllocationScope((scope) {
      final x = scope.allocate<ffi.Int>();
      final y = scope.allocate<ffi.Int>();
      final walked = _bindingsLibrary.TCOD_dijkstra_path_walk(dijkstra, x, y);
      if (!walked) {
        return null;
      }
      return (x: x.value, y: y.value);
    });
  }

  void reversePath(ffi.Pointer<bindings.TCOD_Dijkstra> dijkstra) {
    requireNonNullPointer(
      dijkstra,
      operation: 'reverse dijkstra path',
      nativeSymbol: 'TCOD_dijkstra_reverse',
    );
    _bindingsLibrary.TCOD_dijkstra_reverse(dijkstra);
  }
}
