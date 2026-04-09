import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _RandomNewNative =
    ffi.Pointer<bindings.TCOD_Random> Function(ffi.UnsignedInt);
typedef _RandomNewFromSeedNative =
    ffi.Pointer<bindings.TCOD_Random> Function(ffi.UnsignedInt, ffi.Uint32);
typedef _RandomDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Random>);
typedef _RandomSetDistributionNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Random>, ffi.UnsignedInt);
typedef _RandomGetIntNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Random>, ffi.Int, ffi.Int);
typedef _RandomGetDoubleNative =
    ffi.Double Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Double,
      ffi.Double,
    );
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Random> _createdRandomPointer = ffi.nullptr;
({int algorithm, int? seed})? _capturedCreateArgs;
({int address, int distribution})? _capturedDistributionArgs;
ffi.Pointer<bindings.TCOD_Random>? _deletedRandom;
({int address, int min, int max})? _capturedGetIntArgs;
({int address, double min, double max})? _capturedGetDoubleArgs;
int _nextIntResult = 0;
double _nextDoubleResult = 0;
String? _nextRandomErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodRandomNativeCalls', () {
    test('createRandom without seed routes to TCOD_random_new', () {
      _createdRandomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD01,
      );
      final calls = TcodRandomNativeCalls(_fakeBindings);

      final random = calls.createRandom(
        algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_MT,
      );

      expect(random.address, 0xD01);
      expect(_capturedCreateArgs, (algorithm: 0, seed: null));
    });

    test('createRandom with seed routes to TCOD_random_new_from_seed', () {
      _createdRandomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD02,
      );
      final calls = TcodRandomNativeCalls(_fakeBindings);

      final random = calls.createRandom(
        algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_CMWC,
        seed: 12345,
      );

      expect(random.address, 0xD02);
      expect(_capturedCreateArgs, (algorithm: 1, seed: 12345));
    });

    test('setDistribution routes to TCOD_random_set_distribution', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD03,
      );

      calls.setDistribution(
        randomPointer,
        bindings.TCOD_distribution_t.TCOD_DISTRIBUTION_GAUSSIAN_RANGE,
      );

      expect(_capturedDistributionArgs, (address: 0xD03, distribution: 2));
    });

    test('deleteRandom routes to TCOD_random_delete', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD04,
      );

      calls.deleteRandom(randomPointer);

      expect(_deletedRandom?.address, 0xD04);
    });

    test('getInt routes to TCOD_random_get_int', () {
      _nextIntResult = 11;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD05,
      );

      final value = calls.getInt(randomPointer, -3, 7);

      expect(value, 11);
      expect(_capturedGetIntArgs, (address: 0xD05, min: -3, max: 7));
    });

    test('getDouble routes to TCOD_random_get_double', () {
      _nextDoubleResult = 2.75;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD06,
      );

      final value = calls.getDouble(randomPointer, -1.5, 8.25);

      expect(value, 2.75);
      expect(_capturedGetDoubleArgs, (address: 0xD06, min: -1.5, max: 8.25));
    });

    test('getInt accepts equal bounds and forwards them unchanged', () {
      _nextIntResult = 4;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD07,
      );

      final value = calls.getInt(randomPointer, 4, 4);

      expect(value, 4);
      expect(_capturedGetIntArgs, (address: 0xD07, min: 4, max: 4));
    });

    test('getDouble accepts equal bounds and forwards them unchanged', () {
      _nextDoubleResult = 1.5;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD08,
      );

      final value = calls.getDouble(randomPointer, 1.5, 1.5);

      expect(value, 1.5);
      expect(_capturedGetDoubleArgs, (address: 0xD08, min: 1.5, max: 1.5));
    });

    test(
      'createRandom converts null unseeded creation into TcodNativeException',
      () {
        _nextRandomErrorMessage = 'Could not allocate RNG.';
        final calls = TcodRandomNativeCalls(_fakeBindings);

        expect(
          () => calls.createRandom(
            algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_MT,
          ),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_random_new',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not allocate RNG.',
                ),
          ),
        );
      },
    );

    test(
      'createRandom converts null seeded creation into TcodNativeException',
      () {
        _nextRandomErrorMessage = 'Could not allocate seeded RNG.';
        final calls = TcodRandomNativeCalls(_fakeBindings);

        expect(
          () => calls.createRandom(
            algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_MT,
            seed: 99,
          ),
          throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'nativeSymbol',
                  'TCOD_random_new_from_seed',
                )
                .having(
                  (error) => error.nativeMessage,
                  'nativeMessage',
                  'Could not allocate seeded RNG.',
                ),
          ),
        );
      },
    );

    test('createRandom rejects invalid seeds before native FFI calls', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);

      expect(
        () => calls.createRandom(
          algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_MT,
          seed: -1,
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'seed'),
        ),
      );
      expect(
        () => calls.createRandom(
          algorithm: bindings.TCOD_random_algo_t.TCOD_RNG_MT,
          seed: 0x100000000,
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'seed'),
        ),
      );

      expect(_capturedCreateArgs, isNull);
    });

    test('getInt rejects null pointers', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);

      expect(
        () => calls.getInt(ffi.nullptr, 1, 2),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(_capturedGetIntArgs, isNull);
    });

    test('getDouble rejects null pointers', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);

      expect(
        () => calls.getDouble(ffi.nullptr, 1, 2),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(_capturedGetDoubleArgs, isNull);
    });

    test('getInt rejects min greater than max before FFI calls', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD09,
      );

      expect(
        () => calls.getInt(randomPointer, 9, 8),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'max')
              .having(
                (error) => error.message,
                'message',
                'must be greater than or equal to min',
              ),
        ),
      );
      expect(_capturedGetIntArgs, isNull);
    });

    test('getDouble rejects min greater than max before FFI calls', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD0A,
      );

      expect(
        () => calls.getDouble(randomPointer, 9, 8),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'max')
              .having(
                (error) => error.message,
                'message',
                'must be greater than or equal to min',
              ),
        ),
      );
      expect(_capturedGetDoubleArgs, isNull);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_random_new' => ffi.Pointer.fromFunction<_RandomNewNative>(
      _fakeRandomNew,
    ).cast<T>(),
    'TCOD_random_new_from_seed' =>
      ffi.Pointer.fromFunction<_RandomNewFromSeedNative>(
        _fakeRandomNewFromSeed,
      ).cast<T>(),
    'TCOD_random_delete' => ffi.Pointer.fromFunction<_RandomDeleteNative>(
      _fakeRandomDelete,
    ).cast<T>(),
    'TCOD_random_set_distribution' =>
      ffi.Pointer.fromFunction<_RandomSetDistributionNative>(
        _fakeRandomSetDistribution,
      ).cast<T>(),
    'TCOD_random_get_int' => ffi.Pointer.fromFunction<_RandomGetIntNative>(
      _fakeRandomGetInt,
      0,
    ).cast<T>(),
    'TCOD_random_get_double' =>
      ffi.Pointer.fromFunction<_RandomGetDoubleNative>(
        _fakeRandomGetDouble,
        0.0,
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

ffi.Pointer<bindings.TCOD_Random> _fakeRandomNew(int algorithm) {
  _capturedCreateArgs = (algorithm: algorithm, seed: null);
  if (_nextRandomErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdRandomPointer;
}

ffi.Pointer<bindings.TCOD_Random> _fakeRandomNewFromSeed(
  int algorithm,
  int seed,
) {
  _capturedCreateArgs = (algorithm: algorithm, seed: seed);
  if (_nextRandomErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _createdRandomPointer;
}

void _fakeRandomDelete(ffi.Pointer<bindings.TCOD_Random> random) {
  _deletedRandom = random;
}

void _fakeRandomSetDistribution(
  ffi.Pointer<bindings.TCOD_Random> random,
  int distribution,
) {
  _capturedDistributionArgs = (
    address: random.address,
    distribution: distribution,
  );
}

int _fakeRandomGetInt(
  ffi.Pointer<bindings.TCOD_Random> random,
  int min,
  int max,
) {
  _capturedGetIntArgs = (address: random.address, min: min, max: max);
  return _nextIntResult;
}

double _fakeRandomGetDouble(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
) {
  _capturedGetDoubleArgs = (address: random.address, min: min, max: max);
  return _nextDoubleResult;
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

  _createdRandomPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _capturedDistributionArgs = null;
  _deletedRandom = null;
  _capturedGetIntArgs = null;
  _capturedGetDoubleArgs = null;
  _nextIntResult = 0;
  _nextDoubleResult = 0;
  _nextRandomErrorMessage = null;
}
