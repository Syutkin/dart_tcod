import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart' as pkg_ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../path/src/tcod_path_types.dart';
import '../../runtime/src/tcod_exception.dart';
import 'native_error.dart';
import 'owned_native_resource.dart';

typedef PathfinderNode = ({TcodPathPoint point, int distance});

abstract interface class PathfinderFrontier {
  void push(TcodPathPoint point, int distance);
  PathfinderNode? pop();
  void clear();
  void dispose();
}

/// Owns the native priority queue used by the Dart pathfinder.
final class TcodNativeFrontier extends OwnedNativeResource
    implements PathfinderFrontier {
  TcodNativeFrontier._(this._bindings, this._frontier, this._index);

  factory TcodNativeFrontier(bindings.TcodBindings library) {
    final index = pkg_ffi.calloc<ffi.Int>(2);
    ffi.Pointer<bindings.TCOD_Frontier> frontier = ffi.nullptr;
    try {
      frontier = callAndRequirePointer(
        library,
        () => library.TCOD_frontier_new(2),
        operation: 'create pathfinder frontier',
        nativeSymbol: 'TCOD_frontier_new',
      );
      final queue = TcodNativeFrontier._(library, frontier, index);
      queue.registerNativeFinalizer(frontier, (pointer) {
        library.TCOD_frontier_delete(pointer);
        pkg_ffi.calloc.free(index);
      });
      return queue;
    } catch (_) {
      if (frontier != ffi.nullptr) library.TCOD_frontier_delete(frontier);
      pkg_ffi.calloc.free(index);
      rethrow;
    }
  }

  final bindings.TcodBindings _bindings;
  final ffi.Pointer<bindings.TCOD_Frontier> _frontier;
  final ffi.Pointer<ffi.Int> _index;

  @override
  void push(TcodPathPoint point, int distance) {
    _index[0] = point.x;
    _index[1] = point.y;
    final size = _frontier.ref.heap.size;
    callAndRequireSuccess(
      _bindings,
      () => _bindings.TCOD_frontier_push(_frontier, _index, distance, distance),
      operation: 'push pathfinder frontier',
      nativeSymbol: 'TCOD_frontier_push',
    );
    // libtcod 2.3.4 returns success even if its underlying heap push fails.
    if (_frontier.ref.heap.size == size) {
      throw TcodNativeException(
        operation: 'push pathfinder frontier',
        nativeSymbol: 'TCOD_frontier_push',
        nativeMessage: readNativeErrorMessage(_bindings),
        fallbackMessage: 'The frontier could not allocate another node.',
      );
    }
  }

  @override
  PathfinderNode? pop() {
    final frontier = _frontier.ref;
    if (frontier.heap.size == 0) return null;
    callAndRequireSuccess(
      _bindings,
      () => _bindings.TCOD_frontier_pop(_frontier),
      operation: 'pop pathfinder frontier',
      nativeSymbol: 'TCOD_frontier_pop',
    );
    return (
      point: (x: frontier.active_index[0], y: frontier.active_index[1]),
      distance: frontier.active_dist,
    );
  }

  @override
  void clear() {
    callAndRequireSuccess(
      _bindings,
      () => _bindings.TCOD_frontier_clear(_frontier),
      operation: 'clear pathfinder frontier',
      nativeSymbol: 'TCOD_frontier_clear',
    );
  }

  @override
  void disposeResource() {
    _bindings.TCOD_frontier_delete(_frontier);
    pkg_ffi.calloc.free(_index);
  }
}
