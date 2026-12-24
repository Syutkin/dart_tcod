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

      for (final seed in <int?>[null, 0, 0xffffffff]) {
        test('preserves seed $seed through both restore paths', () {
          _configureNativeRuntime();
          final source = TcodRandom.create(seed: seed);
          addTearDown(source.dispose);
          source.nextInt(_intMin, _intMax);
          final saved = source.saveState();
          expect(saved.seed, seed);
          final state = TcodRandomState.fromBytes(saved.toBytes());
          expect(state.seed, seed);
          final restored = TcodRandom.fromState(state);
          addTearDown(restored.dispose);
          final target = TcodRandom.create(seed: 42);
          addTearDown(target.dispose);
          target.restoreState(state);
          final expected = source.nextInt(_intMin, _intMax);
          for (final rng in [restored, target]) {
            expect(rng.seed, seed);
            expect(rng.saveState().toBytes(), saved.toBytes());
            expect(rng.nextInt(_intMin, _intMax), expected);
          }
        });
      }

      for (final algorithm in TcodRandomAlgorithm.values) {
        test('$algorithm bytes resume across a full state cycle', () {
          _configureNativeRuntime();
          final source = TcodRandom.create(
            seed: _seed,
            algorithm: algorithm,
            distribution: TcodRandomDistribution.gaussianRange,
          );
          addTearDown(source.dispose);
          final other = algorithm == TcodRandomAlgorithm.cmwc
              ? TcodRandomAlgorithm.mersenneTwister
              : TcodRandomAlgorithm.cmwc;
          final target = TcodRandom.create(seed: 1, algorithm: other);
          addTearDown(target.dispose);
          for (final advance in [0, 17]) {
            for (var i = 0; i < advance; i++) {
              source.nextInt(_intMin, _intMax);
            }
            final bytes = source.saveState().toBytes();
            final loaded = TcodRandomState.fromBytes(bytes);
            target.restoreState(loaded);
            expect(target.algorithm, algorithm);
            expect(target.distribution, source.distribution);
            expect(target.seed, _seed);
            expect(target.saveState().toBytes(), bytes);

            List<int> sample(TcodRandom rng) =>
                List.generate(4100, (_) => rng.nextInt(_intMin, _intMax));
            expect(sample(target), sample(source));
          }
        });

        for (final distribution in _distributionCases) {
          final distributionLabel = distribution?.name ?? 'default';

          test(
            '$algorithm $distributionLabel fromState resumes independently',
            () {
              _configureNativeRuntime();
              final source = TcodRandom.create(
                seed: _seed,
                algorithm: algorithm,
                distribution: distribution,
              );
              addTearDown(source.dispose);
              source.nextInt(_intMin, _intMax);
              final bytes = source.saveState().toBytes();
              final expected = List.generate(
                _sampleCount,
                (_) => source.nextInt(_intMin, _intMax),
              );
              source.dispose();

              final restored = TcodRandom.fromState(
                TcodRandomState.fromBytes(bytes),
              );
              addTearDown(restored.dispose);
              expect(restored.algorithm, algorithm);
              expect(
                restored.distribution,
                distribution ?? TcodRandomDistribution.linear,
              );
              expect(restored.seed, _seed);
              expect(restored.saveState().toBytes(), bytes);
              expect(
                List.generate(
                  _sampleCount,
                  (_) => restored.nextInt(_intMin, _intMax),
                ),
                expected,
              );
            },
          );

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

      test('saveState and restoreState repeat a native sequence suffix', () {
        _configureNativeRuntime();
        TcodRandom? random;

        try {
          random = TcodRandom.create(seed: _seed);
          random.nextInt(_intMin, _intMax);
          final state = random.saveState();

          final firstSuffix = List<int>.generate(
            _sampleCount,
            (_) => random!.nextInt(_intMin, _intMax),
          );
          random.restoreState(state);
          final restoredSuffix = List<int>.generate(
            _sampleCount,
            (_) => random!.nextInt(_intMin, _intMax),
          );

          expect(restoredSuffix, firstSuffix);
        } finally {
          random?.dispose();
        }
      });

      test('float and mean sampling resolve through the native RNG', () {
        _configureNativeRuntime();
        TcodRandom? random;

        try {
          random = TcodRandom.create(seed: _seed);

          expect(random.nextFloat(2.5, 2.5), closeTo(2.5, 0.000001));
          expect(random.nextIntMean(4, 4, 4), 4);
          expect(
            random.nextFloatMean(1.25, 1.25, 1.25),
            closeTo(1.25, 0.000001),
          );
          expect(random.nextDoubleMean(3.5, 3.5, 3.5), 3.5);
        } finally {
          random?.dispose();
        }
      });

      test('dice parsing and rolling resolve through the native RNG', () {
        _configureNativeRuntime();
        TcodRandom? random;

        try {
          random = TcodRandom.create(seed: _seed);
          final dice = TcodRandomDice.create('2d1+1');

          expect(dice.rolls, 2);
          expect(dice.faces, 1);
          expect(dice.addSub, closeTo(1, 0.000001));
          expect(random.rollDice(dice), 3);
          expect(random.rollDiceString('3d1+2'), 5);
        } finally {
          random?.dispose();
        }
      });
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
