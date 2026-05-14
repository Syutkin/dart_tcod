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
typedef _RandomSaveNative =
    ffi.Pointer<bindings.TCOD_Random> Function(
      ffi.Pointer<bindings.TCOD_Random>,
    );
typedef _RandomRestoreNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Pointer<bindings.TCOD_Random>,
    );
typedef _RandomSetDistributionNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Random>, ffi.UnsignedInt);
typedef _RandomGetIntNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Random>, ffi.Int, ffi.Int);
typedef _RandomGetFloatNative =
    ffi.Float Function(ffi.Pointer<bindings.TCOD_Random>, ffi.Float, ffi.Float);
typedef _RandomGetDoubleNative =
    ffi.Double Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Double,
      ffi.Double,
    );
typedef _RandomGetIntMeanNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _RandomGetFloatMeanNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _RandomGetDoubleMeanNative =
    ffi.Double Function(
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Double,
      ffi.Double,
      ffi.Double,
    );
typedef _RandomDiceNewNative =
    bindings.TCOD_dice_t Function(ffi.Pointer<ffi.Char>);
typedef _RandomDiceRollNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Random>, bindings.TCOD_dice_t);
typedef _RandomDiceRollStringNative =
    ffi.Int Function(ffi.Pointer<bindings.TCOD_Random>, ffi.Pointer<ffi.Char>);
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
final List<ffi.Pointer<bindings.TCOD_dice_t>> _fakeDicePointers =
    <ffi.Pointer<bindings.TCOD_dice_t>>[];
