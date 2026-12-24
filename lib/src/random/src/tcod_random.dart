import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:ffi/ffi.dart' show calloc;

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

/// Immutable snapshot that can outlive its generator and be restored repeatedly.
final class TcodRandomState {
  TcodRandomState._(this._bytes);

  final Uint8List _bytes;

  /// Explicit seed of this sequence, or null if libtcod chose it.
  int? get seed =>
      _bytes[10] == 0 ? null : ByteData.sublistView(_bytes).getUint32(11);

  /// Algorithm used by the saved generator.
  TcodRandomAlgorithm get algorithm =>
      TcodRandomAlgorithm.values.firstWhere((a) => a.value == _bytes[6]);

  /// Effective distribution, including the default linear distribution.
  TcodRandomDistribution get distribution =>
      TcodRandomDistribution.values.firstWhere((d) => d.value == _bytes[7]);

  /// Return an independent copy of the big-endian version 1 bytes.
  Uint8List toBytes() => Uint8List.fromList(_bytes);

  // Version 1 stores only the active algorithm's fields, never native padding.
  static const _magic = 0x54435253; // TCRS
  static const _version = 1;
  static const _headerSize = 15;
  static const _mtWords = 624;
  static const _cmwcWords = 4096;

  static int _byteLength(bool mt) =>
      _headerSize + (mt ? _mtWords : _cmwcWords + 1) * 4;

  /// Validate and copy a serialized snapshot.
  ///
  /// Throws [FormatException] for unsupported versions or invalid structure.
  factory TcodRandomState.fromBytes(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    if (bytes.length < _headerSize || data.getUint32(0) != _magic) {
      throw const FormatException('Invalid random state header');
    }
    final version = data.getUint16(4);
    if (version != _version) {
      throw FormatException('Unsupported random state version $version');
    }
    final algorithm = data.getUint8(6);
    final mt = algorithm == TcodRandomAlgorithm.mersenneTwister.value;
    if (!mt && algorithm != TcodRandomAlgorithm.cmwc.value) {
      throw const FormatException('Unknown random algorithm');
    }
    final distribution = data.getUint8(7);
    if (!TcodRandomDistribution.values.any((d) => d.value == distribution)) {
      throw const FormatException('Unknown random distribution');
    }
    final cursor = data.getUint16(8);
    // MT uses 624 to request the next twist, CMWC wraps at 4096.
    if (cursor > (mt ? _mtWords : _cmwcWords - 1) ||
        bytes.length != _byteLength(mt)) {
      throw const FormatException('Invalid random state cursor or length');
    }

    final hasSeed = data.getUint8(10);
    if (hasSeed > 1 || (hasSeed == 0 && data.getUint32(11) != 0)) {
      throw const FormatException('Invalid random state seed encoding');
    }

    // The twist discards the low 31 bits of mt[0]. An all-zero effective
    // state would never escape the Gaussian rejection loop.
    if (mt &&
        data.getUint32(_headerSize) < 0x80000000 &&
        !bytes.skip(_headerSize + 4).any((byte) => byte != 0)) {
      throw const FormatException('Degenerate Mersenne Twister state');
    }
    if (!mt && data.getUint32(_headerSize) >= 809430660) {
      throw const FormatException('Invalid CMWC carry');
    }

    return TcodRandomState._(Uint8List.fromList(bytes));
  }

  void _writeTo(ffi.Pointer<bindings.TCOD_Random> pointer) {
    final data = ByteData.sublistView(_bytes);
    final algorithm = data.getUint8(6);
    final mt = algorithm == TcodRandomAlgorithm.mersenneTwister.value;
    final distribution = data.getUint8(7);
    final cursor = data.getUint16(8);
    final native = pointer.ref.mt_cmwc
      ..algorithmAsInt = algorithm
      ..distributionAsInt = distribution;
    if (mt) {
      native.cur_mt = cursor;
    } else {
      native.cur = cursor;
      native.c = data.getUint32(_headerSize);
    }
    final words = mt ? native.mt : native.Q;
    final start = mt ? _headerSize : _headerSize + 4;
    for (var i = 0; i < (mt ? _mtWords : _cmwcWords); i++) {
      words[i] = data.getUint32(start + 4 * i);
    }
  }

  factory TcodRandomState._fromNative(
    ffi.Pointer<bindings.TCOD_Random> pointer,
    int? seed,
  ) {
    final native = pointer.ref.mt_cmwc;
    final mt =
        native.algorithmAsInt == TcodRandomAlgorithm.mersenneTwister.value;
    final data = ByteData(_byteLength(mt))
      ..setUint32(0, _magic)
      ..setUint16(4, _version)
      ..setUint8(6, native.algorithmAsInt)
      ..setUint8(7, native.distributionAsInt)
      ..setUint16(8, mt ? native.cur_mt : native.cur)
      ..setUint8(10, seed == null ? 0 : 1)
      ..setUint32(11, seed ?? 0);
    if (!mt) {
      data.setUint32(_headerSize, native.c);
    }
    final words = mt ? native.mt : native.Q;
    final start = mt ? _headerSize : _headerSize + 4;
    for (var i = 0; i < (mt ? _mtWords : _cmwcWords); i++) {
      data.setUint32(start + 4 * i, words[i]);
    }
    return TcodRandomState._(data.buffer.asUint8List());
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
    this._algorithm,
    this._seed,
    this._distribution,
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

  /// Create an independent generator positioned at [state].
  ///
  /// Call [dispose] when finished.
  factory TcodRandom.fromState(TcodRandomState state) {
    final random = TcodRandom.create(
      algorithm: state.algorithm,
      seed: state.seed,
    );
    try {
      random.restoreState(state);
      return random;
    } catch (_) {
      random.dispose();
      rethrow;
    }
  }

  /// The current algorithm, including changes made by [restoreState].
  TcodRandomAlgorithm get algorithm => _algorithm;
  TcodRandomAlgorithm _algorithm;

  /// Explicit seed of the current sequence, or null if libtcod chose it.
  int? get seed => _seed;
  int? _seed;

  /// The configured distribution, or null for an unspecified default.
  /// After [restoreState] this reports the snapshot's effective distribution.
  TcodRandomDistribution? get distribution => _distribution;
  TcodRandomDistribution? _distribution;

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
    try {
      return TcodRandomState._fromNative(nativeRandomState, seed);
    } finally {
      _deleteNativeRandom(nativeRandomState);
    }
  }

  /// Restore this random generator from [state].
  void restoreState(TcodRandomState state) {
    final nativeRandom = nativeRandomHandleForOperation(
      this,
      operation: 'restoreState',
    );
    final temporary = calloc<bindings.TCOD_Random>();
    try {
      state._writeTo(temporary);
      _restoreNativeRandomState(nativeRandom, temporary);
      _seed = state.seed;
      _algorithm = state.algorithm;
      _distribution = state.distribution;
    } finally {
      calloc.free(temporary);
    }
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

void _noopSetNativeRandomDistribution(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
  TcodRandomDistribution distribution,
) {}

ffi.Pointer<bindings.TCOD_Random> _noopSaveNativeRandomState(
  ffi.Pointer<bindings.TCOD_Random> nativeRandom,
) {
  throw StateError('Provide a saveNativeRandomState callback for this test');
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
