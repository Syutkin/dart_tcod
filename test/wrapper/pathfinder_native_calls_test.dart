import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _PathfinderNewNative =
    ffi.Pointer<bindings.TCOD_Pathfinder> Function(
      ffi.Int,
      ffi.Pointer<ffi.Size>,
    );
typedef _PathfinderDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Pathfinder>);
typedef _PathfinderSetPointerNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Pathfinder>,
      ffi.Pointer<ffi.Void>,
      ffi.Int,
      ffi.Pointer<ffi.Size>,
    );
typedef _PathfinderSetGraph2dPointerNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Pathfinder>,
      ffi.Pointer<ffi.Void>,
      ffi.Int,
      ffi.Pointer<ffi.Size>,
      ffi.Int,
      ffi.Int,
    );
typedef _PathfinderIntNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Pathfinder>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Pathfinder> _createdPathfinder = ffi.nullptr;
({int ndim, int shape0, int shape1})? _capturedCreateArgs;
int? _deletedPathfinderAddress;
({int address, int intType, int stride0, int stride1})? _capturedDistanceArgs;
({
  int address,
  int intType,
  int stride0,
  int stride1,
  int cardinal,
  int diagonal,
})?
_capturedGraphArgs;
({int address, int intType, int stride0, int stride1, int stride2})?
_capturedTraversalArgs;
int? _capturedRecompileAddress;
int? _capturedComputeAddress;
int? _capturedComputeStepAddress;
int _nextRecompileResult = 0;
int _nextComputeResult = 0;
int _nextComputeStepResult = 0;
String? _nextPathfinderErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodPathfinderNativeCalls', () {
    test('createPathfinder2d routes shape to TCOD_pf_new', () {
      _createdPathfinder = ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(
        0xD21,
      );
      final calls = TcodPathfinderNativeCalls(_fakeBindings);

      final pathfinder = calls.createPathfinder2d(width: 7, height: 5);

      expect(pathfinder.address, 0xD21);
      expect(_capturedCreateArgs, (ndim: 2, shape0: 5, shape1: 7));
    });

    test('deletePathfinder routes to TCOD_pf_delete', () {
      final calls = TcodPathfinderNativeCalls(_fakeBindings);
      final pathfinder = ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(
        0xD22,
      );

      calls.deletePathfinder(pathfinder);

      expect(_deletedPathfinderAddress, 0xD22);
    });

    test('set buffer methods route row-major strides and int type', () {
      final calls = TcodPathfinderNativeCalls(_fakeBindings);
      final pathfinder = ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(
        0xD23,
      );
      final buffer = ffi.Pointer<ffi.Int32>.fromAddress(0xB23);

      calls.setDistanceBuffer2d(pathfinder, buffer, width: 4);
      calls.setGraph2dBuffer(
        pathfinder,
        buffer,
        width: 4,
        cardinalCost: 2,
        diagonalCost: 3,
      );
      calls.setTraversalBuffer2d(pathfinder, buffer, width: 4);

      expect(_capturedDistanceArgs, (
        address: 0xD23,
        intType: tcodPathfinderInt32Type,
        stride0: 16,
        stride1: 4,
      ));
      expect(_capturedGraphArgs, (
        address: 0xD23,
        intType: tcodPathfinderInt32Type,
        stride0: 16,
        stride1: 4,
        cardinal: 2,
        diagonal: 3,
      ));
      expect(_capturedTraversalArgs, (
        address: 0xD23,
        intType: tcodPathfinderInt32Type,
        stride0: 32,
        stride1: 8,
        stride2: 4,
      ));
    });

    test('rebuildFrontier and compute methods reject native errors', () {
      _nextRecompileResult = -1;
      _nextPathfinderErrorMessage = 'bad frontier';
      final calls = TcodPathfinderNativeCalls(_fakeBindings);
      final pathfinder = ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(
        0xD24,
      );

      expect(
        () => calls.rebuildFrontier(pathfinder),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_pf_recompile',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'bad frontier',
              ),
        ),
      );

      _nextPathfinderErrorMessage = null;
      _nextComputeResult = -2;
      expect(
        () => calls.compute(pathfinder),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_pf_compute',
          ),
        ),
      );

      _nextComputeStepResult = -3;
      expect(
        () => calls.computeStep(pathfinder),
        throwsA(
          isA<TcodNativeException>().having(
            (error) => error.nativeSymbol,
            'nativeSymbol',
            'TCOD_pf_compute_step',
          ),
        ),
      );

      expect(_capturedRecompileAddress, 0xD24);
      expect(_capturedComputeAddress, 0xD24);
      expect(_capturedComputeStepAddress, 0xD24);
    });

    test('methods reject null pointers', () {
      final calls = TcodPathfinderNativeCalls(_fakeBindings);
      final buffer = ffi.Pointer<ffi.Int32>.fromAddress(0xB25);
      final pathfinder = ffi.Pointer<bindings.TCOD_Pathfinder>.fromAddress(
        0xD25,
      );

      expect(
        () => calls.deletePathfinder(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.setDistanceBuffer2d(ffi.nullptr, buffer, width: 4),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.setDistanceBuffer2d(pathfinder, ffi.nullptr, width: 4),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.setGraph2dBuffer(
          ffi.nullptr,
          buffer,
          width: 4,
          cardinalCost: 2,
          diagonalCost: 3,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.setTraversalBuffer2d(ffi.nullptr, buffer, width: 4),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => calls.rebuildFrontier(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
      expect(() => calls.compute(ffi.nullptr), throwsA(isA<ArgumentError>()));
      expect(
        () => calls.computeStep(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_pf_new' => ffi.Pointer.fromFunction<_PathfinderNewNative>(
      _fakePathfinderNew,
    ).cast<T>(),
    'TCOD_pf_delete' => ffi.Pointer.fromFunction<_PathfinderDeleteNative>(
      _fakePathfinderDelete,
    ).cast<T>(),
    'TCOD_pf_set_distance_pointer' =>
      ffi.Pointer.fromFunction<_PathfinderSetPointerNative>(
        _fakePathfinderSetDistancePointer,
      ).cast<T>(),
    'TCOD_pf_set_graph2d_pointer' =>
      ffi.Pointer.fromFunction<_PathfinderSetGraph2dPointerNative>(
        _fakePathfinderSetGraph2dPointer,
      ).cast<T>(),
    'TCOD_pf_set_traversal_pointer' =>
      ffi.Pointer.fromFunction<_PathfinderSetPointerNative>(
        _fakePathfinderSetTraversalPointer,
      ).cast<T>(),
    'TCOD_pf_recompile' => ffi.Pointer.fromFunction<_PathfinderIntNative>(
      _fakePathfinderRecompile,
      -1,
    ).cast<T>(),
    'TCOD_pf_compute' => ffi.Pointer.fromFunction<_PathfinderIntNative>(
      _fakePathfinderCompute,
      -1,
    ).cast<T>(),
    'TCOD_pf_compute_step' => ffi.Pointer.fromFunction<_PathfinderIntNative>(
      _fakePathfinderComputeStep,
      -1,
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

ffi.Pointer<bindings.TCOD_Pathfinder> _fakePathfinderNew(
  int ndim,
  ffi.Pointer<ffi.Size> shape,
) {
  _capturedCreateArgs = (ndim: ndim, shape0: shape[0], shape1: shape[1]);
  if (_nextPathfinderErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdPathfinder;
}

void _fakePathfinderDelete(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
  _deletedPathfinderAddress = pathfinder.address;
}

void _fakePathfinderSetDistancePointer(
  ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
  ffi.Pointer<ffi.Void> data,
  int intType,
  ffi.Pointer<ffi.Size> strides,
) {
  _capturedDistanceArgs = (
    address: pathfinder.address,
    intType: intType,
    stride0: strides[0],
    stride1: strides[1],
  );
}

void _fakePathfinderSetGraph2dPointer(
  ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
  ffi.Pointer<ffi.Void> data,
  int intType,
  ffi.Pointer<ffi.Size> strides,
  int cardinal,
  int diagonal,
) {
  _capturedGraphArgs = (
    address: pathfinder.address,
    intType: intType,
    stride0: strides[0],
    stride1: strides[1],
    cardinal: cardinal,
    diagonal: diagonal,
  );
}

void _fakePathfinderSetTraversalPointer(
  ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
  ffi.Pointer<ffi.Void> data,
  int intType,
  ffi.Pointer<ffi.Size> strides,
) {
  _capturedTraversalArgs = (
    address: pathfinder.address,
    intType: intType,
    stride0: strides[0],
    stride1: strides[1],
    stride2: strides[2],
  );
}

int _fakePathfinderRecompile(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
  _capturedRecompileAddress = pathfinder.address;
  if (_nextPathfinderErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _nextRecompileResult;
}

int _fakePathfinderCompute(ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder) {
  _capturedComputeAddress = pathfinder.address;
  return _nextComputeResult;
}

int _fakePathfinderComputeStep(
  ffi.Pointer<bindings.TCOD_Pathfinder> pathfinder,
) {
  _capturedComputeStepAddress = pathfinder.address;
  return _nextComputeStepResult;
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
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
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }

  _createdPathfinder = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedPathfinderAddress = null;
  _capturedDistanceArgs = null;
  _capturedGraphArgs = null;
  _capturedTraversalArgs = null;
  _capturedRecompileAddress = null;
  _capturedComputeAddress = null;
  _capturedComputeStepAddress = null;
  _nextRecompileResult = 0;
  _nextComputeResult = 0;
  _nextComputeStepResult = 0;
  _nextPathfinderErrorMessage = null;
}
