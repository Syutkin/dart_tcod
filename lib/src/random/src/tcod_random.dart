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
typedef SaveNativeRandomStateCallback =
    ffi.Pointer<bindings.TCOD_Random> Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
    );
typedef RestoreNativeRandomStateCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      ffi.Pointer<bindings.TCOD_Random> nativeRandomState,
    );
typedef NextNativeRandomIntCallback = int Function(int min, int max);
typedef NextNativeRandomFloatCallback = double Function(double min, double max);
typedef NextNativeRandomDoubleCallback =
    double Function(double min, double max);
typedef NextNativeRandomIntMeanCallback =
    int Function(int min, int max, int mean);
typedef NextNativeRandomFloatMeanCallback =
    double Function(double min, double max, double mean);
typedef NextNativeRandomDoubleMeanCallback =
    double Function(double min, double max, double mean);
typedef RollNativeRandomDiceCallback = int Function(TcodRandomDice dice);
typedef RollNativeRandomDiceStringCallback = int Function(String expression);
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
typedef _CallNativeRandomDoubleMeanCallback =
    double Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      double min,
      double max,
      double mean,
    );
typedef _CallNativeRandomIntMeanCallback =
    int Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      int min,
      int max,
      int mean,
    );
typedef _CallNativeRandomDiceCallback =
    int Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      TcodRandomDice dice,
    );
typedef _CallNativeRandomDiceStringCallback =
    int Function(
      ffi.Pointer<bindings.TCOD_Random> nativeRandom,
      String expression,
    );

/// Snapshot of a native libtcod random generator state.
final class TcodRandomState extends OwnedNativeResource {
  TcodRandomState._(this._nativeRandomState, this._deleteNativeRandomState);

  ffi.Pointer<bindings.TCOD_Random> _nativeRandomState;
  final DeleteNativeRandomCallback _deleteNativeRandomState;

  @override
  void disposeResource() {
    final nativeRandomState = _nativeRandomState;
    _nativeRandomState = ffi.nullptr;
    _deleteNativeRandomState(nativeRandomState);
  }
}

/// Value wrapper for a native libtcod dice expression.
final class TcodRandomDice {
  factory TcodRandomDice({
    required int rolls,
    required int faces,
    double multiplier = 1,
    double addSub = 0,
  }) {
    requireValidTcodRandomDiceValues(
      rolls: rolls,
      faces: faces,
      multiplier: multiplier,
      addSub: addSub,
    );
    return TcodRandomDice._(
      rolls: rolls,
      faces: faces,
      multiplier: multiplier,
      addSub: addSub,
    );
  }

  const TcodRandomDice._({
    required this.rolls,
    required this.faces,
    required this.multiplier,
    required this.addSub,
  });

  /// Parse a native libtcod dice expression such as `2d6+1`.
  factory TcodRandomDice.create(String expression) {
    final nativeDice = TcodRandomNativeCalls.forDefaultRuntime().createDice(
      expression,
    );
    return TcodRandomDice(
      rolls: nativeDice.nb_rolls,
      faces: nativeDice.nb_faces,
      multiplier: nativeDice.multiplier,
      addSub: nativeDice.addsub,
    );
  }

  final int rolls;
  final int faces;
  final double multiplier;
  final double addSub;
}

