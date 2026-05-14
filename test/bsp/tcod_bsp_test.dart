import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/bsp/src/tcod_bsp.dart' as internal;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as random_internal;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('TcodBsp', () {
    late _FakeBspTree tree;

    setUp(() {
      tree = _FakeBspTree();
    });

    tearDown(() {
      tree.dispose();
    });

    test('is available from the public package entrypoint', () {
      final bsp = _createBsp(tree);

      expect(bsp, isA<TcodBsp>());
      expect(bsp.x, 1);
      expect(bsp.y, 2);
      expect(bsp.width, 30);
      expect(bsp.height, 20);
      expect(bsp.level, 0);
      expect(bsp.position, 0);
      expect(bsp.horizontal, isFalse);
    });

    test('dispose releases only the root native BSP once', () {
      final bsp = _createBsp(tree);
      tree.splitOnce(tree.root, horizontal: false, position: 12);
      final left = bsp.left!;

      left.dispose();
      bsp.dispose();
      bsp.dispose();

      expect(tree.deleted, <int>[tree.root.address]);
    });

    test('borrowed views reject use after root disposal', () {
      final bsp = _createBsp(tree);
      tree.splitOnce(tree.root, horizontal: false, position: 12);
      final left = bsp.left!;

      bsp.dispose();

      expect(
        () => left.x,
        throwsA(
          isA<TcodDisposedException>()
              .having((error) => error.resourceType, 'resourceType', 'TcodBsp')
              .having((error) => error.operation, 'operation', 'x BSP root'),
        ),
      );
    });

    test('child parent and findNode return borrowed node views', () {
      final bsp = _createBsp(tree);
      tree.splitOnce(tree.root, horizontal: false, position: 12);

      final children = bsp.children;
      final left = bsp.left!;
      final right = bsp.right!;
      final parent = left.parent;
      final found = bsp.findNode(20, 3);

      expect(children, hasLength(2));
      expect(left.x, 1);
      expect(left.y, 2);
      expect(left.width, 11);
      expect(right.x, 12);
      expect(right.width, 19);
      expect(parent, same(bsp));
      expect(found?.x, right.x);
      expect(found?.width, right.width);
    });

    test('leaf nodes expose empty children and null child getters', () {
      final bsp = _createBsp(tree);

      expect(bsp.isLeaf, isTrue);
      expect(bsp.left, isNull);
      expect(bsp.right, isNull);
      expect(bsp.parent, isNull);
      expect(bsp.children, isEmpty);
      expect(bsp.findNode(200, 200), isNull);
    });

    test('contains resize split and remove route through callbacks', () {
      final bsp = _createBsp(tree);

      expect(bsp.contains(3, 4), isTrue);
      expect(bsp.contains(99, 4), isFalse);

      bsp.resize(x: 0, y: 0, width: 40, height: 24);
      expect((bsp.x, bsp.y, bsp.width, bsp.height), (0, 0, 40, 24));

      bsp.splitOnce(horizontal: true, position: 10);
      expect(bsp.isLeaf, isFalse);
      expect(bsp.horizontal, isTrue);
      expect(bsp.position, 10);

      bsp.removeChildren();
      expect(bsp.isLeaf, isTrue);
    });

    test('splitRecursive accepts optional random and validates arguments', () {
      final bsp = _createBsp(tree);
      final random = random_internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA77),
        deleteNativeRandom: (_) {},
      );

      bsp.splitRecursive(
        depth: 2,
        minWidth: 3,
        minHeight: 4,
        maxHorizontalRatio: 1.5,
        maxVerticalRatio: 1.75,
        random: random,
      );

      expect(tree.lastRecursiveSplit, (
        address: tree.root.address,
        randomAddress: 0xA77,
        depth: 2,
        minWidth: 3,
        minHeight: 4,
        maxHorizontalRatio: 1.5,
        maxVerticalRatio: 1.75,
      ));
      expect(
        () => bsp.splitRecursive(
          depth: -1,
          minWidth: 3,
          minHeight: 4,
          maxHorizontalRatio: 1.5,
          maxVerticalRatio: 1.5,
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'depth'),
        ),
      );
    });

    test('validation rejects invalid dimensions and split positions', () {
      expect(
        () => internal.createTcodBspForTest(
          x: 0,
          y: 0,
          width: 0,
          height: 1,
          createNativeBsp: tree.create,
          deleteNativeBsp: tree.delete,
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );

      final bsp = _createBsp(tree);

      expect(
        () => bsp.resize(x: 0, y: 0, width: 0, height: 1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => bsp.splitOnce(horizontal: false, position: bsp.x),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'position'),
        ),
      );
    });

    test('traversal methods return expected tree order', () {
      final bsp = _createBsp(tree);
      tree.splitOnce(tree.root, horizontal: false, position: 12);
      final left = tree.left(tree.root);
      tree.splitOnce(left, horizontal: true, position: 8);

      expect(_rects(bsp.preOrder()), <String>[
        '1,2,30,20',
        '1,2,11,20',
        '1,2,11,6',
        '1,8,11,14',
        '12,2,19,20',
      ]);
      expect(_rects(bsp.inOrder()), <String>[
        '1,2,11,6',
        '1,2,11,20',
        '1,8,11,14',
        '1,2,30,20',
        '12,2,19,20',
      ]);
      expect(_rects(bsp.postOrder()), <String>[
        '1,2,11,6',
        '1,8,11,14',
        '1,2,11,20',
        '12,2,19,20',
        '1,2,30,20',
      ]);
      expect(_rects(bsp.levelOrder()), <String>[
        '1,2,30,20',
        '1,2,11,20',
        '12,2,19,20',
        '1,2,11,6',
        '1,8,11,14',
      ]);
      expect(_rects(bsp.invertedLevelOrder()), <String>[
        '1,2,11,6',
        '1,8,11,14',
        '1,2,11,20',
        '12,2,19,20',
        '1,2,30,20',
      ]);
    });

    test('borrowed views are invalidated after topology mutations', () {
      final bsp = _createBsp(tree);
      tree.splitOnce(tree.root, horizontal: false, position: 12);
      final left = bsp.left!;

      bsp.removeChildren();

      expect(() => left.x, throwsStateError);
    });
  });
}

