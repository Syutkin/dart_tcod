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
        setNativeRandomDistribution: (_, __) {
          distributionCalls++;
        },
      );

      expect(random.algorithm, TcodRandomAlgorithm.mersenneTwister);
      expect(random.seed, isNull);
      expect(random.distribution, isNull);
      expect(distributionCalls, 0);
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
          setNativeRandomDistribution: (_, __) {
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
          setNativeRandomDistribution: (_, __) {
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
  });
}
