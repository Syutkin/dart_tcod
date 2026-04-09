import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _seed = 0xDEADBEEF;
const _sampleCount = 8;
const _intMin = -7;
const _intMax = 13;
const _doubleMin = -3.5;
const _doubleMax = 9.25;

void main() {
  group(
    'native random smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      for (final algorithm in TcodRandomAlgorithm.values) {
        for (final distribution in _distributionCases) {
          final distributionLabel = distribution?.name ?? 'default';

          test(
            '$algorithm $distributionLabel nextInt is deterministic for a fixed seed',
            () {
              _configureNativeRuntime();

              final firstSequence = _sampleIntSequence(
                algorithm: algorithm,
                distribution: distribution,
              );
              final secondSequence = _sampleIntSequence(
                algorithm: algorithm,
                distribution: distribution,
              );

              expect(secondSequence, firstSequence);
            },
          );

          test(
            '$algorithm $distributionLabel nextDouble is deterministic for a fixed seed',
            () {
              _configureNativeRuntime();

              final firstSequence = _sampleDoubleSequence(
                algorithm: algorithm,
                distribution: distribution,
              );
              final secondSequence = _sampleDoubleSequence(
                algorithm: algorithm,
                distribution: distribution,
              );

              expect(secondSequence, firstSequence);
            },
          );
        }
      }
    },
  );
}

final List<TcodRandomDistribution?> _distributionCases =
    <TcodRandomDistribution?>[null, ...TcodRandomDistribution.values];

void _configureNativeRuntime() {
  final environment = resolveSmokeEnvironment();
  final dynamicLibrary = ffi.DynamicLibrary.open(
    environment.host.packagedLibraryPath,
  );

  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(dynamicLibrary),
  );
}

List<int> _sampleIntSequence({
  required TcodRandomAlgorithm algorithm,
  required TcodRandomDistribution? distribution,
}) {
  TcodRandom? firstRandom;
  TcodRandom? secondRandom;

  try {
    firstRandom = TcodRandom.create(
      seed: _seed,
      algorithm: algorithm,
      distribution: distribution,
    );
    secondRandom = TcodRandom.create(
      seed: _seed,
      algorithm: algorithm,
      distribution: distribution,
    );

    final firstSequence = List<int>.generate(
      _sampleCount,
      (_) => firstRandom!.nextInt(_intMin, _intMax),
    );
    final secondSequence = List<int>.generate(
      _sampleCount,
      (_) => secondRandom!.nextInt(_intMin, _intMax),
    );

    expect(secondSequence, firstSequence);
    return firstSequence;
  } finally {
    firstRandom?.dispose();
    secondRandom?.dispose();
  }
}

List<double> _sampleDoubleSequence({
  required TcodRandomAlgorithm algorithm,
  required TcodRandomDistribution? distribution,
}) {
  TcodRandom? firstRandom;
  TcodRandom? secondRandom;

  try {
    firstRandom = TcodRandom.create(
      seed: _seed,
      algorithm: algorithm,
      distribution: distribution,
    );
    secondRandom = TcodRandom.create(
      seed: _seed,
      algorithm: algorithm,
      distribution: distribution,
    );

    final firstSequence = List<double>.generate(
      _sampleCount,
      (_) => firstRandom!.nextDouble(_doubleMin, _doubleMax),
    );
    final secondSequence = List<double>.generate(
      _sampleCount,
      (_) => secondRandom!.nextDouble(_doubleMin, _doubleMax),
    );

    expect(secondSequence, firstSequence);
    return firstSequence;
  } finally {
    firstRandom?.dispose();
    secondRandom?.dispose();
  }
}
