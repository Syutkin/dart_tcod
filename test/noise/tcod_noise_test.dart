import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/noise/src/tcod_noise.dart' as internal;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as random_internal;
import 'package:test/test.dart';

void main() {
  group('TcodNoise', () {
    test('is available from the public package entrypoint', () {
      expect(TcodNoiseAlgorithm.simplex.name, 'simplex');
      expect(TcodNoiseImplementation.fbm.name, 'fbm');
    });

    test('creation stores configuration and initializes native type', () {
      final nativeNoise = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xA01);
      ({int dimensions, double hurst, double lacunarity, int randomAddress})?
      createArgs;
      ({int address, TcodNoiseAlgorithm algorithm})? typeArgs;
      ffi.Pointer<bindings.TCOD_Noise>? deletedNoise;

      final noise = internal.createTcodNoiseForTest(
        dimensions: 3,
        algorithm: TcodNoiseAlgorithm.perlin,
        implementation: TcodNoiseImplementation.turbulence,
        hurst: 0.75,
        lacunarity: 2.5,
        octaves: 5,
        nativeRandom: ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xB01),
        createNativeNoise:
            ({
              required dimensions,
              required hurst,
              required lacunarity,
              required random,
            }) {
              createArgs = (
                dimensions: dimensions,
                hurst: hurst,
                lacunarity: lacunarity,
                randomAddress: random.address,
              );
              return nativeNoise;
            },
        deleteNativeNoise: (nativeNoise) {
          deletedNoise = nativeNoise;
        },
        setNativeAlgorithm: (nativeNoise, algorithm) {
          typeArgs = (address: nativeNoise.address, algorithm: algorithm);
        },
      );

      expect(noise.dimensions, 3);
      expect(noise.hurst, 0.75);
      expect(noise.lacunarity, 2.5);
      expect(noise.algorithm, TcodNoiseAlgorithm.perlin);
      expect(noise.implementation, TcodNoiseImplementation.turbulence);
      expect(noise.octaves, 5);
      expect(createArgs, (
        dimensions: 3,
        hurst: 0.75,
        lacunarity: 2.5,
        randomAddress: 0xB01,
      ));
      expect(typeArgs, (address: 0xA01, algorithm: TcodNoiseAlgorithm.perlin));

      noise.dispose();

      expect(deletedNoise?.address, 0xA01);
    });

    test('algorithm setter routes to native state', () {
      ({int address, TcodNoiseAlgorithm algorithm})? typeArgs;
      final noise = _createNoise(
        setNativeAlgorithm: (nativeNoise, algorithm) {
          typeArgs = (address: nativeNoise.address, algorithm: algorithm);
        },
      );

      noise.algorithm = TcodNoiseAlgorithm.wavelet;

      expect(noise.algorithm, TcodNoiseAlgorithm.wavelet);
      expect(typeArgs, (
        address: _nativeNoiseAddress,
        algorithm: TcodNoiseAlgorithm.wavelet,
      ));
    });

    test('samples simple, fBm, and turbulence implementations', () {
      final simpleCalls =
          <({int address, List<double> point, Object algorithm})>[];
      final octaveCalls =
          <
            ({
              String kind,
              int address,
              List<double> point,
              double octaves,
              Object algorithm,
            })
          >[];
      final noise = _createNoise(
        dimensions: 2,
        sampleNativeNoise: (nativeNoise, point, algorithm) {
          simpleCalls.add((
            address: nativeNoise.address,
            point: point,
            algorithm: algorithm,
          ));
          return 1.25;
        },
        sampleNativeFbm: (nativeNoise, point, octaves, algorithm) {
          octaveCalls.add((
            kind: 'fbm',
            address: nativeNoise.address,
            point: point,
            octaves: octaves,
            algorithm: algorithm,
          ));
          return 2.5;
        },
        sampleNativeTurbulence: (nativeNoise, point, octaves, algorithm) {
          octaveCalls.add((
            kind: 'turbulence',
            address: nativeNoise.address,
            point: point,
            octaves: octaves,
            algorithm: algorithm,
          ));
          return 3.75;
        },
      );

      expect(noise.getPoint(x: 4, y: 5, z: 6), 1.25);
      noise
        ..implementation = TcodNoiseImplementation.fbm
        ..octaves = 6
        ..algorithm = TcodNoiseAlgorithm.perlin;
      expect(noise.getPoint(x: 1, y: 2, z: 3), 2.5);
      noise.implementation = TcodNoiseImplementation.turbulence;
      expect(noise.getPoint(x: -1, y: -2), 3.75);

      expect(simpleCalls.single.address, _nativeNoiseAddress);
      expect(simpleCalls.single.point, <double>[4, 5]);
      expect(simpleCalls.single.algorithm, TcodNoiseAlgorithm.simplex);
      expect(octaveCalls, hasLength(2));
      expect(octaveCalls[0].kind, 'fbm');
      expect(octaveCalls[0].address, _nativeNoiseAddress);
      expect(octaveCalls[0].point, <double>[1, 2]);
      expect(octaveCalls[0].octaves, 6);
      expect(octaveCalls[0].algorithm, TcodNoiseAlgorithm.perlin);
      expect(octaveCalls[1].kind, 'turbulence');
      expect(octaveCalls[1].address, _nativeNoiseAddress);
      expect(octaveCalls[1].point, <double>[-1, -2]);
      expect(octaveCalls[1].octaves, 6);
      expect(octaveCalls[1].algorithm, TcodNoiseAlgorithm.perlin);
    });

    test(
      'samples 2D grids for simple, fBm, and turbulence implementations',
      () {
        final simpleGridCalls =
            <
              ({
                int address,
                int width,
                int height,
                double originX,
                double originY,
                double stepX,
                double stepY,
                Object algorithm,
              })
            >[];
        final octaveGridCalls =
            <
              ({
                String kind,
                int address,
                int width,
                int height,
                double originX,
                double originY,
                double stepX,
                double stepY,
                double octaves,
                Object algorithm,
              })
            >[];
        final noise = _createNoise(
          dimensions: 2,
          sampleNativeGrid2D:
              (
                nativeNoise, {
                required width,
                required height,
                required originX,
                required originY,
                required stepX,
                required stepY,
                required algorithm,
              }) {
                simpleGridCalls.add((
                  address: nativeNoise.address,
                  width: width,
                  height: height,
                  originX: originX,
                  originY: originY,
                  stepX: stepX,
                  stepY: stepY,
                  algorithm: algorithm,
                ));
                return <double>[1, 2, 3, 4, 5, 6];
              },
          sampleNativeFbmGrid2D:
              (
                nativeNoise, {
                required width,
                required height,
                required originX,
                required originY,
                required stepX,
                required stepY,
                required octaves,
                required algorithm,
              }) {
                octaveGridCalls.add((
                  kind: 'fbm',
                  address: nativeNoise.address,
                  width: width,
                  height: height,
                  originX: originX,
                  originY: originY,
                  stepX: stepX,
                  stepY: stepY,
                  octaves: octaves,
                  algorithm: algorithm,
                ));
                return <double>[7, 8];
              },
          sampleNativeTurbulenceGrid2D:
              (
                nativeNoise, {
                required width,
                required height,
                required originX,
                required originY,
                required stepX,
                required stepY,
                required octaves,
                required algorithm,
              }) {
                octaveGridCalls.add((
                  kind: 'turbulence',
                  address: nativeNoise.address,
                  width: width,
                  height: height,
                  originX: originX,
                  originY: originY,
                  stepX: stepX,
                  stepY: stepY,
                  octaves: octaves,
                  algorithm: algorithm,
                ));
                return <double>[9];
              },
        );

        expect(
          noise.sampleGrid2D(
            width: 2,
            height: 3,
            originX: 10,
            originY: 20,
            stepX: 0.5,
            stepY: 2,
          ),
          <List<double>>[
            <double>[1, 2, 3],
            <double>[4, 5, 6],
          ],
        );
        noise
          ..implementation = TcodNoiseImplementation.fbm
          ..octaves = 6
          ..algorithm = TcodNoiseAlgorithm.perlin;
        expect(noise.sampleGrid2D(width: 1, height: 2), <List<double>>[
          <double>[7, 8],
        ]);
        noise.implementation = TcodNoiseImplementation.turbulence;
        expect(noise.sampleGrid2D(width: 1, height: 1), <List<double>>[
          <double>[9],
        ]);

        expect(simpleGridCalls.single, (
          address: _nativeNoiseAddress,
          width: 2,
          height: 3,
          originX: 10.0,
          originY: 20.0,
          stepX: 0.5,
          stepY: 2.0,
          algorithm: TcodNoiseAlgorithm.simplex,
        ));
        expect(octaveGridCalls, hasLength(2));
        expect(octaveGridCalls[0].kind, 'fbm');
        expect(octaveGridCalls[0].octaves, 6);
        expect(octaveGridCalls[0].algorithm, TcodNoiseAlgorithm.perlin);
        expect(octaveGridCalls[1].kind, 'turbulence');
        expect(octaveGridCalls[1].octaves, 6);
        expect(octaveGridCalls[1].algorithm, TcodNoiseAlgorithm.perlin);
      },
    );

    test('validates construction and sampling input', () {
      expect(() => _createNoise(dimensions: 0), throwsRangeError);
      expect(() => _createNoise(dimensions: 5), throwsRangeError);
      expect(() => _createNoise(hurst: double.nan), throwsArgumentError);
      expect(() => _createNoise(lacunarity: 0), throwsRangeError);
      expect(() => _createNoise(octaves: double.infinity), throwsArgumentError);

      final noise = _createNoise();

      expect(() => noise.octaves = 0, throwsRangeError);
      expect(() => noise.getPoint(x: double.nan), throwsArgumentError);
      expect(() => noise.sampleGrid2D(width: 0, height: 1), throwsRangeError);
      expect(() => noise.sampleGrid2D(width: 1, height: 0), throwsRangeError);
      expect(
        () => noise.sampleGrid2D(width: 1, height: 1, originX: double.nan),
        throwsArgumentError,
      );
      expect(
        () => _createNoise(dimensions: 3).sampleGrid2D(width: 1, height: 1),
        throwsStateError,
      );
    });

    test('rejects seed and random together before loading native runtime', () {
      final random = _createRandom();
      try {
        expect(
          () => TcodNoise.create(dimensions: 2, seed: 123, random: random),
          throwsArgumentError,
        );
      } finally {
        random.dispose();
      }
    });

    test('checks borrowed random lifetime', () {
      final random = _createRandom();
      final noise = _createNoise(random: random);

      random.dispose();

      expect(() => noise.getPoint(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => noise.sampleGrid2D(width: 1, height: 1),
        throwsA(isA<TcodDisposedException>()),
      );
      noise.dispose();
    });

    test('checks disposed noise lifetime', () {
      final noise = _createNoise();

      noise.dispose();

      expect(() => noise.getPoint(), throwsA(isA<TcodDisposedException>()));
      expect(
        () => noise.sampleGrid2D(width: 1, height: 1),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => noise.algorithm = TcodNoiseAlgorithm.perlin,
        throwsA(isA<TcodDisposedException>()),
      );
    });
  });
}

