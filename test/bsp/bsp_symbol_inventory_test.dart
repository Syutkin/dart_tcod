import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _BspNewWithSizeNative =
    ffi.Pointer<bindings.TCOD_bsp_t> Function(
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _BspDeleteNative = ffi.Void Function(ffi.Pointer<bindings.TCOD_bsp_t>);
typedef _BspNodeQueryNative =
    ffi.Pointer<bindings.TCOD_bsp_t> Function(ffi.Pointer<bindings.TCOD_bsp_t>);
typedef _BspIsLeafNative = ffi.Bool Function(ffi.Pointer<bindings.TCOD_bsp_t>);
typedef _BspContainsNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_bsp_t>, ffi.Int, ffi.Int);
typedef _BspFindNodeNative =
    ffi.Pointer<bindings.TCOD_bsp_t> Function(
      ffi.Pointer<bindings.TCOD_bsp_t>,
      ffi.Int,
      ffi.Int,
    );
typedef _BspResizeNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_bsp_t>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _BspSplitOnceNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_bsp_t>, ffi.Bool, ffi.Int);
typedef _BspSplitRecursiveNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_bsp_t>,
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Float,
      ffi.Float,
    );
typedef _BspRemoveSonsNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_bsp_t>);
typedef _BspTraverseNative =
    ffi.Bool Function(
      ffi.Pointer<bindings.TCOD_bsp_t>,
      bindings.TCOD_bsp_callback_t,
      ffi.Pointer<ffi.Void>,
    );

final List<ffi.Pointer<bindings.TCOD_bsp_t>> _allocatedBspNodes =
    <ffi.Pointer<bindings.TCOD_bsp_t>>[];
({int x, int y, int width, int height})? _lastResize;
({bool horizontal, int position})? _lastSplitOnce;
({int depth, int minHorizontalSize, int minVerticalSize})? _lastRecursiveSplit;

void main() {
  tearDown(_resetFakeState);

  group('P12-01 BSP symbol inventory', () {
    test('only the initial BSP symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>['TCOD_bsp_new'];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);

        return switch (symbolName) {
          'TCOD_bsp_new_with_size' =>
            ffi.Pointer.fromFunction<_BspNewWithSizeNative>(
              _fakeBspNewWithSize,
            ).cast<T>(),
          'TCOD_bsp_delete' => ffi.Pointer.fromFunction<_BspDeleteNative>(
            _fakeBspDelete,
          ).cast<T>(),
          'TCOD_bsp_left' => ffi.Pointer.fromFunction<_BspNodeQueryNative>(
            _fakeBspLeft,
          ).cast<T>(),
          'TCOD_bsp_right' => ffi.Pointer.fromFunction<_BspNodeQueryNative>(
            _fakeBspRight,
          ).cast<T>(),
          'TCOD_bsp_father' => ffi.Pointer.fromFunction<_BspNodeQueryNative>(
            _fakeBspFather,
          ).cast<T>(),
          'TCOD_bsp_is_leaf' => ffi.Pointer.fromFunction<_BspIsLeafNative>(
            _fakeBspIsLeaf,
            false,
          ).cast<T>(),
          'TCOD_bsp_contains' => ffi.Pointer.fromFunction<_BspContainsNative>(
            _fakeBspContains,
            false,
          ).cast<T>(),
          'TCOD_bsp_find_node' => ffi.Pointer.fromFunction<_BspFindNodeNative>(
            _fakeBspFindNode,
          ).cast<T>(),
          'TCOD_bsp_resize' => ffi.Pointer.fromFunction<_BspResizeNative>(
            _fakeBspResize,
          ).cast<T>(),
          'TCOD_bsp_split_once' =>
            ffi.Pointer.fromFunction<_BspSplitOnceNative>(
              _fakeBspSplitOnce,
            ).cast<T>(),
          'TCOD_bsp_split_recursive' =>
            ffi.Pointer.fromFunction<_BspSplitRecursiveNative>(
              _fakeBspSplitRecursive,
            ).cast<T>(),
          'TCOD_bsp_remove_sons' =>
            ffi.Pointer.fromFunction<_BspRemoveSonsNative>(
              _fakeBspRemoveSons,
            ).cast<T>(),
          'TCOD_bsp_traverse_pre_order' =>
            ffi.Pointer.fromFunction<_BspTraverseNative>(
              _fakeBspTraverse,
              false,
            ).cast<T>(),
          'TCOD_bsp_traverse_in_order' =>
            ffi.Pointer.fromFunction<_BspTraverseNative>(
              _fakeBspTraverse,
              false,
            ).cast<T>(),
          'TCOD_bsp_traverse_post_order' =>
            ffi.Pointer.fromFunction<_BspTraverseNative>(
              _fakeBspTraverse,
              false,
            ).cast<T>(),
          'TCOD_bsp_traverse_level_order' =>
            ffi.Pointer.fromFunction<_BspTraverseNative>(
              _fakeBspTraverse,
              false,
            ).cast<T>(),
          'TCOD_bsp_traverse_inverted_level_order' =>
            ffi.Pointer.fromFunction<_BspTraverseNative>(
              _fakeBspTraverse,
              false,
            ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });
      final callback =
          ffi.Pointer<
            ffi.NativeFunction<bindings.TCOD_bsp_callback_tFunction>
          >.fromAddress(0xB5C);
      final randomizer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA01);

      final root = bindingsLibrary.TCOD_bsp_new_with_size(1, 2, 30, 20);
      final left = bindingsLibrary.TCOD_bsp_left(root);
      final right = bindingsLibrary.TCOD_bsp_right(root);
      final father = bindingsLibrary.TCOD_bsp_father(left);
      final isLeaf = bindingsLibrary.TCOD_bsp_is_leaf(root);
      final contains = bindingsLibrary.TCOD_bsp_contains(root, 10, 12);
      final found = bindingsLibrary.TCOD_bsp_find_node(root, 10, 12);
      bindingsLibrary.TCOD_bsp_resize(root, 3, 4, 40, 25);
      bindingsLibrary.TCOD_bsp_split_once(root, true, 12);
      bindingsLibrary.TCOD_bsp_split_recursive(
        root,
        randomizer,
        2,
        5,
        6,
        1.5,
        1.75,
      );
      bindingsLibrary.TCOD_bsp_traverse_pre_order(root, callback, ffi.nullptr);
      bindingsLibrary.TCOD_bsp_traverse_in_order(root, callback, ffi.nullptr);
      bindingsLibrary.TCOD_bsp_traverse_post_order(root, callback, ffi.nullptr);
      bindingsLibrary.TCOD_bsp_traverse_level_order(
        root,
        callback,
        ffi.nullptr,
      );
      bindingsLibrary.TCOD_bsp_traverse_inverted_level_order(
        root,
        callback,
        ffi.nullptr,
      );
      bindingsLibrary.TCOD_bsp_remove_sons(root);
      bindingsLibrary.TCOD_bsp_delete(root);

      expect(root.ref.x, 1);
      expect(root.ref.y, 2);
      expect(root.ref.w, 30);
      expect(root.ref.h, 20);
      expect(root.ref.position, 12);
      expect(root.ref.level, 0);
      expect(root.ref.horizontal, isTrue);
      expect(left.address, 0xB02);
      expect(right.address, 0xB03);
      expect(father.address, root.address);
      expect(isLeaf, isFalse);
      expect(contains, isTrue);
      expect(found.address, 0xB04);
      expect(_lastResize, (x: 3, y: 4, width: 40, height: 25));
      expect(_lastSplitOnce, (horizontal: true, position: 12));
      expect(_lastRecursiveSplit, (
        depth: 2,
        minHorizontalSize: 5,
        minVerticalSize: 6,
      ));
      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_bsp_new_with_size',
          'TCOD_bsp_left',
          'TCOD_bsp_right',
          'TCOD_bsp_father',
          'TCOD_bsp_is_leaf',
          'TCOD_bsp_contains',
          'TCOD_bsp_find_node',
          'TCOD_bsp_resize',
          'TCOD_bsp_split_once',
          'TCOD_bsp_split_recursive',
          'TCOD_bsp_traverse_pre_order',
          'TCOD_bsp_traverse_in_order',
          'TCOD_bsp_traverse_post_order',
          'TCOD_bsp_traverse_level_order',
          'TCOD_bsp_traverse_inverted_level_order',
          'TCOD_bsp_remove_sons',
          'TCOD_bsp_delete',
        ]),
      );
      expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
    });
  });
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspNewWithSize(
  int x,
  int y,
  int width,
  int height,
) {
  final node = pkg_ffi.calloc<bindings.TCOD_bsp_t>();
  _allocatedBspNodes.add(node);
  node.ref.x = x;
  node.ref.y = y;
  node.ref.w = width;
  node.ref.h = height;
  node.ref.position = 0;
  node.ref.level = 0;
  node.ref.horizontal = false;
  return node;
}

