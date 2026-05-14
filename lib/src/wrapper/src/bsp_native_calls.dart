import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../bsp/src/tcod_bsp_validation.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for BSP create/query/mutation calls.
final class TcodBspNativeCalls {
  TcodBspNativeCalls(this._bindingsLibrary);

  factory TcodBspNativeCalls.forDefaultRuntime() {
    return TcodBspNativeCalls(tcodDefaultBindings());
  }

  factory TcodBspNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodBspNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_bsp_t> createBsp({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    requirePositiveTcodBspDimension(width, 'width');
    requirePositiveTcodBspDimension(height, 'height');

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_bsp_new_with_size(x, y, width, height),
      operation: 'create BSP',
      nativeSymbol: 'TCOD_bsp_new_with_size',
      fallbackMessage: 'BSP allocation returned NULL.',
    );
  }

  void deleteBsp(ffi.Pointer<bindings.TCOD_bsp_t> node) {
    requireNonNullPointer(
      node,
      operation: 'delete BSP',
      nativeSymbol: 'TCOD_bsp_delete',
    );
    _bindingsLibrary.TCOD_bsp_delete(node);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> left(ffi.Pointer<bindings.TCOD_bsp_t> node) {
    requireNonNullPointer(
      node,
      operation: 'query BSP left child',
      nativeSymbol: 'TCOD_bsp_left',
    );
    return _bindingsLibrary.TCOD_bsp_left(node);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> right(
    ffi.Pointer<bindings.TCOD_bsp_t> node,
  ) {
    requireNonNullPointer(
      node,
      operation: 'query BSP right child',
      nativeSymbol: 'TCOD_bsp_right',
    );
    return _bindingsLibrary.TCOD_bsp_right(node);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> parent(
    ffi.Pointer<bindings.TCOD_bsp_t> node,
  ) {
    requireNonNullPointer(
      node,
      operation: 'query BSP parent',
      nativeSymbol: 'TCOD_bsp_father',
    );
    return _bindingsLibrary.TCOD_bsp_father(node);
  }

  bool isLeaf(ffi.Pointer<bindings.TCOD_bsp_t> node) {
    requireNonNullPointer(
      node,
      operation: 'query BSP leaf',
      nativeSymbol: 'TCOD_bsp_is_leaf',
    );
    return _bindingsLibrary.TCOD_bsp_is_leaf(node);
  }

  bool contains(ffi.Pointer<bindings.TCOD_bsp_t> node, int x, int y) {
    requireNonNullPointer(
      node,
      operation: 'query BSP containment',
      nativeSymbol: 'TCOD_bsp_contains',
    );
    return _bindingsLibrary.TCOD_bsp_contains(node, x, y);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> findNode(
    ffi.Pointer<bindings.TCOD_bsp_t> node,
    int x,
    int y,
  ) {
    requireNonNullPointer(
      node,
      operation: 'find BSP node',
      nativeSymbol: 'TCOD_bsp_find_node',
    );
    return _bindingsLibrary.TCOD_bsp_find_node(node, x, y);
  }

  void resize(
    ffi.Pointer<bindings.TCOD_bsp_t> node, {
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    requireNonNullPointer(
      node,
      operation: 'resize BSP',
      nativeSymbol: 'TCOD_bsp_resize',
    );
    requirePositiveTcodBspDimension(width, 'width');
    requirePositiveTcodBspDimension(height, 'height');
    _bindingsLibrary.TCOD_bsp_resize(node, x, y, width, height);
  }

  void splitOnce(
    ffi.Pointer<bindings.TCOD_bsp_t> node, {
    required bool horizontal,
    required int position,
  }) {
    requireNonNullPointer(
      node,
      operation: 'split BSP once',
      nativeSymbol: 'TCOD_bsp_split_once',
    );
    requireValidTcodBspSplitPosition(
      x: node.ref.x,
      y: node.ref.y,
      width: node.ref.w,
      height: node.ref.h,
      horizontal: horizontal,
      position: position,
    );
    _bindingsLibrary.TCOD_bsp_split_once(node, horizontal, position);
  }

  void splitRecursive(
    ffi.Pointer<bindings.TCOD_bsp_t> node,
    ffi.Pointer<bindings.TCOD_Random> randomizer, {
    required int depth,
    required int minWidth,
    required int minHeight,
    required double maxHorizontalRatio,
    required double maxVerticalRatio,
  }) {
    requireNonNullPointer(
      node,
      operation: 'split BSP recursively',
      nativeSymbol: 'TCOD_bsp_split_recursive',
    );
    requireNonNegativeTcodBspDepth(depth, 'depth');
    requirePositiveTcodBspDimension(minWidth, 'minWidth');
    requirePositiveTcodBspDimension(minHeight, 'minHeight');
    requirePositiveFiniteTcodBspRatio(maxHorizontalRatio, 'maxHorizontalRatio');
    requirePositiveFiniteTcodBspRatio(maxVerticalRatio, 'maxVerticalRatio');
    _bindingsLibrary.TCOD_bsp_split_recursive(
      node,
      randomizer,
      depth,
      minWidth,
      minHeight,
      maxHorizontalRatio,
      maxVerticalRatio,
    );
  }

  void removeChildren(ffi.Pointer<bindings.TCOD_bsp_t> node) {
    requireNonNullPointer(
      node,
      operation: 'remove BSP children',
      nativeSymbol: 'TCOD_bsp_remove_sons',
    );
    _bindingsLibrary.TCOD_bsp_remove_sons(node);
  }
}
