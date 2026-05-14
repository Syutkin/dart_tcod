import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../random/src/tcod_random_config.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for random create/configure/delete.
final class TcodRandomNativeCalls {
  TcodRandomNativeCalls(this._bindingsLibrary);

  factory TcodRandomNativeCalls.forDefaultRuntime() {
    return TcodRandomNativeCalls(tcodDefaultBindings());
  }

  factory TcodRandomNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodRandomNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Random> createRandom({
    required bindings.TCOD_random_algo_t algorithm,
    int? seed,
  }) {
    if (seed != null) {
      requireValidTcodRandomSeed(seed);
    }

    return seed == null
        ? callAndRequirePointer(
            _bindingsLibrary,
            () => _bindingsLibrary.TCOD_random_new(algorithm),
            operation: 'create random',
            nativeSymbol: 'TCOD_random_new',
            fallbackMessage: 'Random creation returned NULL.',
          )
        : callAndRequirePointer(
            _bindingsLibrary,
            () => _bindingsLibrary.TCOD_random_new_from_seed(algorithm, seed),
            operation: 'create random',
            nativeSymbol: 'TCOD_random_new_from_seed',
            fallbackMessage: 'Seeded random creation returned NULL.',
          );
  }

  void setDistribution(
    ffi.Pointer<bindings.TCOD_Random> random,
    bindings.TCOD_distribution_t distribution,
  ) {
    requireNonNullPointer(
      random,
      operation: 'set random distribution',
      nativeSymbol: 'TCOD_random_set_distribution',
    );
    _bindingsLibrary.TCOD_random_set_distribution(random, distribution);
  }

  void deleteRandom(ffi.Pointer<bindings.TCOD_Random> random) {
    requireNonNullPointer(
      random,
      operation: 'delete random',
      nativeSymbol: 'TCOD_random_delete',
    );
    _bindingsLibrary.TCOD_random_delete(random);
  }

  ffi.Pointer<bindings.TCOD_Random> saveRandom(
    ffi.Pointer<bindings.TCOD_Random> random,
  ) {
    requireNonNullPointer(
      random,
      operation: 'save random state',
      nativeSymbol: 'TCOD_random_save',
    );
    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_random_save(random),
      operation: 'save random state',
      nativeSymbol: 'TCOD_random_save',
      fallbackMessage: 'Random state save returned NULL.',
    );
  }

  void restoreRandom(
    ffi.Pointer<bindings.TCOD_Random> random,
    ffi.Pointer<bindings.TCOD_Random> state,
  ) {
    requireNonNullPointer(
      random,
      operation: 'restore random state',
      nativeSymbol: 'TCOD_random_restore',
    );
    requireNonNullPointer(
      state,
      operation: 'restore random state',
      nativeSymbol: 'TCOD_random_restore',
    );
    _bindingsLibrary.TCOD_random_restore(random, state);
  }

  int getInt(ffi.Pointer<bindings.TCOD_Random> random, int min, int max) {
    requireNonNullPointer(
      random,
      operation: 'sample random int',
      nativeSymbol: 'TCOD_random_get_int',
    );
    requireValidTcodRandomRange(min, max);
    return _bindingsLibrary.TCOD_random_get_int(random, min, max);
  }

  double getDouble(
    ffi.Pointer<bindings.TCOD_Random> random,
    double min,
    double max,
  ) {
    requireNonNullPointer(
      random,
      operation: 'sample random double',
      nativeSymbol: 'TCOD_random_get_double',
    );
    requireValidTcodRandomRange(min, max);
    return _bindingsLibrary.TCOD_random_get_double(random, min, max);
  }

  double getFloat(
    ffi.Pointer<bindings.TCOD_Random> random,
    double min,
    double max,
  ) {
    requireNonNullPointer(
      random,
      operation: 'sample random float',
      nativeSymbol: 'TCOD_random_get_float',
    );
    requireValidTcodRandomRange(min, max);
    return _bindingsLibrary.TCOD_random_get_float(random, min, max);
  }

  int getIntMean(
    ffi.Pointer<bindings.TCOD_Random> random,
    int min,
    int max,
    int mean,
  ) {
    requireNonNullPointer(
      random,
      operation: 'sample random int mean',
      nativeSymbol: 'TCOD_random_get_int_mean',
    );
    requireValidTcodRandomMean(min, max, mean);
    return _bindingsLibrary.TCOD_random_get_int_mean(random, min, max, mean);
  }

  double getFloatMean(
    ffi.Pointer<bindings.TCOD_Random> random,
    double min,
    double max,
    double mean,
  ) {
    requireNonNullPointer(
      random,
      operation: 'sample random float mean',
      nativeSymbol: 'TCOD_random_get_float_mean',
    );
    requireValidTcodRandomMean(min, max, mean);
    return _bindingsLibrary.TCOD_random_get_float_mean(random, min, max, mean);
  }

  double getDoubleMean(
    ffi.Pointer<bindings.TCOD_Random> random,
    double min,
    double max,
    double mean,
  ) {
    requireNonNullPointer(
      random,
      operation: 'sample random double mean',
      nativeSymbol: 'TCOD_random_get_double_mean',
    );
    requireValidTcodRandomMean(min, max, mean);
    return _bindingsLibrary.TCOD_random_get_double_mean(random, min, max, mean);
  }

  bindings.TCOD_dice_t createDice(String expression) {
    requireValidTcodRandomDiceExpression(expression);
    return withNativeAllocationScope((scope) {
      final expressionPointer = scope.allocateUtf8(expression);
      return _bindingsLibrary.TCOD_random_dice_new(expressionPointer);
    });
  }

  int rollDice(
    ffi.Pointer<bindings.TCOD_Random> random, {
    required int rolls,
    required int faces,
    required double multiplier,
    required double addSub,
  }) {
    requireNonNullPointer(
      random,
      operation: 'roll random dice',
      nativeSymbol: 'TCOD_random_dice_roll',
    );
    requireValidTcodRandomDiceValues(
      rolls: rolls,
      faces: faces,
      multiplier: multiplier,
      addSub: addSub,
    );
    return withNativeAllocationScope((scope) {
      final dicePointer = scope.allocate<bindings.TCOD_dice_t>();
      dicePointer.ref.nb_rolls = rolls;
      dicePointer.ref.nb_faces = faces;
      dicePointer.ref.multiplier = multiplier;
      dicePointer.ref.addsub = addSub;
      return _bindingsLibrary.TCOD_random_dice_roll(random, dicePointer.ref);
    });
  }

  int rollDiceString(
    ffi.Pointer<bindings.TCOD_Random> random,
    String expression,
  ) {
    requireNonNullPointer(
      random,
      operation: 'roll random dice string',
      nativeSymbol: 'TCOD_random_dice_roll_s',
    );
    requireValidTcodRandomDiceExpression(expression);
    return withNativeAllocationScope((scope) {
      final expressionPointer = scope.allocateUtf8(expression);
      return _bindingsLibrary.TCOD_random_dice_roll_s(
        random,
        expressionPointer,
      );
    });
  }
}
