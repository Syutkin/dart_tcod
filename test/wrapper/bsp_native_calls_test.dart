import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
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
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
final List<ffi.Pointer<bindings.TCOD_bsp_t>> _allocatedNodes =
    <ffi.Pointer<bindings.TCOD_bsp_t>>[];
ffi.Pointer<bindings.TCOD_bsp_t> _createdBspPointer = ffi.nullptr;
({int x, int y, int width, int height})? _capturedCreateArgs;
int? _deletedAddress;
int? _capturedNodeAddress;
({int address, int x, int y})? _capturedContainsArgs;
({int address, int x, int y, int width, int height})? _capturedResizeArgs;
({int address, bool horizontal, int position})? _capturedSplitOnceArgs;
({
  int address,
  int randomAddress,
  int depth,
  int minWidth,
  int minHeight,
  double maxHorizontalRatio,
  double maxVerticalRatio,
})?
_capturedSplitRecursiveArgs;
String? _nextBspErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodBspNativeCalls', () {
    test('createBsp routes to TCOD_bsp_new_with_size', () {
      _createdBspPointer = _allocateNode();
      final calls = TcodBspNativeCalls(_fakeBindings);

      final bsp = calls.createBsp(x: 1, y: 2, width: 30, height: 20);

      expect(bsp.address, _createdBspPointer.address);
      expect(_capturedCreateArgs, (x: 1, y: 2, width: 30, height: 20));
    });

    test('deleteBsp routes to TCOD_bsp_delete', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode();

      calls.deleteBsp(node);

      expect(_deletedAddress, node.address);
    });

    test('node queries route to native calls', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode();

      expect(calls.left(node).address, 0xB01);
      expect(calls.right(node).address, 0xB02);
      expect(calls.parent(node).address, 0xB03);
      expect(calls.isLeaf(node), isFalse);

      expect(_capturedNodeAddress, node.address);
    });

    test('contains and findNode route coordinates', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode();

      expect(calls.contains(node, 4, 5), isTrue);
      expect(calls.findNode(node, 4, 5).address, 0xB04);

      expect(_capturedContainsArgs, (address: node.address, x: 4, y: 5));
    });

    test('resize split and remove route to native calls', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode(x: 0, y: 0, width: 10, height: 8);

      calls.resize(node, x: 1, y: 2, width: 12, height: 9);
      calls.splitOnce(node, horizontal: false, position: 4);
      calls.removeChildren(node);

      expect(_capturedResizeArgs, (
        address: node.address,
        x: 1,
        y: 2,
        width: 12,
        height: 9,
      ));
      expect(_capturedSplitOnceArgs, (
        address: node.address,
        horizontal: false,
        position: 4,
      ));
      expect(_capturedNodeAddress, node.address);
    });

    test('splitRecursive forwards optional randomizer pointer', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode();
      final random = ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA77);

      calls.splitRecursive(
        node,
        random,
        depth: 3,
        minWidth: 4,
        minHeight: 5,
        maxHorizontalRatio: 1.5,
        maxVerticalRatio: 1.75,
      );

      expect(_capturedSplitRecursiveArgs, (
        address: node.address,
        randomAddress: 0xA77,
        depth: 3,
        minWidth: 4,
        minHeight: 5,
        maxHorizontalRatio: 1.5,
        maxVerticalRatio: 1.75,
      ));
    });

    test('createBsp converts null allocation into TcodNativeException', () {
      _nextBspErrorMessage = 'Could not allocate BSP.';
      final calls = TcodBspNativeCalls(_fakeBindings);

      expect(
        () => calls.createBsp(x: 0, y: 0, width: 1, height: 1),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_bsp_new_with_size',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not allocate BSP.',
              ),
        ),
      );
    });

    test('rejects invalid pointer and parameter values before FFI calls', () {
      final calls = TcodBspNativeCalls(_fakeBindings);
      final node = _allocateNode(x: 0, y: 0, width: 10, height: 8);

      expect(
        () => calls.deleteBsp(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.createBsp(x: 0, y: 0, width: 0, height: 1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => calls.splitOnce(node, horizontal: true, position: 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'position'),
        ),
      );
      expect(
        () => calls.splitRecursive(
          node,
          ffi.nullptr,
          depth: 0,
          minWidth: 1,
          minHeight: 1,
          maxHorizontalRatio: 0,
          maxVerticalRatio: 1,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'maxHorizontalRatio',
          ),
        ),
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_bsp_new_with_size' => ffi.Pointer.fromFunction<_BspNewWithSizeNative>(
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
    'TCOD_bsp_split_once' => ffi.Pointer.fromFunction<_BspSplitOnceNative>(
      _fakeBspSplitOnce,
    ).cast<T>(),
    'TCOD_bsp_split_recursive' =>
      ffi.Pointer.fromFunction<_BspSplitRecursiveNative>(
        _fakeBspSplitRecursive,
      ).cast<T>(),
    'TCOD_bsp_remove_sons' => ffi.Pointer.fromFunction<_BspRemoveSonsNative>(
      _fakeBspRemoveSons,
    ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspNewWithSize(
  int x,
  int y,
  int width,
  int height,
) {
  _capturedCreateArgs = (x: x, y: y, width: width, height: height);
  if (_nextBspErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdBspPointer;
}

void _fakeBspDelete(ffi.Pointer<bindings.TCOD_bsp_t> node) {
  _deletedAddress = node.address;
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspLeft(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  _capturedNodeAddress = node.address;
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB01);
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspRight(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  _capturedNodeAddress = node.address;
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB02);
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspFather(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
) {
  _capturedNodeAddress = node.address;
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB03);
}

bool _fakeBspIsLeaf(ffi.Pointer<bindings.TCOD_bsp_t> node) {
  _capturedNodeAddress = node.address;
  return false;
}

bool _fakeBspContains(ffi.Pointer<bindings.TCOD_bsp_t> node, int x, int y) {
  _capturedContainsArgs = (address: node.address, x: x, y: y);
  return true;
}

ffi.Pointer<bindings.TCOD_bsp_t> _fakeBspFindNode(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  int x,
  int y,
) {
  _capturedContainsArgs = (address: node.address, x: x, y: y);
  return ffi.Pointer<bindings.TCOD_bsp_t>.fromAddress(0xB04);
}

void _fakeBspResize(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  int x,
  int y,
  int width,
  int height,
) {
  _capturedResizeArgs = (
    address: node.address,
    x: x,
    y: y,
    width: width,
    height: height,
  );
}

void _fakeBspSplitOnce(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  bool horizontal,
  int position,
) {
  _capturedSplitOnceArgs = (
    address: node.address,
    horizontal: horizontal,
    position: position,
  );
}

void _fakeBspSplitRecursive(
  ffi.Pointer<bindings.TCOD_bsp_t> node,
  ffi.Pointer<bindings.TCOD_Random> randomizer,
  int depth,
  int minWidth,
  int minHeight,
  double maxHorizontalRatio,
  double maxVerticalRatio,
) {
  _capturedSplitRecursiveArgs = (
    address: node.address,
    randomAddress: randomizer.address,
    depth: depth,
    minWidth: minWidth,
    minHeight: minHeight,
    maxHorizontalRatio: maxHorizontalRatio,
    maxVerticalRatio: maxVerticalRatio,
  );
}

void _fakeBspRemoveSons(ffi.Pointer<bindings.TCOD_bsp_t> node) {
  _capturedNodeAddress = node.address;
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
}

ffi.Pointer<bindings.TCOD_bsp_t> _allocateNode({
  int x = 0,
  int y = 0,
  int width = 10,
  int height = 10,
}) {
  final node = pkg_ffi.calloc<bindings.TCOD_bsp_t>();
  node.ref.x = x;
  node.ref.y = y;
  node.ref.w = width;
  node.ref.h = height;
  _allocatedNodes.add(node);
  return node;
}

void _setFakeErrorMessage(String message) {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
  }
  _fakeErrorPointer = message
      .toNativeUtf8(allocator: pkg_ffi.calloc)
      .cast<ffi.Char>();
}

void _resetFakeState() {
  for (final node in _allocatedNodes) {
    pkg_ffi.calloc.free(node);
  }
  _allocatedNodes.clear();
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }
  _createdBspPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedAddress = null;
  _capturedNodeAddress = null;
  _capturedContainsArgs = null;
  _capturedResizeArgs = null;
  _capturedSplitOnceArgs = null;
  _capturedSplitRecursiveArgs = null;
  _nextBspErrorMessage = null;
}
