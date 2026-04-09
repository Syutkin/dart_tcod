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

/// Safe owner for a native libtcod random generator.
final class TcodRandom extends OwnedNativeResource {
  TcodRandom._(
    this.algorithm,
    this.seed,
    this.distribution,
    this._nativeRandom,
    this._deleteNativeRandom,
  );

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
    );
  }

  final TcodRandomAlgorithm algorithm;
  final int? seed;
  final TcodRandomDistribution? distribution;
  ffi.Pointer<bindings.TCOD_Random> _nativeRandom;
  final DeleteNativeRandomCallback _deleteNativeRandom;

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
}) {
  return _createTcodRandom(
    seed: seed,
    algorithm: algorithm,
    distribution: distribution,
    createNativeRandom: createNativeRandom,
    deleteNativeRandom: deleteNativeRandom,
    setNativeRandomDistribution: setNativeRandomDistribution,
  );
}

TcodRandom _createTcodRandom({
  int? seed,
  required TcodRandomAlgorithm algorithm,
  TcodRandomDistribution? distribution,
  required CreateNativeRandomCallback createNativeRandom,
  required DeleteNativeRandomCallback deleteNativeRandom,
  required SetNativeRandomDistributionCallback setNativeRandomDistribution,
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

  return TcodRandom._(
    algorithm,
    seed,
    distribution,
    nativeRandom,
    deleteNativeRandom,
  );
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