/// Safe owner for a native libtcod random generator.
final class TcodRandom extends OwnedNativeResource {
  TcodRandom._(
    this.algorithm,
    this.seed,
    this.distribution,
    this._nativeRandom,
    this._deleteNativeRandom,
    this._saveNativeRandomState,
    this._restoreNativeRandomState,
    this._nextNativeRandomInt,
    this._nextNativeRandomFloat,
    this._nextNativeRandomDouble,
    this._nextNativeRandomIntMean,
    this._nextNativeRandomFloatMean,
    this._nextNativeRandomDoubleMean,
    this._rollNativeRandomDice,
    this._rollNativeRandomDiceString,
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
      saveNativeRandomState: nativeCalls.saveRandom,
      restoreNativeRandomState: nativeCalls.restoreRandom,
      callNativeRandomInt: nativeCalls.getInt,
      callNativeRandomFloat: nativeCalls.getFloat,
      callNativeRandomDouble: nativeCalls.getDouble,
      callNativeRandomIntMean: nativeCalls.getIntMean,
      callNativeRandomFloatMean: nativeCalls.getFloatMean,
      callNativeRandomDoubleMean: nativeCalls.getDoubleMean,
      callNativeRandomDice: (nativeRandom, dice) {
        return nativeCalls.rollDice(
          nativeRandom,
          rolls: dice.rolls,
          faces: dice.faces,
          multiplier: dice.multiplier,
          addSub: dice.addSub,
        );
      },
      callNativeRandomDiceString: nativeCalls.rollDiceString,
    );
  }

  final TcodRandomAlgorithm algorithm;
  final int? seed;
  final TcodRandomDistribution? distribution;
  ffi.Pointer<bindings.TCOD_Random> _nativeRandom;
  final DeleteNativeRandomCallback _deleteNativeRandom;
  final SaveNativeRandomStateCallback _saveNativeRandomState;
  final RestoreNativeRandomStateCallback _restoreNativeRandomState;
  final NextNativeRandomIntCallback _nextNativeRandomInt;
  final NextNativeRandomFloatCallback _nextNativeRandomFloat;
  final NextNativeRandomDoubleCallback _nextNativeRandomDouble;
  final NextNativeRandomIntMeanCallback _nextNativeRandomIntMean;
  final NextNativeRandomFloatMeanCallback _nextNativeRandomFloatMean;
  final NextNativeRandomDoubleMeanCallback _nextNativeRandomDoubleMean;
  final RollNativeRandomDiceCallback _rollNativeRandomDice;
  final RollNativeRandomDiceStringCallback _rollNativeRandomDiceString;

  /// Save the current native random generator state.
  TcodRandomState saveState() {
    final nativeRandom = nativeRandomHandleForOperation(
      this,
      operation: 'saveState',
    );
    final nativeRandomState = _saveNativeRandomState(nativeRandom);
    final state = TcodRandomState._(nativeRandomState, _deleteNativeRandom);
    state.registerNativeFinalizer(nativeRandomState, _deleteNativeRandom);
    return state;
  }

  /// Restore this random generator from [state].
  void restoreState(TcodRandomState state) {
    final nativeRandom = nativeRandomHandleForOperation(
      this,
      operation: 'restoreState',
    );
    final nativeRandomState = nativeRandomStateHandleForOperation(
      state,
      operation: 'restoreState',
    );
    _restoreNativeRandomState(nativeRandom, nativeRandomState);
  }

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

  /// Return a random float-precision value in the inclusive range `[min, max]`.
  double nextFloat(double min, double max) {
    requireValidTcodRandomRange(min, max);
    return _nextNativeRandomFloat(min, max);
  }

  /// Return a random integer in `[min, max]` biased around [mean].
  int nextIntMean(int min, int max, int mean) {
    requireValidTcodRandomMean(min, max, mean);
    return _nextNativeRandomIntMean(min, max, mean);
  }

  /// Return a random float-precision value in `[min, max]` biased around [mean].
  double nextFloatMean(double min, double max, double mean) {
    requireValidTcodRandomMean(min, max, mean);
    return _nextNativeRandomFloatMean(min, max, mean);
  }

  /// Return a random double-precision value in `[min, max]` biased around [mean].
  double nextDoubleMean(double min, double max, double mean) {
    requireValidTcodRandomMean(min, max, mean);
    return _nextNativeRandomDoubleMean(min, max, mean);
  }

  /// Roll a parsed native libtcod dice expression.
  int rollDice(TcodRandomDice dice) {
    return _rollNativeRandomDice(dice);
  }

  /// Parse and roll a native libtcod dice expression.
  int rollDiceString(String expression) {
    requireValidTcodRandomDiceExpression(expression);
    return _rollNativeRandomDiceString(expression);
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
  SaveNativeRandomStateCallback saveNativeRandomState =
      _noopSaveNativeRandomState,
  RestoreNativeRandomStateCallback restoreNativeRandomState =
      _noopRestoreNativeRandomState,
  SetNativeRandomDistributionCallback setNativeRandomDistribution =
      _noopSetNativeRandomDistribution,
  NextNativeRandomIntCallback nextNativeRandomInt = _noopNextNativeRandomInt,
  NextNativeRandomFloatCallback nextNativeRandomFloat =
      _noopNextNativeRandomFloat,
  NextNativeRandomDoubleCallback nextNativeRandomDouble =
      _noopNextNativeRandomDouble,
  NextNativeRandomIntMeanCallback nextNativeRandomIntMean =
      _noopNextNativeRandomIntMean,
  NextNativeRandomFloatMeanCallback nextNativeRandomFloatMean =
      _noopNextNativeRandomFloatMean,
  NextNativeRandomDoubleMeanCallback nextNativeRandomDoubleMean =
      _noopNextNativeRandomDoubleMean,
  RollNativeRandomDiceCallback rollNativeRandomDice = _noopRollNativeRandomDice,
  RollNativeRandomDiceStringCallback rollNativeRandomDiceString =
      _noopRollNativeRandomDiceString,
}) {
  return _createTcodRandom(
    seed: seed,
    algorithm: algorithm,
    distribution: distribution,
    createNativeRandom: createNativeRandom,
    deleteNativeRandom: deleteNativeRandom,
    saveNativeRandomState: saveNativeRandomState,
    restoreNativeRandomState: restoreNativeRandomState,
    setNativeRandomDistribution: setNativeRandomDistribution,
    callNativeRandomInt: (nativeRandom, min, max) {
      return nextNativeRandomInt(min, max);
    },
    callNativeRandomFloat: (nativeRandom, min, max) {
      return nextNativeRandomFloat(min, max);
    },
    callNativeRandomDouble: (nativeRandom, min, max) {
      return nextNativeRandomDouble(min, max);
    },
    callNativeRandomIntMean: (nativeRandom, min, max, mean) {
      return nextNativeRandomIntMean(min, max, mean);
    },
    callNativeRandomFloatMean: (nativeRandom, min, max, mean) {
      return nextNativeRandomFloatMean(min, max, mean);
    },
    callNativeRandomDoubleMean: (nativeRandom, min, max, mean) {
      return nextNativeRandomDoubleMean(min, max, mean);
    },
    callNativeRandomDice: (nativeRandom, dice) {
      return rollNativeRandomDice(dice);
    },
    callNativeRandomDiceString: (nativeRandom, expression) {
      return rollNativeRandomDiceString(expression);
    },
  );
}

