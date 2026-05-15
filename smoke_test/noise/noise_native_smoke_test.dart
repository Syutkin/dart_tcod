import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _seed = 0xA13E;

void main() {
  group(
    'native noise smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('simple noise samples are deterministic for a fixed seed', () {
        _configureNativeRuntime();

        final first = _sampleNoiseGrid(TcodNoiseImplementation.simple);
        final second = _sampleNoiseGrid(TcodNoiseImplementation.simple);

        expect(second, first);
        expect(first.every((value) => value.isFinite), isTrue);
      });

      test('fBm and turbulence samples are deterministic for a fixed seed', () {
        _configureNativeRuntime();

        final firstFbm = _sampleNoiseGrid(TcodNoiseImplementation.fbm);
        final secondFbm = _sampleNoiseGrid(TcodNoiseImplementation.fbm);
        final firstTurbulence = _sampleNoiseGrid(
          TcodNoiseImplementation.turbulence,
        );
        final secondTurbulence = _sampleNoiseGrid(
          TcodNoiseImplementation.turbulence,
        );

        expect(secondFbm, firstFbm);
        expect(secondTurbulence, firstTurbulence);
        expect(firstFbm.every((value) => value.isFinite), isTrue);
        expect(firstTurbulence.every((value) => value.isFinite), isTrue);
      });

      test('algorithm changes keep sampling operational', () {
        _configureNativeRuntime();
        TcodNoise? noise;

        try {
          noise = TcodNoise.create(dimensions: 3, seed: _seed);

          for (final algorithm in TcodNoiseAlgorithm.values) {
            noise.algorithm = algorithm;
            final value = noise.getPoint(x: 0.25, y: 0.5, z: 0.75);
            expect(value.isFinite, isTrue);
          }
        } finally {
          noise?.dispose();
        }
      });

      test('2D grid sampling matches scalar samples', () {
        _configureNativeRuntime();

        for (final implementation in TcodNoiseImplementation.values) {
          final grid = _sampleNoiseGrid2D(implementation);
          final scalar = _sampleNoiseGrid(implementation);

          expect(grid, hasLength(3));
          expect(grid.every((column) => column.length == 3), isTrue);
          for (var x = 0; x < 3; x += 1) {
            for (var y = 0; y < 3; y += 1) {
              expect(grid[x][y], closeTo(scalar[y * 3 + x], 0.000001));
            }
          }
        }
      });
    },
  );
}

void _configureNativeRuntime() {
  final environment = resolveSmokeEnvironment();
  final dynamicLibrary = ffi.DynamicLibrary.open(
    environment.host.packagedLibraryPath,
  );

  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.createTcodLibraryForTest(dynamicLibrary),
  );
}

List<double> _sampleNoiseGrid(TcodNoiseImplementation implementation) {
  TcodNoise? noise;
  try {
    noise = TcodNoise.create(
      dimensions: 2,
      seed: _seed,
      implementation: implementation,
      octaves: 4,
    );
    noise.algorithm = TcodNoiseAlgorithm.simplex;
    return <double>[
      for (var y = 0; y < 3; y += 1)
        for (var x = 0; x < 3; x += 1) noise.getPoint(x: x / 3, y: y / 3),
    ];
  } finally {
    noise?.dispose();
  }
}

List<List<double>> _sampleNoiseGrid2D(TcodNoiseImplementation implementation) {
  TcodNoise? noise;
  try {
    noise = TcodNoise.create(
      dimensions: 2,
      seed: _seed,
      implementation: implementation,
      octaves: 4,
    );
    noise.algorithm = TcodNoiseAlgorithm.simplex;
    return noise.sampleGrid2D(width: 3, height: 3, stepX: 1 / 3, stepY: 1 / 3);
  } finally {
    noise?.dispose();
  }
}