const _nativeNoiseAddress = 0xA11;

TcodNoise _createNoise({
  int dimensions = 2,
  TcodNoiseAlgorithm algorithm = TcodNoiseAlgorithm.simplex,
  TcodNoiseImplementation implementation = TcodNoiseImplementation.simple,
  double hurst = 0.5,
  double lacunarity = 2,
  double octaves = 4,
  TcodRandom? random,
  internal.SetNativeNoiseAlgorithmCallback setNativeAlgorithm =
      _noopSetNativeAlgorithm,
  internal.SampleNativeNoiseCallback sampleNativeNoise = _noopSampleNativeNoise,
  internal.SampleNativeNoiseOctavesCallback sampleNativeFbm =
      _noopSampleNativeFbm,
  internal.SampleNativeNoiseOctavesCallback sampleNativeTurbulence =
      _noopSampleNativeFbm,
  internal.SampleNativeNoiseGrid2DCallback sampleNativeGrid2D =
      _noopSampleNativeGrid2D,
  internal.SampleNativeNoiseGrid2DOctavesCallback sampleNativeFbmGrid2D =
      _noopSampleNativeFbmGrid2D,
  internal.SampleNativeNoiseGrid2DOctavesCallback sampleNativeTurbulenceGrid2D =
      _noopSampleNativeFbmGrid2D,
}) {
  return internal.createTcodNoiseForTest(
    dimensions: dimensions,
    algorithm: algorithm,
    implementation: implementation,
    hurst: hurst,
    lacunarity: lacunarity,
    octaves: octaves,
    random: random,
    createNativeNoise:
        ({
          required dimensions,
          required hurst,
          required lacunarity,
          required random,
        }) {
          return ffi.Pointer<bindings.TCOD_Noise>.fromAddress(
            _nativeNoiseAddress,
          );
        },
    deleteNativeNoise: (_) {},
    setNativeAlgorithm: setNativeAlgorithm,
    sampleNativeNoise: sampleNativeNoise,
    sampleNativeFbm: sampleNativeFbm,
    sampleNativeTurbulence: sampleNativeTurbulence,
    sampleNativeGrid2D: sampleNativeGrid2D,
    sampleNativeFbmGrid2D: sampleNativeFbmGrid2D,
    sampleNativeTurbulenceGrid2D: sampleNativeTurbulenceGrid2D,
  );
}

TcodRandom _createRandom() {
  return random_internal.createTcodRandomForTest(
    createNativeRandom: ({required algorithm, seed}) {
      return ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xB11);
    },
    deleteNativeRandom: (_) {},
  );
}

void _noopSetNativeAlgorithm(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
  TcodNoiseAlgorithm algorithm,
) {}

double _noopSampleNativeNoise(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
  List<double> point,
  TcodNoiseAlgorithm algorithm,
) {
  return 0;
}

double _noopSampleNativeFbm(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
  List<double> point,
  double octaves,
  TcodNoiseAlgorithm algorithm,
) {
  return 0;
}

List<double> _noopSampleNativeGrid2D(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise, {
  required int width,
  required int height,
  required double originX,
  required double originY,
  required double stepX,
  required double stepY,
  required TcodNoiseAlgorithm algorithm,
}) {
  return List<double>.filled(width * height, 0);
}

List<double> _noopSampleNativeFbmGrid2D(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise, {
  required int width,
  required int height,
  required double originX,
  required double originY,
  required double stepX,
  required double stepY,
  required double octaves,
  required TcodNoiseAlgorithm algorithm,
}) {
  return List<double>.filled(width * height, 0);
}