internal.TcodBsp _createBsp(_FakeBspTree tree) {
  return internal.createTcodBspForTest(
    x: 1,
    y: 2,
    width: 30,
    height: 20,
    createNativeBsp: tree.create,
    deleteNativeBsp: tree.delete,
    leftNativeBsp: tree.left,
    rightNativeBsp: tree.right,
    parentNativeBsp: tree.parent,
    isNativeBspLeaf: tree.isLeaf,
    nativeBspContains: tree.contains,
    findNativeBspNode: tree.findNode,
    resizeNativeBsp: tree.resize,
    splitNativeBspOnce: tree.splitOnce,
    splitNativeBspRecursive: tree.splitRecursive,
    removeNativeBspChildren: tree.removeChildren,
  );
}

List<String> _rects(Iterable<TcodBsp> nodes) {
  return <String>[
    for (final node in nodes)
      '${node.x},${node.y},${node.width},${node.height}',
  ];
}

final class _FakeBspTree {
  final Map<int, ffi.Pointer<bindings.TCOD_bsp_t>> nodes =
      <int, ffi.Pointer<bindings.TCOD_bsp_t>>{};
  final Map<int, ({int? left, int? right, int? parent})> links =
      <int, ({int? left, int? right, int? parent})>{};
  final List<int> deleted = <int>[];
  late ffi.Pointer<bindings.TCOD_bsp_t> root;
  ({
    int address,
    int randomAddress,
    int depth,
    int minWidth,
    int minHeight,
    double maxHorizontalRatio,
    double maxVerticalRatio,
  })?
  lastRecursiveSplit;

