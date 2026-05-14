import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../random/src/tcod_random.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_bsp_validation.dart';

typedef CreateNativeBspCallback =
    ffi.Pointer<bindings.TCOD_bsp_t> Function({
      required int x,
      required int y,
      required int width,
      required int height,
    });
typedef DeleteNativeBspCallback =
    void Function(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp);
typedef NativeBspNodeCallback =
    ffi.Pointer<bindings.TCOD_bsp_t> Function(
      ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
    );
typedef NativeBspBoolCallback =
    bool Function(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp);
typedef NativeBspContainsCallback =
    bool Function(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, int x, int y);
typedef NativeBspFindNodeCallback =
    ffi.Pointer<bindings.TCOD_bsp_t> Function(
      ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
      int x,
      int y,
    );
typedef NativeBspResizeCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
      required int x,
      required int y,
      required int width,
      required int height,
    });
typedef NativeBspSplitOnceCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
      required bool horizontal,
      required int position,
    });
typedef NativeBspSplitRecursiveCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
      ffi.Pointer<bindings.TCOD_Random> nativeRandom, {
      required int depth,
      required int minWidth,
      required int minHeight,
      required double maxHorizontalRatio,
      required double maxVerticalRatio,
    });
typedef NativeBspVoidCallback =
    void Function(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp);

/// Safe owner/view for a native libtcod BSP node.
final class TcodBsp extends OwnedNativeResource {
  TcodBsp._(
    this._nativeBsp,
    this._deleteNativeBsp,
    this._leftNativeBsp,
    this._rightNativeBsp,
    this._parentNativeBsp,
    this._isNativeBspLeaf,
    this._nativeBspContains,
    this._findNativeBspNode,
    this._resizeNativeBsp,
    this._splitNativeBspOnce,
    this._splitNativeBspRecursive,
    this._removeNativeBspChildren, {
    required TcodBsp? root,
    required bool ownsNativeBsp,
    required int viewGeneration,
  }) : _root = root,
       _ownsNativeBsp = ownsNativeBsp,
       _viewGeneration = viewGeneration;