ffi.Pointer<bindings.TCOD_Random> _createdRandomPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_Random> _savedRandomPointer = ffi.nullptr;
({int algorithm, int? seed})? _capturedCreateArgs;
({int address, int distribution})? _capturedDistributionArgs;
ffi.Pointer<bindings.TCOD_Random>? _deletedRandom;
({int randomAddress, int stateAddress})? _capturedRestoreArgs;
({int address, int min, int max})? _capturedGetIntArgs;
({int address, double min, double max})? _capturedGetFloatArgs;
({int address, double min, double max})? _capturedGetDoubleArgs;
({int address, int min, int max, int mean})? _capturedGetIntMeanArgs;
({int address, double min, double max, double mean})? _capturedGetFloatMeanArgs;
({int address, double min, double max, double mean})?
_capturedGetDoubleMeanArgs;
String? _capturedDiceExpression;
({int address, int rolls, int faces, double multiplier, double addSub})?
_capturedRollDiceArgs;
({int address, String expression})? _capturedRollDiceStringArgs;
int _nextIntResult = 0;
double _nextFloatResult = 0;
double _nextDoubleResult = 0;
int _nextIntMeanResult = 0;
double _nextFloatMeanResult = 0;
double _nextDoubleMeanResult = 0;
int _nextDiceRollResult = 0;
int _nextDiceRollStringResult = 0;
({int rolls, int faces, double multiplier, double addSub}) _nextDice = (
  rolls: 1,
  faces: 6,
  multiplier: 1,
  addSub: 0,
);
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

    test('saveRandom routes to TCOD_random_save', () {
      _savedRandomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD041,
      );
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD042,
      );

      final state = calls.saveRandom(randomPointer);

      expect(state.address, 0xD041);
      expect(_capturedGetIntArgs, isNull);
    });

    test('restoreRandom routes to TCOD_random_restore', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD043,
      );
      final statePointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD044,
      );

      calls.restoreRandom(randomPointer, statePointer);

      expect(_capturedRestoreArgs, (
        randomAddress: 0xD043,
        stateAddress: 0xD044,
      ));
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

    test('getFloat routes to TCOD_random_get_float', () {
      _nextFloatResult = 1.25;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD061,
      );

      final value = calls.getFloat(randomPointer, -2.5, 4.5);

      expect(value, closeTo(1.25, 0.000001));
      expect(_capturedGetFloatArgs, (address: 0xD061, min: -2.5, max: 4.5));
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

    test('mean sampling methods route to native calls', () {
      _nextIntMeanResult = 7;
      _nextFloatMeanResult = 2.5;
      _nextDoubleMeanResult = 3.75;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD062,
      );

      expect(calls.getIntMean(randomPointer, 1, 9, 4), 7);
      expect(
        calls.getFloatMean(randomPointer, -1, 5, 2),
        closeTo(2.5, 0.000001),
      );
      expect(calls.getDoubleMean(randomPointer, -2, 6, 3), 3.75);
      expect(_capturedGetIntMeanArgs, (
        address: 0xD062,
        min: 1,
        max: 9,
        mean: 4,
      ));
      expect(_capturedGetFloatMeanArgs, (
        address: 0xD062,
        min: -1.0,
        max: 5.0,
        mean: 2.0,
      ));
      expect(_capturedGetDoubleMeanArgs, (
        address: 0xD062,
        min: -2.0,
        max: 6.0,
        mean: 3.0,
      ));
    });

    test('dice helpers route strings and dice structs to native calls', () {
      _nextDice = (rolls: 2, faces: 8, multiplier: 1.5, addSub: 1);
      _nextDiceRollResult = 12;
      _nextDiceRollStringResult = 9;
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD063,
      );

      final dice = calls.createDice('2d8+1');
      final rolled = calls.rollDice(
        randomPointer,
        rolls: dice.nb_rolls,
        faces: dice.nb_faces,
        multiplier: dice.multiplier,
        addSub: dice.addsub,
      );
      final rolledString = calls.rollDiceString(randomPointer, '3d4');

      expect(dice.nb_rolls, 2);
      expect(dice.nb_faces, 8);
      expect(dice.multiplier, closeTo(1.5, 0.000001));
      expect(dice.addsub, closeTo(1, 0.000001));
      expect(rolled, 12);
      expect(rolledString, 9);
      expect(_capturedDiceExpression, '2d8+1');
      expect(_capturedRollDiceArgs, (
        address: 0xD063,
        rolls: 2,
        faces: 8,
        multiplier: 1.5,
        addSub: 1.0,
      ));
      expect(_capturedRollDiceStringArgs, (address: 0xD063, expression: '3d4'));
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

    test('saveRandom converts null state into TcodNativeException', () {
      _nextRandomErrorMessage = 'Could not save RNG.';
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD064,
      );

      expect(
        () => calls.saveRandom(randomPointer),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_random_save',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'Could not save RNG.',
              ),
        ),
      );
    });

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

    test('restoreRandom rejects null pointers', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final statePointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xD0B);

      expect(
        () => calls.restoreRandom(ffi.nullptr, statePointer),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(
        () => calls.restoreRandom(statePointer, ffi.nullptr),
        throwsA(
          isA<ArgumentError>().having((error) => error.name, 'name', 'pointer'),
        ),
      );
      expect(_capturedRestoreArgs, isNull);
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

    test('mean methods reject mean outside range before FFI calls', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD0C,
      );

      expect(
        () => calls.getIntMean(randomPointer, 1, 2, 3),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'mean'),
        ),
      );
      expect(_capturedGetIntMeanArgs, isNull);
    });

    test('dice helpers reject empty expressions before FFI calls', () {
      final calls = TcodRandomNativeCalls(_fakeBindings);
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xD0D,
      );

      expect(
        () => calls.createDice('   '),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'expression',
          ),
        ),
      );
      expect(
        () => calls.rollDiceString(randomPointer, ''),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'expression',
          ),
        ),
      );
      expect(_capturedDiceExpression, isNull);
      expect(_capturedRollDiceStringArgs, isNull);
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
    'TCOD_random_save' => ffi.Pointer.fromFunction<_RandomSaveNative>(
      _fakeRandomSave,
    ).cast<T>(),
    'TCOD_random_restore' => ffi.Pointer.fromFunction<_RandomRestoreNative>(
      _fakeRandomRestore,
    ).cast<T>(),
    'TCOD_random_set_distribution' =>
      ffi.Pointer.fromFunction<_RandomSetDistributionNative>(
        _fakeRandomSetDistribution,
      ).cast<T>(),
    'TCOD_random_get_int' => ffi.Pointer.fromFunction<_RandomGetIntNative>(
      _fakeRandomGetInt,
      0,
    ).cast<T>(),
    'TCOD_random_get_float' => ffi.Pointer.fromFunction<_RandomGetFloatNative>(
      _fakeRandomGetFloat,
      0.0,
    ).cast<T>(),
    'TCOD_random_get_double' =>
      ffi.Pointer.fromFunction<_RandomGetDoubleNative>(
        _fakeRandomGetDouble,
        0.0,
      ).cast<T>(),
    'TCOD_random_get_int_mean' =>
      ffi.Pointer.fromFunction<_RandomGetIntMeanNative>(
        _fakeRandomGetIntMean,
        0,
      ).cast<T>(),
    'TCOD_random_get_float_mean' =>
      ffi.Pointer.fromFunction<_RandomGetFloatMeanNative>(
        _fakeRandomGetFloatMean,
        0.0,
      ).cast<T>(),
    'TCOD_random_get_double_mean' =>
      ffi.Pointer.fromFunction<_RandomGetDoubleMeanNative>(
        _fakeRandomGetDoubleMean,
        0.0,
      ).cast<T>(),
    'TCOD_random_dice_new' => ffi.Pointer.fromFunction<_RandomDiceNewNative>(
      _fakeRandomDiceNew,
    ).cast<T>(),
    'TCOD_random_dice_roll' => ffi.Pointer.fromFunction<_RandomDiceRollNative>(
      _fakeRandomDiceRoll,
      0,
    ).cast<T>(),
    'TCOD_random_dice_roll_s' =>
      ffi.Pointer.fromFunction<_RandomDiceRollStringNative>(
        _fakeRandomDiceRollString,
        0,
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

ffi.Pointer<bindings.TCOD_Random> _fakeRandomSave(
  ffi.Pointer<bindings.TCOD_Random> random,
) {
  if (_nextRandomErrorMessage case final String message) {
    _setFakeErrorMessage(message);
  }
  return _savedRandomPointer;
}

void _fakeRandomRestore(
  ffi.Pointer<bindings.TCOD_Random> random,
  ffi.Pointer<bindings.TCOD_Random> state,
) {
  _capturedRestoreArgs = (
    randomAddress: random.address,
    stateAddress: state.address,
  );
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

double _fakeRandomGetFloat(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
) {
  _capturedGetFloatArgs = (address: random.address, min: min, max: max);
  return _nextFloatResult;
}

double _fakeRandomGetDouble(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
) {
  _capturedGetDoubleArgs = (address: random.address, min: min, max: max);
  return _nextDoubleResult;
}

int _fakeRandomGetIntMean(
  ffi.Pointer<bindings.TCOD_Random> random,
  int min,
  int max,
  int mean,
) {
  _capturedGetIntMeanArgs = (
    address: random.address,
    min: min,
    max: max,
    mean: mean,
  );
  return _nextIntMeanResult;
}

double _fakeRandomGetFloatMean(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
  double mean,
) {
  _capturedGetFloatMeanArgs = (
    address: random.address,
    min: min,
    max: max,
    mean: mean,
  );
  return _nextFloatMeanResult;
}

double _fakeRandomGetDoubleMean(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
  double mean,
) {
  _capturedGetDoubleMeanArgs = (
    address: random.address,
    min: min,
    max: max,
    mean: mean,
  );
  return _nextDoubleMeanResult;
}

bindings.TCOD_dice_t _fakeRandomDiceNew(ffi.Pointer<ffi.Char> expression) {
  _capturedDiceExpression = expression.cast<pkg_ffi.Utf8>().toDartString();
  final dicePointer = pkg_ffi.calloc<bindings.TCOD_dice_t>();
  dicePointer.ref.nb_rolls = _nextDice.rolls;
  dicePointer.ref.nb_faces = _nextDice.faces;
  dicePointer.ref.multiplier = _nextDice.multiplier;
  dicePointer.ref.addsub = _nextDice.addSub;
  _fakeDicePointers.add(dicePointer);
  return dicePointer.ref;
}

int _fakeRandomDiceRoll(
  ffi.Pointer<bindings.TCOD_Random> random,
  bindings.TCOD_dice_t dice,
) {
  _capturedRollDiceArgs = (
    address: random.address,
    rolls: dice.nb_rolls,
    faces: dice.nb_faces,
    multiplier: dice.multiplier,
    addSub: dice.addsub,
  );
  return _nextDiceRollResult;
}

int _fakeRandomDiceRollString(
  ffi.Pointer<bindings.TCOD_Random> random,
  ffi.Pointer<ffi.Char> expression,
) {
  _capturedRollDiceStringArgs = (
    address: random.address,
    expression: expression.cast<pkg_ffi.Utf8>().toDartString(),
  );
  return _nextDiceRollStringResult;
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
  for (final pointer in _fakeDicePointers) {
    pkg_ffi.calloc.free(pointer);
  }
  _fakeDicePointers.clear();

  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer.cast<ffi.Void>());
    _fakeErrorPointer = ffi.nullptr;
  }

  _createdRandomPointer = ffi.nullptr;
  _savedRandomPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _capturedDistributionArgs = null;
  _deletedRandom = null;
  _capturedRestoreArgs = null;
  _capturedGetIntArgs = null;
  _capturedGetFloatArgs = null;
  _capturedGetDoubleArgs = null;
  _capturedGetIntMeanArgs = null;
  _capturedGetFloatMeanArgs = null;
  _capturedGetDoubleMeanArgs = null;
  _capturedDiceExpression = null;
  _capturedRollDiceArgs = null;
  _capturedRollDiceStringArgs = null;
  _nextIntResult = 0;
  _nextFloatResult = 0;
  _nextDoubleResult = 0;
  _nextIntMeanResult = 0;
  _nextFloatMeanResult = 0;
  _nextDoubleMeanResult = 0;
  _nextDiceRollResult = 0;
  _nextDiceRollStringResult = 0;
  _nextDice = (rolls: 1, faces: 6, multiplier: 1, addSub: 0);
  _nextRandomErrorMessage = null;
}
