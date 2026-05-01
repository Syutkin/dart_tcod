import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

const int tcodPathfinderInt32Type = -4;

/// Internal low-level marshalling layer for 2D pathfinder calls.
final class TcodPathfinderNativeCalls {
  TcodPathfinderNativeCalls(this._bindingsLibrary);

  factory TcodPathfinderNativeCalls.forDefaultRuntime() {
    return TcodPathfinderNativeCalls(tcodDefaultBindings());
  }

  factory TcodPathfinderNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodPathfinderNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Pathfinder> createPathfinder2d({
    required int width,
    required int height,
  }) {
    return withNativeAllocationScope((scope) {
      final shape = scope.allocateArray<ffi.Size>(2);
      shape[0] = height;
      shape[1] = width;
      return callAndRequirePointer(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_pf_new(2, shape),
        operation: 'create pathfinder',
        nativeSymbol: 'TCOD_pf_new',
        fallbackMessage: 'Pathfinder allocation returned NULL.',
      );
    });
  }

  void deletePathfinder(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
    requireNonNullPointer(
      pathfinder,
      operation: 'delete pathfinder',
      nativeSymbol: 'TCOD_pf_delete',
    );
    _bindingsLibrary.TCOD_pf_delete(pathfinder);
  }

  void setDistanceBuffer2d(
    ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
    ffi.Pointer<ffi.Int32> distance, {
    required int width,
  }) {
    _setArray2d(
      pathfinder,
      distance,
      width: width,
      operation: 'set pathfinder distance buffer',
      nativeSymbol: 'TCOD_pf_set_distance_pointer',
      call: (strides) => _bindingsLibrary.TCOD_pf_set_distance_pointer(
        pathfinder,
        distance.cast<ffi.Void>(),
        tcodPathfinderInt32Type,
        strides,
      ),
    );
  }

  void setGraph2dBuffer(
    ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
    ffi.Pointer<ffi.Int32> costs, {
    required int width,
    required int cardinalCost,
    required int diagonalCost,
  }) {
    _setArray2d(
      pathfinder,
      costs,
      width: width,
      operation: 'set pathfinder graph buffer',
      nativeSymbol: 'TCOD_pf_set_graph2d_pointer',
      call: (strides) => _bindingsLibrary.TCOD_pf_set_graph2d_pointer(
        pathfinder,
        costs.cast<ffi.Void>(),
        tcodPathfinderInt32Type,
        strides,
        cardinalCost,
        diagonalCost,
      ),
    );
  }

  void setTraversalBuffer2d(
    ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
    ffi.Pointer<ffi.Int32> traversal, {
    required int width,
  }) {
    requireNonNullPointer(
      pathfinder,
      operation: 'set pathfinder traversal buffer',
      nativeSymbol: 'TCOD_pf_set_traversal_pointer',
    );
    requireNonNullPointer(
      traversal,
      operation: 'set pathfinder traversal buffer',
      nativeSymbol: 'TCOD_pf_set_traversal_pointer',
    );

    withNativeAllocationScope((scope) {
      final strides = scope.allocateArray<ffi.Size>(3);
      strides[0] = width * 2 * ffi.sizeOf<ffi.Int32>();
      strides[1] = 2 * ffi.sizeOf<ffi.Int32>();
      strides[2] = ffi.sizeOf<ffi.Int32>();
      _bindingsLibrary.TCOD_pf_set_traversal_pointer(
        pathfinder,
        traversal.cast<ffi.Void>(),
        tcodPathfinderInt32Type,
        strides,
      );
    });
  }

  void rebuildFrontier(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
    requireNonNullPointer(
      pathfinder,
      operation: 'rebuild pathfinder frontier',
      nativeSymbol: 'TCOD_pf_recompile',
    );
    callAndRequireNonNegativeResult(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_pf_recompile(pathfinder),
      operation: 'rebuild pathfinder frontier',
      nativeSymbol: 'TCOD_pf_recompile',
    );
  }

  void compute(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
    requireNonNullPointer(
      pathfinder,
      operation: 'compute pathfinder',
      nativeSymbol: 'TCOD_pf_compute',
    );
    callAndRequireNonNegativeResult(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_pf_compute(pathfinder),
      operation: 'compute pathfinder',
      nativeSymbol: 'TCOD_pf_compute',
    );
  }

  void computeStep(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
    requireNonNullPointer(
      pathfinder,
      operation: 'compute pathfinder step',
      nativeSymbol: 'TCOD_pf_compute_step',
    );
    callAndRequireNonNegativeResult(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_pf_compute_step(pathfinder),
      operation: 'compute pathfinder step',
      nativeSymbol: 'TCOD_pf_compute_step',
    );
  }

  void _setArray2d(
    ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
    ffi.Pointer<ffi.Int32> data, {
    required int width,
    required String operation,
    required String nativeSymbol,
    required void Function(ffi.Pointer<ffi.Size> strides) call,
  }) {
    requireNonNullPointer(
      pathfinder,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
    requireNonNullPointer(
      data,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );

    withNativeAllocationScope((scope) {
      final strides = scope.allocateArray<ffi.Size>(2);
      strides[0] = width * ffi.sizeOf<ffi.Int32>();
      strides[1] = ffi.sizeOf<ffi.Int32>();
      call(strides);
    });
  }
}