TcodRandom _createTcodRandom({
  int? seed,
  required TcodRandomAlgorithm algorithm,
  TcodRandomDistribution? distribution,
  required CreateNativeRandomCallback createNativeRandom,
  required DeleteNativeRandomCallback deleteNativeRandom,
  required SaveNativeRandomStateCallback saveNativeRandomState,
  required RestoreNativeRandomStateCallback restoreNativeRandomState,
  required SetNativeRandomDistributionCallback setNativeRandomDistribution,
  required _CallNativeRandomIntCallback callNativeRandomInt,
  required _CallNativeRandomDoubleCallback callNativeRandomFloat,
  required _CallNativeRandomDoubleCallback callNativeRandomDouble,
  required _CallNativeRandomIntMeanCallback callNativeRandomIntMean,
  required _CallNativeRandomDoubleMeanCallback callNativeRandomFloatMean,
  required _CallNativeRandomDoubleMeanCallback callNativeRandomDoubleMean,
  required _CallNativeRandomDiceCallback callNativeRandomDice,
  required _CallNativeRandomDiceStringCallback callNativeRandomDiceString,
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
    saveNativeRandomState,
    restoreNativeRandomState,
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
        operation: 'nextFloat',
      );
      return callNativeRandomFloat(nativeRandom, min, max);
    },
    (min, max) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextDouble',
      );
      return callNativeRandomDouble(nativeRandom, min, max);
    },
    (min, max, mean) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextIntMean',
      );
      return callNativeRandomIntMean(nativeRandom, min, max, mean);
    },
    (min, max, mean) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextFloatMean',
      );
      return callNativeRandomFloatMean(nativeRandom, min, max, mean);
    },
    (min, max, mean) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'nextDoubleMean',
      );
      return callNativeRandomDoubleMean(nativeRandom, min, max, mean);
    },
    (dice) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'rollDice',
      );
      return callNativeRandomDice(nativeRandom, dice);
    },
    (expression) {
      final nativeRandom = nativeRandomHandleForOperation(
        random,
        operation: 'rollDiceString',
      );
      return callNativeRandomDiceString(nativeRandom, expression);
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

ffi.Pointer<bindings.TCOD_Random> nativeRandomStateHandleForOperation(
  TcodRandomState state, {
  required String operation,
}) {
  state.ensureNotDisposed(operation);
  return state._nativeRandomState;
}

void _noopSetNativeRandomDistribution(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
  TcodRandomDistribution distribution,
) {}

ffi.Pointer<bindings.TCOD_Random> _noopSaveNativeRandomState(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
) {
  return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA11CE);
}

void _noopRestoreNativeRandomState(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
  ffi.Pointer<bindings.TCOD_Random> nativeRandomState,
) {}

int _noopNextNativeRandomInt(int min, int max) => 0;

double _noopNextNativeRandomFloat(double min, double max) => 0;

double _noopNextNativeRandomDouble(double min, double max) => 0;

int _noopNextNativeRandomIntMean(int min, int max, int mean) => 0;

double _noopNextNativeRandomFloatMean(double min, double max, double mean) => 0;

double _noopNextNativeRandomDoubleMean(double min, double max, double mean) =>
    0;

int _noopRollNativeRandomDice(TcodRandomDice dice) => 0;

int _noopRollNativeRandomDiceString(String expression) => 0;
