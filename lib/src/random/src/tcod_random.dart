import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/wrapper.dart';
import 'tcod_random_config.dart';

typedef CreateNativeRandomCallback =
    ffi.Pointer<bindings.TCOD_Random> Function({
      required bindings.TCOD_random_algo_t algorithm,
      int? seed,
    });
typedef DeleteNativeRandomCallback =
    void Function(ffi.Pointer<bindings.TCOD_Random> nativeRandom);
typedef SetNativeRandomDistributionCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      TcodRandomDistribution distribution,
    );
typedef NextNativeRandomIntCallback = int Function(int min, int max);
typedef NextNativeRandomDoubleCallback =
    double Function(double min, double max);
typedef _CallNativeRandomIntCallback =
    int Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      int min,
      int max,
    );
typedef _CallNativeRandomDoubleCallback =
    double Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      double min,
      double max,
    );

/// Safe owner for a native libtcod random generator.
final class TcodRandom extends OwnedNativeResource {
  TcodRandom._(
    this.algorithm,
    this.seed,
    this.distribution,
    this._nativeRandom,
    this._deleteNativeRandom,
    this._nextNativeRandomInt,
    this._nextNativeRandomDouble,
  );

  /// Create a random number generator with optional [seed] and distribution.
  factory TcodRandom.create({
    int? seed,
    TcodRandomAlgorithm algorithm = TcodRandomAlgorithm.mersenneTwister,
    TcodRandomDistribution? distribution,
  }) {
    final nativeCalls = TcodRandomNativeCalls.forDefaultRuntime();
    return _createTcodRandom(
      seed: seed,
      algorithm: algorithm,
      distribution: distribution,
      createNativeRandom:
          ({required bindings.TCOD_random_algo_t algorithm, int? seed}) {
            return nativeCalls.createRandom(algorithm: algorithm, seed: seed);
          },
      deleteNativeRandom: nativeCalls.deleteRandom,
      setNativeRandomDistribution:
          (
            ffi.Pointer<bindings.TCOD_Random> nativeRandom,
            TcodRandomDistribution distribution,
          ) => nativeCalls.setDistribution(
            nativeRandom,
            distribution.nativeValue,
          ),
      callNativeRandomInt: nativeCalls.getInt,
      callNativeRandomDouble: nativeCalls.getDouble,
    );
  }

  final TcodRandomAlgorithm algorithm;
  final int? seed;
  final TcodRandomDistribution? distribution;
  ffi.Pointer<bindings.TCOD_Random> _nativeRandom;
  final DeleteNativeRandomCallback _deleteNativeRandom;
  final NextNativeRandomIntCallback _nextNativeRandomInt;
  final NextNativeRandomDoubleCallback _nextNativeRandomDouble;

  /// Return a random integer in the inclusive range `[min, max]`.
  int nextInt(int min, int max) {
    requireValidTcodRandomRange(min, max);
    return _nextNativeRandomInt(min, max);
  }

  /// Return a random double in the inclusive range `[min, max]`.
  double nextDouble(double min, double max) {
    requireValidTcodRandomRange(min, max);
    return _nextNativeRandomDouble(min, max);
  }

  @override
  void disposeResource() {
    final nativeRandom = _nativeRandom;
    _nativeRandom = ffi.nullptr;
    _deleteNativeRandom(nativeRandom);
  }
}

TcodRandom createTcodRandomForTest({
  int? seed,
  TcodRandomAlgorithm algorithm = TcodRandomAlgorithm.mersenneTwister,
  TcodRandomDistribution? distribution,
  required CreateNativeRandomCallback createNativeRandom,
  required DeleteNativeRandomCallback deleteNativeRandom,
  SetNativeRandomDistributionCallback setNativeRandomDistribution =
      _noopSetNativeRandomDistribution,
  NextNativeRandomIntCallback nextNativeRandomInt = _noopNextNativeRandomInt,
  NextNativeRandomDoubleCallback nextNativeRandomDouble =
      _noopNextNativeRandomDouble,
}) {
  return _createTcodRandom(
    seed: seed,
    algorithm: algorithm,
    distribution: distribution,
    createNativeRandom: createNativeRandom,
    deleteNativeRandom: deleteNativeRandom,
    setNativeRandomDistribution: setNativeRandomDistribution,
    callNativeRandomInt: (nativeRandom, min, max) {
      return nextNativeRandomInt(min, max);
    },
    callNativeRandomDouble: (nativeRandom, min, max) {
      return nextNativeRandomDouble(min, max);
    },
  );
}

TcodRandom _createTcodRandom({
  int? seed,
  required TcodRandomAlgorithm algorithm,
  TcodRandomDistribution? distribution,
  required CreateNativeRandomCallback createNativeRandom,
  required DeleteNativeRandomCallback deleteNativeRandom,
  required SetNativeRandomDistributionCallback setNativeRandomDistribution,
  required _CallNativeRandomIntCallback callNativeRandomInt,
  required _CallNativeRandomDoubleCallback callNativeRandomDouble,
}) {
  if (seed != null) {
    requireValidTcodRandomSeed(seed);
  }

  final nativeRandom = createNativeRandom(
    algorithm: algorithm.nativeValue,
    seed: seed,
  );
  if (distribution != null) {
    setNativeRandomDistribution(nativeRandom, distribution);
  }

  late final TcodRandom random;
  random = TcodRandom._(
    algorithm,
    seed,
    distribution,
    nativeRandom,
    deleteNativeRandom,
    (min, max) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextInt',
      );
      return callNativeRandomInt(nativeRandom, min, max);
    },
    (min, max) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextDouble',
      );
      return callNativeRandomDouble(nativeRandom, min, max);
    },
  );
  random.registerNativeFinalizer(nativeRandom, deleteNativeRandom);
  return random;
}

ffi.Pointer<bindings.TCOD_Random> nativeRandomHandleForOperation(
  TcodRandom random, {
  required String operation,
}) {
  random.ensureNotDisposed(operation);
  return random._nativeRandom;
}

void _noopSetNativeRandomDistribution(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
  TcodRandomDistribution distribution,
) {}

int _noopNextNativeRandomInt(int min, int max) => 0;

double _noopNextNativeRandomDouble(double min, double max) => 0;
