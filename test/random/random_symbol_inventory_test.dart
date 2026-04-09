import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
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

void main() {
  group('P8-02 random symbol inventory', () {
    test('only the minimal RNG symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_random_get_instance',
        'TCOD_random_save',
        'TCOD_random_restore',
        'TCOD_random_get_float',
        'TCOD_random_get_int_mean',
        'TCOD_random_get_float_mean',
        'TCOD_random_get_double_mean',
        'TCOD_random_dice_new',
        'TCOD_random_dice_roll',
        'TCOD_random_dice_roll_s',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);

        return switch (symbolName) {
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
          'TCOD_random_get_int' =>
            ffi.Pointer.fromFunction<_RandomGetIntNative>(
              _fakeRandomGetInt,
              0,
            ).cast<T>(),
            'TCOD_random_get_double' =>
              ffi.Pointer.fromFunction<_RandomGetDoubleNative>(
                _fakeRandomGetDouble,
                0.0,
              ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });

      final unseededRandom = bindingsLibrary.TCOD_random_new(
        bindings.TCOD_random_algo_t.TCOD_RNG_MT,
      );
      final seededRandom = bindingsLibrary.TCOD_random_new_from_seed(
        bindings.TCOD_random_algo_t.TCOD_RNG_CMWC,
        12345,
      );
      bindingsLibrary.TCOD_random_set_distribution(
        seededRandom,
        bindings.TCOD_distribution_t.TCOD_DISTRIBUTION_GAUSSIAN,
      );
      final intResult = bindingsLibrary.TCOD_random_get_int(
        seededRandom,
        10,
        20,
      );
      final doubleResult = bindingsLibrary.TCOD_random_get_double(
        seededRandom,
        0.25,
        0.75,
      );
      bindingsLibrary.TCOD_random_delete(unseededRandom);
      bindingsLibrary.TCOD_random_delete(seededRandom);

      expect(unseededRandom.address, 0xA01);
      expect(seededRandom.address, 0xA02);
      expect(intResult, 17);
      expect(doubleResult, 0.5);
      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_random_new',
          'TCOD_random_new_from_seed',
          'TCOD_random_set_distribution',
          'TCOD_random_get_int',
          'TCOD_random_get_double',
          'TCOD_random_delete',
        ]),
      );
      expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
    });
  });
}

ffi.Pointer<bindings.TCOD_Random> _fakeRandomNew(int algorithm) {
  return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA01);
}

ffi.Pointer<bindings.TCOD_Random> _fakeRandomNewFromSeed(
  int algorithm,
  int seed,
) {
  return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA02);
}

void _fakeRandomDelete(ffi.Pointer<bindings.TCOD_Random> random) {}

void _fakeRandomSetDistribution(
  ffi.Pointer<bindings.TCOD_Random> random,
  int distribution,
) {}

int _fakeRandomGetInt(
  ffi.Pointer<bindings.TCOD_Random> random,
  int min,
  int max,
) {
  return 17;
}

double _fakeRandomGetDouble(
  ffi.Pointer<bindings.TCOD_Random> random,
  double min,
  double max,
) {
  return 0.5;
}
