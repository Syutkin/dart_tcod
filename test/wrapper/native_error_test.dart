import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
String _fakeErrorMessage = '';

void main() {
  setUp(_resetFakeErrorState);
  tearDown(_resetFakeErrorState);

  group('native error helpers', () {
    test(
      'requireSuccess throws TcodNativeException with extracted metadata',
      () {
        _setFakeErrorMessage('Bad arguments.');

        expect(
          () => requireSuccess(
            _fakeBindings,
            bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT,
            operation: 'create context',
            nativeSymbol: 'TCOD_context_new',
          ),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.operation,
                  'operation',
                  'create context',
                )
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_context_new',
                )
                .having((error) => error.errorCode, 'errorCode', -2)
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Bad arguments.',
                ),
          ),
        );
      },
    );

    test('requireSuccess allows warning results', () {
      _setFakeErrorMessage('warning should not throw');

      final result = requireSuccess(
        _fakeBindings,
        bindings.TCOD_Error.TCOD_E_WARN,
        operation: 'present console',
        nativeSymbol: 'TCOD_context_present',
      );

      expect(result, bindings.TCOD_Error.TCOD_E_WARN);
    });

    test('requireSuccess treats requires-attention as a wrapper failure', () {
      _setFakeErrorMessage('Additional CLI attention is required.');

      expect(
        () => requireSuccess(
          _fakeBindings,
          bindings.TCOD_Error.TCOD_E_REQUIRES_ATTENTION,
          operation: 'create context',
          nativeSymbol: 'TCOD_context_new',
        ),
        throwsA(
          isA<TcodNativeException>()
              .having((error) => error.errorCode, 'errorCode', -4)
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Additional CLI attention is required.',
              ),
        ),
      );
    });

    test(
      'callAndRequireSuccess clears stale error text before the checked call',
      () {
        _setFakeErrorMessage('stale');

        expect(
          () => callAndRequireSuccess(
            _fakeBindings,
            () {
              expect(_fakeErrorMessage, isEmpty);
              _setFakeErrorMessage('fresh');
              return bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT;
            },
            operation: 'present console',
            nativeSymbol: 'TCOD_context_present',
          ),
          throwsA(
            isA<TcodNativeException>().having(
              (error) => error.nativeMessage,
              'nativeMessage',
              'fresh',
            ),
          ),
        );
      },
    );

    test(
      'requirePointer throws TcodNativeException with extracted message',
      () {
        _setFakeErrorMessage('Could not allocate tileset.');

        expect(
          () => requirePointer(
            _fakeBindings,
            ffi.nullptr.cast<bindings.TCOD_Tileset>(),
            operation: 'load tileset',
            nativeSymbol: 'TCOD_tileset_load',
          ),
          throwsA(
            isA<TcodNativeException>()
                .having((error) => error.operation, 'operation', 'load tileset')
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_tileset_load',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not allocate tileset.',
                ),
          ),
        );
      },
    );

    test(
      'requirePointer uses fallback message when native error text is empty',
      () {
        expect(
          () => requirePointer(
            _fakeBindings,
            ffi.nullptr.cast<bindings.TCOD_Console>(),
            operation: 'create console',
            nativeSymbol: 'TCOD_console_new',
            fallbackMessage: 'Console allocation returned NULL.',
          ),
          throwsA(
            isA<TcodNativeException>()
                .having((error) => error.nativeMessage, 'nativeMessage', isNull)
                .having(
                  (error) => error.toString(),
                  'toString',
                  contains('Console allocation returned NULL.'),
                ),
          ),
        );
      },
    );

    test('callAndRequirePointer returns a non-null pointer unchanged', () {
      final pointer = pkg_ffi.calloc<ffi.Int>()..value = 41;
      addTearDown(() => pkg_ffi.calloc.free(pointer));

      final result = callAndRequirePointer(
        _fakeBindings,
        () => pointer,
        operation: 'create integer',
        nativeSymbol: 'fake_int_new',
      );

      expect(result.address, pointer.address);
      expect(result.value, 41);
    });
  });
}

ffi.Pointer<ffi.Char> _fakeGetError() => _fakeErrorPointer;

void _fakeClearError() {
  _setFakeErrorMessage('');
}

void _setFakeErrorMessage(String message) {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
  }

  _fakeErrorMessage = message;
  _fakeErrorPointer = message
      .toNativeUtf8(allocator: pkg_ffi.calloc)
      .cast<ffi.Char>();
}

void _resetFakeErrorState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }
  _fakeErrorMessage = '';
}