  /// Create a native BSP root with a concrete rectangle.
  factory TcodBsp.create({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    final nativeCalls = TcodBspNativeCalls.forDefaultRuntime();
    return _createTcodBsp(
      x: x,
      y: y,
      width: width,
      height: height,
      createNativeBsp: nativeCalls.createBsp,
      deleteNativeBsp: nativeCalls.deleteBsp,
      leftNativeBsp: nativeCalls.left,
      rightNativeBsp: nativeCalls.right,
      parentNativeBsp: nativeCalls.parent,
      isNativeBspLeaf: nativeCalls.isLeaf,
      nativeBspContains: nativeCalls.contains,
      findNativeBspNode: nativeCalls.findNode,
      resizeNativeBsp: nativeCalls.resize,
      splitNativeBspOnce: nativeCalls.splitOnce,
      splitNativeBspRecursive: nativeCalls.splitRecursive,
      removeNativeBspChildren: nativeCalls.removeChildren,
    );
  }

  ffi.Pointer<bindings.TCOD_bsp_t> _nativeBsp;
  final DeleteNativeBspCallback _deleteNativeBsp;
  final NativeBspNodeCallback _leftNativeBsp;
  final NativeBspNodeCallback _rightNativeBsp;
  final NativeBspNodeCallback _parentNativeBsp;
  final NativeBspBoolCallback _isNativeBspLeaf;
  final NativeBspContainsCallback _nativeBspContains;
  final NativeBspFindNodeCallback _findNativeBspNode;
  final NativeBspResizeCallback _resizeNativeBsp;
  final NativeBspSplitOnceCallback _splitNativeBspOnce;
  final NativeBspSplitRecursiveCallback _splitNativeBspRecursive;
  final NativeBspVoidCallback _removeNativeBspChildren;
  final TcodBsp? _root;
  final bool _ownsNativeBsp;
  final int _viewGeneration;
  int _treeGeneration = 0;

  /// Rectangle left coordinate.
  int get x => _nativeBspHandleForOperation('x').ref.x;

  /// Rectangle top coordinate.
  int get y => _nativeBspHandleForOperation('y').ref.y;

  /// Rectangle width.
  int get width => _nativeBspHandleForOperation('width').ref.w;

  /// Rectangle height.
  int get height => _nativeBspHandleForOperation('height').ref.h;

  /// Depth level of this node.
  int get level => _nativeBspHandleForOperation('level').ref.level;

  /// Split position for this node.
  int get position => _nativeBspHandleForOperation('position').ref.position;

  /// Whether this node was split horizontally.
  bool get horizontal =>
      _nativeBspHandleForOperation('horizontal').ref.horizontal;

  /// Left child, or `null` when this node is a leaf.
  TcodBsp? get left {
    final nativeBsp = _nativeBspHandleForOperation('left');
    return _borrowedView(_leftNativeBsp(nativeBsp));
  }

  /// Right child, or `null` when this node is a leaf.
  TcodBsp? get right {
    final nativeBsp = _nativeBspHandleForOperation('right');
    return _borrowedView(_rightNativeBsp(nativeBsp));
  }

  /// Parent node, or `null` when this node is the root.
  TcodBsp? get parent {
    final nativeBsp = _nativeBspHandleForOperation('parent');
    return _borrowedView(_parentNativeBsp(nativeBsp));
  }

  /// Children as `(left, right)` when split, otherwise an empty list.
  List<TcodBsp> get children {
    final leftChild = left;
    final rightChild = right;
    if (leftChild == null || rightChild == null) {
      return const <TcodBsp>[];
    }
    return <TcodBsp>[leftChild, rightChild];
  }

  /// Whether this node has no children.
  bool get isLeaf {
    final nativeBsp = _nativeBspHandleForOperation('isLeaf');
    return _isNativeBspLeaf(nativeBsp);
  }

  /// Return whether this node contains [x], [y].
  bool contains(int x, int y) {
    final nativeBsp = _nativeBspHandleForOperation('contains');
    return _nativeBspContains(nativeBsp, x, y);
  }

  /// Return the deepest node containing [x], [y], or `null`.
  TcodBsp? findNode(int x, int y) {
    final nativeBsp = _nativeBspHandleForOperation('findNode');
    return _borrowedView(_findNativeBspNode(nativeBsp, x, y));
  }

  /// Resize this node and any existing children.
  void resize({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    requirePositiveTcodBspDimension(width, 'width');
    requirePositiveTcodBspDimension(height, 'height');
    final nativeBsp = _nativeBspHandleForOperation('resize');
    _resizeNativeBsp(nativeBsp, x: x, y: y, width: width, height: height);
  }

  /// Split this leaf node into two children.
  void splitOnce({required bool horizontal, required int position}) {
    final nativeBsp = _nativeBspHandleForOperation('splitOnce');
    if (!_isNativeBspLeaf(nativeBsp)) {
      throw StateError('splitOnce requires a leaf BSP node.');
    }
    requireValidTcodBspSplitPosition(
      x: nativeBsp.ref.x,
      y: nativeBsp.ref.y,
      width: nativeBsp.ref.w,
      height: nativeBsp.ref.h,
      horizontal: horizontal,
      position: position,
    );
    _splitNativeBspOnce(nativeBsp, horizontal: horizontal, position: position);
    _rootOwner._incrementTreeGeneration();
  }

  /// Recursively split this node.
  void splitRecursive({
    required int depth,
    required int minWidth,
    required int minHeight,
    required double maxHorizontalRatio,
    required double maxVerticalRatio,
    TcodRandom? random,
  }) {
    requireNonNegativeTcodBspDepth(depth, 'depth');
    requirePositiveTcodBspDimension(minWidth, 'minWidth');
    requirePositiveTcodBspDimension(minHeight, 'minHeight');
    requirePositiveFiniteTcodBspRatio(maxHorizontalRatio, 'maxHorizontalRatio');
    requirePositiveFiniteTcodBspRatio(maxVerticalRatio, 'maxVerticalRatio');
    final nativeBsp = _nativeBspHandleForOperation('splitRecursive');
    final nativeRandom = random == null
        ? ffi.nullptr
        : nativeRandomHandleForOperation(
            random,
            operation: 'splitRecursive random',
          );
    _splitNativeBspRecursive(
      nativeBsp,
      nativeRandom,
      depth: depth,
      minWidth: minWidth,
      minHeight: minHeight,
      maxHorizontalRatio: maxHorizontalRatio,
      maxVerticalRatio: maxVerticalRatio,
    );
    _rootOwner._incrementTreeGeneration();
  }

  /// Remove all children from this node.
  void removeChildren() {
    final nativeBsp = _nativeBspHandleForOperation('removeChildren');
    _removeNativeBspChildren(nativeBsp);
    _rootOwner._incrementTreeGeneration();
  }

  /// Traverse this tree in pre-order.
  Iterable<TcodBsp> preOrder() sync* {
    _nativeBspHandleForOperation('preOrder');
    yield this;
    for (final child in children) {
      yield* child.preOrder();
    }
  }

  /// Traverse this tree in in-order.
  Iterable<TcodBsp> inOrder() sync* {
    _nativeBspHandleForOperation('inOrder');
    final currentChildren = children;
    if (currentChildren.isEmpty) {
      yield this;
      return;
    }
    yield* currentChildren[0].inOrder();
    yield this;
    yield* currentChildren[1].inOrder();
  }

  /// Traverse this tree in post-order.
  Iterable<TcodBsp> postOrder() sync* {
    _nativeBspHandleForOperation('postOrder');
    for (final child in children) {
      yield* child.postOrder();
    }
    yield this;
  }

  /// Traverse this tree in level-order.
  Iterable<TcodBsp> levelOrder() sync* {
    _nativeBspHandleForOperation('levelOrder');
    var next = <TcodBsp>[this];
    while (next.isNotEmpty) {
      final level = next;
      next = <TcodBsp>[];
      for (final node in level) {
        yield node;
        next.addAll(node.children);
      }
    }
  }

  /// Traverse this tree in inverse level-order.
  Iterable<TcodBsp> invertedLevelOrder() sync* {
    _nativeBspHandleForOperation('invertedLevelOrder');
    final levels = <List<TcodBsp>>[];
    var next = <TcodBsp>[this];
    while (next.isNotEmpty) {
      final level = next;
      levels.add(level);
      next = <TcodBsp>[];
      for (final node in level) {
        next.addAll(node.children);
      }
    }
    for (final level in levels.reversed) {
      yield* level;
    }
  }

  @override
  void disposeResource() {
    final nativeBsp = _nativeBsp;
    _nativeBsp = ffi.nullptr;
    if (_ownsNativeBsp) {
      _deleteNativeBsp(nativeBsp);
      _incrementTreeGeneration();
    }
  }

  TcodBsp get _rootOwner => _root ?? this;

  ffi.Pointer<bindings.TCOD_bsp_t> _nativeBspHandleForOperation(
    String operation,
  ) {
    ensureNotDisposed(operation);
    final root = _root;
    if (root != null) {
      root.ensureNotDisposed('$operation BSP root');
      if (_viewGeneration != root._treeGeneration) {
        throw StateError(
          'Borrowed TcodBsp view is no longer valid after tree mutation.',
        );
      }
    }
    return _nativeBsp;
  }

  TcodBsp? _borrowedView(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) {
    if (nativeBsp == ffi.nullptr) {
      return null;
    }
    final root = _rootOwner;
    if (nativeBsp.address == root._nativeBsp.address) {
      return root;
    }
    return TcodBsp._(
      nativeBsp,
      _deleteNativeBsp,
      _leftNativeBsp,
      _rightNativeBsp,
      _parentNativeBsp,
      _isNativeBspLeaf,
      _nativeBspContains,
      _findNativeBspNode,
      _resizeNativeBsp,
      _splitNativeBspOnce,
      _splitNativeBspRecursive,
      _removeNativeBspChildren,
      root: root,
      ownsNativeBsp: false,
      viewGeneration: root._treeGeneration,
    );
  }

  void _incrementTreeGeneration() {
    _treeGeneration++;
  }
}

TcodBsp createTcodBspForTest({
  required int x,
  required int y,
  required int width,
  required int height,
  required CreateNativeBspCallback createNativeBsp,
  required DeleteNativeBspCallback deleteNativeBsp,
  NativeBspNodeCallback leftNativeBsp = _noopNativeBspNode,
  NativeBspNodeCallback rightNativeBsp = _noopNativeBspNode,
  NativeBspNodeCallback parentNativeBsp = _noopNativeBspNode,
  NativeBspBoolCallback isNativeBspLeaf = _noopIsNativeBspLeaf,
  NativeBspContainsCallback nativeBspContains = _noopNativeBspContains,
  NativeBspFindNodeCallback findNativeBspNode = _noopFindNativeBspNode,
  NativeBspResizeCallback resizeNativeBsp = _noopResizeNativeBsp,
  NativeBspSplitOnceCallback splitNativeBspOnce = _noopSplitNativeBspOnce,
  NativeBspSplitRecursiveCallback splitNativeBspRecursive =
      _noopSplitNativeBspRecursive,
  NativeBspVoidCallback removeNativeBspChildren = _noopRemoveNativeBspChildren,
}) {
  return _createTcodBsp(
    x: x,
    y: y,
    width: width,
    height: height,
    createNativeBsp: createNativeBsp,
    deleteNativeBsp: deleteNativeBsp,
    leftNativeBsp: leftNativeBsp,
    rightNativeBsp: rightNativeBsp,
    parentNativeBsp: parentNativeBsp,
    isNativeBspLeaf: isNativeBspLeaf,
    nativeBspContains: nativeBspContains,
    findNativeBspNode: findNativeBspNode,
    resizeNativeBsp: resizeNativeBsp,
    splitNativeBspOnce: splitNativeBspOnce,
    splitNativeBspRecursive: splitNativeBspRecursive,
    removeNativeBspChildren: removeNativeBspChildren,
  );
}

TcodBsp _createTcodBsp({
  required int x,
  required int y,
  required int width,
  required int height,
  required CreateNativeBspCallback createNativeBsp,
  required DeleteNativeBspCallback deleteNativeBsp,
  required NativeBspNodeCallback leftNativeBsp,
  required NativeBspNodeCallback rightNativeBsp,
  required NativeBspNodeCallback parentNativeBsp,
  required NativeBspBoolCallback isNativeBspLeaf,
  required NativeBspContainsCallback nativeBspContains,
  required NativeBspFindNodeCallback findNativeBspNode,
  required NativeBspResizeCallback resizeNativeBsp,
  required NativeBspSplitOnceCallback splitNativeBspOnce,
  required NativeBspSplitRecursiveCallback splitNativeBspRecursive,
  required NativeBspVoidCallback removeNativeBspChildren,
}) {
  requirePositiveTcodBspDimension(width, 'width');
  requirePositiveTcodBspDimension(height, 'height');
  final nativeBsp = createNativeBsp(x: x, y: y, width: width, height: height);
  final bsp = TcodBsp._(
    nativeBsp,
    deleteNativeBsp,
    leftNativeBsp,
    rightNativeBsp,
    parentNativeBsp,
    isNativeBspLeaf,
    nativeBspContains,
    findNativeBspNode,
    resizeNativeBsp,
    splitNativeBspOnce,
    splitNativeBspRecursive,
    removeNativeBspChildren,
    root: null,
    ownsNativeBsp: true,
    viewGeneration: 0,
  );
  bsp.registerNativeFinalizer(nativeBsp, deleteNativeBsp);
  return bsp;
}

ffi.Pointer<bindings.TCOD_bsp_t> nativeBspHandleForOperation(
  TcodBsp bsp, {
  required String operation,
}) {
  return bsp._nativeBspHandleForOperation(operation);
}

ffi.Pointer<bindings.TCOD_bsp_t> _noopNativeBspNode(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
) {
  return ffi.nullptr;
}

bool _noopIsNativeBspLeaf(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) => true;

bool _noopNativeBspContains(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  int x,
  int y,
) => false;

ffi.Pointer<bindings.TCOD_bsp_t> _noopFindNativeBspNode(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  int x,
  int y,
) {
  return ffi.nullptr;
}

void _noopResizeNativeBsp(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
  required int x,
  required int y,
  required int width,
  required int height,
}) {}

void _noopSplitNativeBspOnce(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
  required bool horizontal,
  required int position,
}) {}

void _noopSplitNativeBspRecursive(
  ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  ffi.Pointer<bindings.TCOD_Random> nativeRandom, {
  required int depth,
  required int minWidth,
  required int minHeight,
  required double maxHorizontalRatio,
  required double maxVerticalRatio,
}) {}

void _noopRemoveNativeBspChildren(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) {}
