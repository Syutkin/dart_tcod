import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _MapNewNative =
    ffi.Pointer<bindings.TCOD_Map> Function(ffi.Int, ffi.Int);
typedef _MapDeleteNative = ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Map> _createdMapPointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_Map>? _deletedMap;
String? _nextMapErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodMapNativeCalls', () {
    test('createMap routes to TCOD_map_new', () {
      _createdMapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB21);
      final calls = TcodMapNativeCalls(_fakeBindings);

      final map = calls.createMap(width: 10, height: 8);

      expect(map.address, 0xB21);
      expect(_capturedCreateArgs, (width: 10, height: 8));
    });

    test('deleteMap routes to TCOD_map_delete', () {
      final calls = TcodMapNativeCalls(_fakeBindings);
      final mapPointer = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB22);

      calls.deleteMap(mapPointer);

      expect(_deletedMap?.address, 0xB22);
    });

    test('createMap converts null creation into TcodNativeException', () {
      _nextMapErrorMessage = 'Could not allocate map.';
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.createMap(width: 10, height: 8),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_map_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not allocate map.',
              ),
        ),
      );
    });

    test('createMap rejects invalid dimensions before native FFI calls', () {
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.createMap(width: 0, height: 8),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'width'),
        ),
      );
      expect(
        () => calls.createMap(width: 10, height: -1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'height'),
        ),
      );

      expect(_capturedCreateArgs, isNull);
    });

    test('deleteMap rejects null pointers', () {
      final calls = TcodMapNativeCalls(_fakeBindings);

      expect(
        () => calls.deleteMap(ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(_deletedMap, isNull);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_map_new' => ffi.Pointer.fromFunction<_MapNewNative>(
      _fakeMapNew,
    ).cast<T>(),
    'TCOD_map_delete' => ffi.Pointer.fromFunction<_MapDeleteNative>(
      _fakeMapDelete,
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

ffi.Pointer<bindings.TCOD_Map> _fakeMapNew(int width, int height) {
  _capturedCreateArgs = (width: width, height: height);
  if (_nextMapErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdMapPointer;
}

void _fakeMapDelete(ffi.Pointer<bindings.TCOD_Map> map) {
  _deletedMap = map;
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

  _createdMapPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedMap = null;
  _nextMapErrorMessage = null;
}