  ffi.Pointer<bindings.TCOD_bsp_t> create({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    root = _allocate(x: x, y: y, width: width, height: height, level: 0);
    return root;
  }

  void delete(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) {
    deleted.add(nativeBsp.address);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> left(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  ) {
    return _linked(nativeBsp.address, (link) => link.left);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> right(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  ) {
    return _linked(nativeBsp.address, (link) => link.right);
  }

  ffi.Pointer<bindings.TCOD_bsp_t> parent(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
  ) {
    return _linked(nativeBsp.address, (link) => link.parent);
  }

  bool isLeaf(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) {
    final link = links[nativeBsp.address];
    return link == null || link.left == null || link.right == null;
  }

  bool contains(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, int x, int y) {
    final node = nativeBsp.ref;
    return x >= node.x &&
        x < node.x + node.w &&
        y >= node.y &&
        y < node.y + node.h;
  }

  ffi.Pointer<bindings.TCOD_bsp_t> findNode(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
    int x,
    int y,
  ) {
    if (!contains(nativeBsp, x, y)) {
      return ffi.nullptr;
    }
    for (final child in <ffi.Pointer<bindings.TCOD_bsp_t>>[
      left(nativeBsp),
      right(nativeBsp),
    ]) {
      if (child != ffi.nullptr && contains(child, x, y)) {
        return findNode(child, x, y);
      }
    }
    return nativeBsp;
  }

  void resize(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    nativeBsp.ref.x = x;
    nativeBsp.ref.y = y;
    nativeBsp.ref.w = width;
    nativeBsp.ref.h = height;
  }

  void splitOnce(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp, {
    required bool horizontal,
    required int position,
  }) {
    nativeBsp.ref.horizontal = horizontal;
    nativeBsp.ref.position = position;
    final leftNode = horizontal
        ? _allocate(
            x: nativeBsp.ref.x,
            y: nativeBsp.ref.y,
            width: nativeBsp.ref.w,
            height: position - nativeBsp.ref.y,
            level: nativeBsp.ref.level + 1,
          )
        : _allocate(
            x: nativeBsp.ref.x,
            y: nativeBsp.ref.y,
            width: position - nativeBsp.ref.x,
            height: nativeBsp.ref.h,
            level: nativeBsp.ref.level + 1,
          );
    final rightNode = horizontal
        ? _allocate(
            x: nativeBsp.ref.x,
            y: position,
            width: nativeBsp.ref.w,
            height: nativeBsp.ref.y + nativeBsp.ref.h - position,
            level: nativeBsp.ref.level + 1,
          )
        : _allocate(
            x: position,
            y: nativeBsp.ref.y,
            width: nativeBsp.ref.x + nativeBsp.ref.w - position,
            height: nativeBsp.ref.h,
            level: nativeBsp.ref.level + 1,
          );
    links[nativeBsp.address] = (
      left: leftNode.address,
      right: rightNode.address,
      parent: links[nativeBsp.address]?.parent,
    );
    links[leftNode.address] = (
      left: null,
      right: null,
      parent: nativeBsp.address,
    );
    links[rightNode.address] = (
      left: null,
      right: null,
      parent: nativeBsp.address,
    );
  }

  void splitRecursive(
    ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp,
    ffi.Pointer<bindings.TCOD_Random> nativeRandom, {
    required int depth,
    required int minWidth,
    required int minHeight,
    required double maxHorizontalRatio,
    required double maxVerticalRatio,
  }) {
    lastRecursiveSplit = (
      address: nativeBsp.address,
      randomAddress: nativeRandom.address,
      depth: depth,
      minWidth: minWidth,
      minHeight: minHeight,
      maxHorizontalRatio: maxHorizontalRatio,
      maxVerticalRatio: maxVerticalRatio,
    );
  }

  void removeChildren(ffi.Pointer<bindings.TCOD_bsp_t> nativeBsp) {
    links[nativeBsp.address] = (
      left: null,
      right: null,
      parent: links[nativeBsp.address]?.parent,
    );
  }

  void dispose() {
    for (final node in nodes.values) {
      pkg_ffi.calloc.free(node);
    }
    nodes.clear();
    links.clear();
  }

  ffi.Pointer<bindings.TCOD_bsp_t> _allocate({
    required int x,
    required int y,
    required int width,
    required int height,
    required int level,
  }) {
    final node = pkg_ffi.calloc<bindings.TCOD_bsp_t>();
    node.ref.x = x;
    node.ref.y = y;
    node.ref.w = width;
    node.ref.h = height;
    node.ref.level = level;
    nodes[node.address] = node;
    links[node.address] = (left: null, right: null, parent: null);
    return node;
  }

  ffi.Pointer<bindings.TCOD_bsp_t> _linked(
    int address,
    int? Function(({int? left, int? right, int? parent}) link) select,
  ) {
    final linkedAddress = select(
      links[address] ?? (left: null, right: null, parent: null),
    );
    if (linkedAddress == null) {
      return ffi.nullptr;
    }
    return nodes[linkedAddress] ?? ffi.nullptr;
  }
}
