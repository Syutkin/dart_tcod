import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as internal;
import 'package:test/test.dart';

void main() {
  group('TcodRandom', () {
    test('is available from the public package entrypoint', () {
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC01),
        deleteNativeRandom: (_) {},
      );

      expect(random, isA<TcodRandom>());
      expect(random.algorithm, TcodRandomAlgorithm.mersenneTwister);
      expect(random.seed, isNull);
      expect(random.distribution, isNull);
      expect(TcodRandomAlgorithm.cmwc, isA<TcodRandomAlgorithm>());
      expect(TcodRandomDistribution.gaussian, isA<TcodRandomDistribution>());
      expect(TcodRandomDice(rolls: 1, faces: 6), isA<TcodRandomDice>());
    });

    test('test seam preserves config and dispose calls cleanup once', () {
      final createdPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xC02,
      );
      ffi.Pointer<bindings.TCOD_Random>? deletedPointer;
      var deleteCalls = 0;

      final random = internal.createTcodRandomForTest(
        seed: 123,
        algorithm: TcodRandomAlgorithm.cmwc,
        distribution: TcodRandomDistribution.gaussianRange,
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                createdPointer,
        deleteNativeRandom: (nativeRandom) {
          deleteCalls++;
          deletedPointer = nativeRandom;
        },
      );

      expect(random.algorithm, TcodRandomAlgorithm.cmwc);
      expect(random.seed, 123);
      expect(random.distribution, TcodRandomDistribution.gaussianRange);

      random.dispose();
      random.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, createdPointer.address);
    });

    test('create mapping forwards explicit config to native callbacks', () {
      bindings.TCOD_random_algo_t? capturedAlgorithm;
      int? capturedSeed;
      ({int address, TcodRandomDistribution distribution})?
      capturedDistribution;

      final random = internal.createTcodRandomForTest(
        seed: 12345,
        algorithm: TcodRandomAlgorithm.cmwc,
        distribution: TcodRandomDistribution.gaussian,
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) {
              capturedAlgorithm = algorithm;
              capturedSeed = seed;
              return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC03);
            },
        deleteNativeRandom: (_) {},
        setNativeRandomDistribution: (nativeRandom, distribution) {
          capturedDistribution = (
            address: nativeRandom.address,
            distribution: distribution,
          );
        },
      );

      expect(random.algorithm, TcodRandomAlgorithm.cmwc);
      expect(random.seed, 12345);
      expect(random.distribution, TcodRandomDistribution.gaussian);
      expect(capturedAlgorithm, bindings.TCOD_random_algo_t.TCOD_RNG_CMWC);
      expect(capturedSeed, 12345);
      expect(capturedDistribution, (
        address: 0xC03,
        distribution: TcodRandomDistribution.gaussian,
      ));
    });

    test('default create path skips distribution callback', () {
      var distributionCalls = 0;

      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC04),
        deleteNativeRandom: (_) {},
        setNativeRandomDistribution: (_, _) {
          distributionCalls++;
        },
      );

      expect(random.algorithm, TcodRandomAlgorithm.mersenneTwister);
      expect(random.seed, isNull);
      expect(random.distribution, isNull);
      expect(distributionCalls, 0);
    });

    test(
      'nextInt routes through the injected callback and returns a sample',
      () {
        ({int min, int max})? capturedRange;
        final random = internal.createTcodRandomForTest(
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                  ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC041),
          deleteNativeRandom: (_) {},
          nextNativeRandomInt: (min, max) {
            capturedRange = (min: min, max: max);
            return 17;
          },
        );

        expect(random.nextInt(-2, 9), 17);
        expect(capturedRange, (min: -2, max: 9));
      },
    );

    test(
      'nextDouble routes through the injected callback and returns a sample',
      () {
        ({double min, double max})? capturedRange;
        final random = internal.createTcodRandomForTest(
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                  ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC042),
          deleteNativeRandom: (_) {},
          nextNativeRandomDouble: (min, max) {
            capturedRange = (min: min, max: max);
            return 3.5;
          },
        );

        expect(random.nextDouble(-1.25, 8.75), 3.5);
        expect(capturedRange, (min: -1.25, max: 8.75));
      },
    );

    test('saveState and restoreState route through native callbacks', () {
      final randomPointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xC047,
      );
      final statePointer = ffi.Pointer<bindings.TCOD_Random>.fromAddress(
        0xC048,
      );
      ({int randomAddress, int stateAddress})? capturedRestore;
      final deletedAddresses = <int>[];

      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                randomPointer,
        deleteNativeRandom: (nativeRandom) {
          deletedAddresses.add(nativeRandom.address);
        },
        saveNativeRandomState: (nativeRandom) {
          expect(nativeRandom.address, randomPointer.address);
          return statePointer;
        },
        restoreNativeRandomState: (nativeRandom, nativeRandomState) {
          capturedRestore = (
            randomAddress: nativeRandom.address,
            stateAddress: nativeRandomState.address,
          );
        },
      );

      final state = random.saveState();
      random.restoreState(state);
      state.dispose();
      random.dispose();

      expect(capturedRestore, (randomAddress: 0xC047, stateAddress: 0xC048));
      expect(deletedAddresses, <int>[0xC048, 0xC047]);
    });

    test('restoreState rejects disposed state before native callback', () {
      var restoreCalls = 0;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC049),
        deleteNativeRandom: (_) {},
        restoreNativeRandomState: (_, _) {
          restoreCalls++;
        },
      );
      final state = random.saveState()..dispose();

      expect(
        () => random.restoreState(state),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandomState',
              )
              .having((error) => error.operation, 'operation', 'restoreState'),
        ),
      );
      expect(restoreCalls, 0);
    });

    test(
      'nextFloat routes through the injected callback and returns a sample',
      () {
        ({double min, double max})? capturedRange;
        final random = internal.createTcodRandomForTest(
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                  ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC04A),
          deleteNativeRandom: (_) {},
          nextNativeRandomFloat: (min, max) {
            capturedRange = (min: min, max: max);
            return 1.25;
          },
        );

        expect(random.nextFloat(-2.5, 4.5), 1.25);
        expect(capturedRange, (min: -2.5, max: 4.5));
      },
    );

    test('mean sampling methods route through injected callbacks', () {
      ({int min, int max, int mean})? capturedIntMean;
      ({double min, double max, double mean})? capturedFloatMean;
      ({double min, double max, double mean})? capturedDoubleMean;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC04B),
        deleteNativeRandom: (_) {},
        nextNativeRandomIntMean: (min, max, mean) {
          capturedIntMean = (min: min, max: max, mean: mean);
          return 5;
        },
        nextNativeRandomFloatMean: (min, max, mean) {
          capturedFloatMean = (min: min, max: max, mean: mean);
          return 2.25;
        },
        nextNativeRandomDoubleMean: (min, max, mean) {
          capturedDoubleMean = (min: min, max: max, mean: mean);
          return 3.75;
        },
      );

      expect(random.nextIntMean(1, 9, 4), 5);
      expect(random.nextFloatMean(-2, 6, 1.5), 2.25);
      expect(random.nextDoubleMean(-4, 8, 2.5), 3.75);
      expect(capturedIntMean, (min: 1, max: 9, mean: 4));
      expect(capturedFloatMean, (min: -2.0, max: 6.0, mean: 1.5));
      expect(capturedDoubleMean, (min: -4.0, max: 8.0, mean: 2.5));
    });

    test('dice methods route through injected callbacks', () {
      TcodRandomDice? capturedDice;
      String? capturedExpression;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC04C),
        deleteNativeRandom: (_) {},
        rollNativeRandomDice: (dice) {
          capturedDice = dice;
          return 8;
        },
        rollNativeRandomDiceString: (expression) {
          capturedExpression = expression;
          return 11;
        },
      );
      final dice = TcodRandomDice(
        rolls: 2,
        faces: 6,
        multiplier: 1.5,
        addSub: 1,
      );

      expect(random.rollDice(dice), 8);
      expect(random.rollDiceString('2d6+1'), 11);
      expect(capturedDice, same(dice));
      expect(capturedExpression, '2d6+1');
    });

    test('nextInt allows equal bounds and forwards them unchanged', () {
      ({int min, int max})? capturedRange;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC043),
        deleteNativeRandom: (_) {},
        nextNativeRandomInt: (min, max) {
          capturedRange = (min: min, max: max);
          return min;
        },
      );

      expect(random.nextInt(4, 4), 4);
      expect(capturedRange, (min: 4, max: 4));
    });

    test('nextDouble allows equal bounds and forwards them unchanged', () {
      ({double min, double max})? capturedRange;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC044),
        deleteNativeRandom: (_) {},
        nextNativeRandomDouble: (min, max) {
          capturedRange = (min: min, max: max);
          return min;
        },
      );

      expect(random.nextDouble(2.5, 2.5), 2.5);
      expect(capturedRange, (min: 2.5, max: 2.5));
    });

    test('rejects invalid seed values before native callbacks', () {
      var createCalls = 0;
      var distributionCalls = 0;

      expect(
        () => internal.createTcodRandomForTest(
          seed: -1,
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) {
                createCalls++;
                return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC05);
              },
          deleteNativeRandom: (_) {},
          setNativeRandomDistribution: (_, _) {
            distributionCalls++;
          },
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'seed'),
        ),
      );

      expect(
        () => internal.createTcodRandomForTest(
          seed: 0x100000000,
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) {
                createCalls++;
                return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC06);
              },
          deleteNativeRandom: (_) {},
          setNativeRandomDistribution: (_, _) {
            distributionCalls++;
          },
        ),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'seed'),
        ),
      );

      expect(createCalls, 0);
      expect(distributionCalls, 0);
    });

    test('nextInt rejects min greater than max before callback routing', () {
      var callbackCalls = 0;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC045),
        deleteNativeRandom: (_) {},
        nextNativeRandomInt: (min, max) {
          callbackCalls++;
          return 0;
        },
      );

      expect(
        () => random.nextInt(10, 9),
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
      expect(callbackCalls, 0);
    });

    test('nextDouble rejects min greater than max before callback routing', () {
      var callbackCalls = 0;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC046),
        deleteNativeRandom: (_) {},
        nextNativeRandomDouble: (min, max) {
          callbackCalls++;
          return 0;
        },
      );

      expect(
        () => random.nextDouble(10, 9),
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
      expect(callbackCalls, 0);
    });

    test('mean methods reject mean outside range before callback routing', () {
      var callbackCalls = 0;
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC04D),
        deleteNativeRandom: (_) {},
        nextNativeRandomDoubleMean: (min, max, mean) {
          callbackCalls++;
          return 0;
        },
      );

      expect(
        () => random.nextDoubleMean(1, 2, 3),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'mean')
              .having(
                (error) => error.message,
                'message',
                'must be between min and max',
              ),
        ),
      );
      expect(callbackCalls, 0);
    });

    test('dice value constructor validates obvious invalid values', () {
      expect(
        () => TcodRandomDice(rolls: 0, faces: 6),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'rolls'),
        ),
      );
      expect(
        () => TcodRandomDice(rolls: 1, faces: 0),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'faces'),
        ),
      );
      expect(
        () => TcodRandomDice(rolls: 1, faces: 6, multiplier: double.nan),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'multiplier',
          ),
        ),
      );
    });

    test(
      'internal handle helper returns the native pointer for a live RNG',
      () {
        final random = internal.createTcodRandomForTest(
          createNativeRandom:
              ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                  ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC07),
          deleteNativeRandom: (_) {},
        );

        final handle = internal.nativeRandomHandleForOperation(
          random,
          operation: 'sample',
        );

        expect(handle.address, 0xC07);
      },
    );

    test('internal handle helper throws after dispose', () {
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC08),
        deleteNativeRandom: (_) {},
      );

      random.dispose();

      expect(
        () => internal.nativeRandomHandleForOperation(
          random,
          operation: 'sample',
        ),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandom',
              )
              .having((error) => error.operation, 'operation', 'sample'),
        ),
      );
    });

    test('nextInt throws after dispose', () {
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC09),
        deleteNativeRandom: (_) {},
        nextNativeRandomInt: (min, max) => min,
      );

      random.dispose();

      expect(
        () => random.nextInt(1, 2),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandom',
              )
              .having((error) => error.operation, 'operation', 'nextInt'),
        ),
      );
    });

    test('nextDouble throws after dispose', () {
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC0A),
        deleteNativeRandom: (_) {},
        nextNativeRandomDouble: (min, max) => min,
      );

      random.dispose();

      expect(
        () => random.nextDouble(1, 2),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandom',
              )
              .having((error) => error.operation, 'operation', 'nextDouble'),
        ),
      );
    });

    test('new sampling methods throw after dispose', () {
      final random = internal.createTcodRandomForTest(
        createNativeRandom:
            ({required bindings.TCOD_random_algo_t algorithm, int? seed}) =>
                ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xC0B),
        deleteNativeRandom: (_) {},
      );

      random.dispose();

      expect(
        () => random.nextFloat(1, 2),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandom',
              )
              .having((error) => error.operation, 'operation', 'nextFloat'),
        ),
      );
      expect(
        () => random.rollDice(TcodRandomDice(rolls: 1, faces: 6)),
        throwsA(
          isA<TcodDisposedException>()
              .having(
                (error) => error.resourceType,
                'resourceType',
                'TcodRandom',
              )
              .having((error) => error.operation, 'operation', 'rollDice'),
        ),
      );
    });
  });
}
