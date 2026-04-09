import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../random/src/tcod_random_config.dart';
import '../../runtime/src/tcod_library.dart';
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
}
