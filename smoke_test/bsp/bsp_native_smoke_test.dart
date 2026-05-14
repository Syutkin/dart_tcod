import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _seed = 0xB5B;

void main() {
  group(
    'native BSP smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('creates a sized BSP and queries containment', () {
        _configureNativeRuntime();

        final bsp = TcodBsp.create(x: 2, y: 3, width: 30, height: 20);
        addTearDown(bsp.dispose);

        expect((bsp.x, bsp.y, bsp.width, bsp.height), (2, 3, 30, 20));
        expect(bsp.level, 0);
        expect(bsp.isLeaf, isTrue);
        expect(bsp.contains(2, 3), isTrue);
        expect(bsp.contains(31, 22), isTrue);
        expect(bsp.contains(32, 22), isFalse);
        expect(bsp.findNode(10, 10), same(bsp));
        expect(bsp.findNode(100, 100), isNull);
      });

      test('splitOnce exposes borrowed children and parent links', () {
        _configureNativeRuntime();

        final bsp = TcodBsp.create(x: 0, y: 0, width: 30, height: 20);
        addTearDown(bsp.dispose);

        bsp.splitOnce(horizontal: false, position: 12);

        final left = bsp.left!;
        final right = bsp.right!;
        expect(bsp.isLeaf, isFalse);
        expect(bsp.children, hasLength(2));
        expect(_rect(left), '0,0,12,20');
        expect(_rect(right), '12,0,18,20');
        expect(left.parent, same(bsp));
        expect(right.parent, same(bsp));
        expect(left.contains(11, 5), isTrue);
        expect(left.contains(12, 5), isFalse);
        expect(right.contains(12, 5), isTrue);
        expect(bsp.findNode(11, 5)?.width, left.width);
        expect(bsp.findNode(12, 5)?.width, right.width);
      });

      test('manual tree traversal order is stable', () {
        _configureNativeRuntime();

        final bsp = TcodBsp.create(x: 0, y: 0, width: 30, height: 20);
        addTearDown(bsp.dispose);

        bsp.splitOnce(horizontal: false, position: 12);
        bsp.left!.splitOnce(horizontal: true, position: 8);

        expect(_rects(bsp.preOrder()), <String>[
          '0,0,30,20',
          '0,0,12,20',
          '0,0,12,8',
          '0,8,12,12',
          '12,0,18,20',
        ]);
        expect(_rects(bsp.inOrder()), <String>[
          '0,0,12,8',
          '0,0,12,20',
          '0,8,12,12',
          '0,0,30,20',
          '12,0,18,20',
        ]);
        expect(_rects(bsp.postOrder()), <String>[
          '0,0,12,8',
          '0,8,12,12',
          '0,0,12,20',
          '12,0,18,20',
          '0,0,30,20',
        ]);
        expect(_rects(bsp.levelOrder()), <String>[
          '0,0,30,20',
          '0,0,12,20',
          '12,0,18,20',
          '0,0,12,8',
          '0,8,12,12',
        ]);
        expect(_rects(bsp.invertedLevelOrder()), <String>[
          '0,0,12,8',
          '0,8,12,12',
          '0,0,12,20',
          '12,0,18,20',
          '0,0,30,20',
        ]);
      });

      test('splitRecursive is deterministic for a fixed native RNG seed', () {
        _configureNativeRuntime();

        final firstRandom = TcodRandom.create(seed: _seed);
        final secondRandom = TcodRandom.create(seed: _seed);
        final firstBsp = TcodBsp.create(x: 0, y: 0, width: 40, height: 30);
        final secondBsp = TcodBsp.create(x: 0, y: 0, width: 40, height: 30);
        addTearDown(firstRandom.dispose);
        addTearDown(secondRandom.dispose);
        addTearDown(firstBsp.dispose);
        addTearDown(secondBsp.dispose);

        firstBsp.splitRecursive(
          depth: 3,
          minWidth: 6,
          minHeight: 5,
          maxHorizontalRatio: 1.5,
          maxVerticalRatio: 1.5,
          random: firstRandom,
        );
        secondBsp.splitRecursive(
          depth: 3,
          minWidth: 6,
          minHeight: 5,
          maxHorizontalRatio: 1.5,
          maxVerticalRatio: 1.5,
          random: secondRandom,
        );

        final firstLeaves = _leafRects(firstBsp);
        expect(firstLeaves, isNotEmpty);
        expect(_leafRects(secondBsp), firstLeaves);
      });

      test('resize and removeChildren mutate the native tree', () {
        _configureNativeRuntime();

        final bsp = TcodBsp.create(x: 0, y: 0, width: 20, height: 12);
        addTearDown(bsp.dispose);

        bsp.resize(x: 1, y: 2, width: 24, height: 14);
        expect((bsp.x, bsp.y, bsp.width, bsp.height), (1, 2, 24, 14));

        bsp.splitOnce(horizontal: true, position: 8);
        expect(bsp.isLeaf, isFalse);

        bsp.removeChildren();
        expect(bsp.isLeaf, isTrue);
        expect(bsp.children, isEmpty);
        expect(bsp.left, isNull);
        expect(bsp.right, isNull);
      });
    },
  );
}

void _configureNativeRuntime() {
  final environment = resolveSmokeEnvironment();
  final dynamicLibrary = ffi.DynamicLibrary.open(
    environment.host.packagedLibraryPath,
  );

  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(dynamicLibrary),
  );
}

List<String> _leafRects(TcodBsp bsp) {
  return _rects(bsp.preOrder().where((node) => node.isLeaf));
}

List<String> _rects(Iterable<TcodBsp> nodes) {
  return <String>[for (final node in nodes) _rect(node)];
}

String _rect(TcodBsp node) {
  return '${node.x},${node.y},${node.width},${node.height}';
}