void _fakeBspDelete(ffi.Pointer<bindings.TCOD_bsp_t> node) {}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspLeft(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB02);
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspRight(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB03);
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspFather(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  return _allocatedBspNodes.first;
}

bool _fakeBspIsLeaf(ffi.Pointer<bindings.TCOD_bsp_t> node) {
  return false;
}

bool _fakeBspContains(ffi.Pointer<bindings.TCOD_bsp_t> node, int x, int y) {
  return true;
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspFindNode(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  int x,
  int y,
) {
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB04);
}

void _fakeBspResize(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  int x,
  int y,
  int width,
  int height,
) {
  _lastResize = (x: x, y: y, width: width, height: height);
}

void _fakeBspSplitOnce(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  bool horizontal,
  int position,
) {
  _lastSplitOnce = (horizontal: horizontal, position: position);
  node.ref.horizontal = horizontal;
  node.ref.position = position;
}

void _fakeBspSplitRecursive(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  ffi.Pointer<bindings.TCOD_Random> randomizer,
  int depth,
  int minHorizontalSize,
  int minVerticalSize,
  double maxHorizontalRatio,
  double maxVerticalRatio,
) {
  _lastRecursiveSplit = (
    depth: depth,
    minHorizontalSize: minHorizontalSize,
    minVerticalSize: minVerticalSize,
  );
}

void _fakeBspRemoveSons(ffi.Pointer<bindings.TCOD_bsp_t> node) {}

bool _fakeBspTraverse(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  bindings.TCOD_bsp_callback_t listener,
  ffi.Pointer<ffi.Void> userData,
) {
  return true;
}

void _resetFakeState() {
  for (final node in _allocatedBspNodes) {
    pkg_ffi.calloc.free(node);
  }
  _allocatedBspNodes.clear();
  _lastResize = null;
  _lastSplitOnce = null;
  _lastRecursiveSplit = null;
}
