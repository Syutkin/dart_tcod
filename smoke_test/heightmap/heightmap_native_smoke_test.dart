import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _seed = 0x1414;

void main() {
  group(
    'native heightmap smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('creates a sized heightmap and performs cell queries', () {
        _configureNativeRuntime();

        final heightmap = TcodHeightmap.create(width: 4, height: 3);
        addTearDown(heightmap.dispose);

        expect(heightmap.width, 4);
        expect(heightmap.height, 3);
        expect(heightmap.cellCount, 12);

        heightmap.clear();
        expect(heightmap.getMinMax(), (min: 0.0, max: 0.0));
        expect(heightmap.countCells(min: 0, max: 0), 12);
        expect(heightmap.hasLandOnBorder(), isFalse);

        heightmap.setValue(1, 1, 4);
        heightmap.setValue(2, 1, 2);
        expect(heightmap.getValue(1, 1), closeTo(4, 0.000001));
        expect(heightmap.getInterpolatedValue(1, 1), closeTo(4, 0.000001));

        final minMax = heightmap.getMinMax();
        expect(minMax.min, closeTo(0, 0.000001));
        expect(minMax.max, closeTo(4, 0.000001));
        expect(heightmap.countCells(min: 1, max: 4), 2);
        expect(heightmap.hasLandOnBorder(), isFalse);

        heightmap.setValue(0, 0, 1);
        expect(heightmap.hasLandOnBorder(), isTrue);

        final slope = heightmap.getSlope(1, 1);
        final normal = heightmap.getNormal(1, 1);
        expect(slope.isFinite, isTrue);
        expect(normal.x.isFinite, isTrue);
        expect(normal.y.isFinite, isTrue);
        expect(normal.z.isFinite, isTrue);
      });

      test('transforms, copies, and combines maps', () {
        _configureNativeRuntime();

        final source = TcodHeightmap.create(width: 3, height: 2);
        final copy = TcodHeightmap.create(width: 3, height: 2);
        final other = TcodHeightmap.create(width: 3, height: 2);
        final output = TcodHeightmap.create(width: 3, height: 2);
        addTearDown(source.dispose);
        addTearDown(copy.dispose);
        addTearDown(other.dispose);
        addTearDown(output.dispose);

        source.clear();
        source.setValue(0, 0, 1);
        source.setValue(1, 0, 3);
        copy.copyFrom(source);
        expect(copy.getValue(0, 0), closeTo(1, 0.000001));
        expect(copy.getValue(1, 0), closeTo(3, 0.000001));

        copy.add(2);
        copy.scale(0.5);
        expect(copy.getValue(0, 0), closeTo(1.5, 0.000001));
        expect(copy.getValue(1, 0), closeTo(2.5, 0.000001));

        copy.clamp(min: 2, max: 2.25);
        expect(copy.getValue(0, 0), closeTo(2, 0.000001));
        expect(copy.getValue(1, 0), closeTo(2.25, 0.000001));

        copy.normalize(min: -1, max: 1);
        final normalized = copy.getMinMax();
        expect(normalized.min, closeTo(-1, 0.000001));
        expect(normalized.max, closeTo(1, 0.000001));

        source.clear();
        source.add(2);
        other.clear();
        other.add(3);

        source.addHeightmap(other, output: output);
        expect(output.getValue(0, 0), closeTo(5, 0.000001));

        source.multiplyHeightmap(other, output: output);
        expect(output.getValue(0, 0), closeTo(6, 0.000001));

        source.lerpHeightmap(other, output: output, coefficient: 0.5);
        expect(output.getValue(0, 0), closeTo(2.5, 0.000001));
      });

      test('terrain and filtering operations keep values finite', () {
        _configureNativeRuntime();

        final heightmap = TcodHeightmap.create(width: 16, height: 16);
        addTearDown(heightmap.dispose);

        heightmap.clear();
        heightmap.addHill(x: 8, y: 8, radius: 5, height: 10);
        expect(heightmap.getMinMax().max, greaterThan(0));

        heightmap.digHill(x: 8, y: 8, radius: 2, height: 2);
        heightmap.digBezier(
          <({int x, int y})>[
            (x: 1, y: 1),
            (x: 5, y: 2),
            (x: 10, y: 13),
            (x: 14, y: 14),
          ],
          startRadius: 1,
          startDepth: 1,
          endRadius: 2,
          endDepth: 2,
        );
        heightmap.kernelTransform(
          <({int dx, int dy, double weight})>[
            (dx: 0, dy: 0, weight: 0.5),
            (dx: 1, dy: 0, weight: 0.25),
            (dx: 0, dy: 1, weight: 0.25),
          ],
          minLevel: -100,
          maxLevel: 100,
        );

        final minMax = heightmap.getMinMax();
        expect(minMax.min.isFinite, isTrue);
        expect(minMax.max.isFinite, isTrue);
        expect(minMax.max, greaterThanOrEqualTo(minMax.min));
      });

      test('random and noise backed generation is deterministic by seed', () {
        _configureNativeRuntime();

        final first = _generatedSignature(_seed);
        final second = _generatedSignature(_seed);

        expect(second, first);
        expect(first.every((value) => value.isFinite), isTrue);
        expect(first.toSet(), hasLength(greaterThan(1)));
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

List<double> _generatedSignature(int seed) {
  TcodHeightmap? heightmap;
  TcodRandom? random;
  TcodNoise? noise;

  try {
    heightmap = TcodHeightmap.create(width: 17, height: 17);
    random = TcodRandom.create(seed: seed);
    noise = TcodNoise.create(dimensions: 2, seed: seed);

    heightmap.midPointDisplacement(random: random, roughness: 0.75);
    heightmap.rainErosion(
      dropCount: 80,
      erosionCoefficient: 0.05,
      sedimentationCoefficient: 0.03,
      random: random,
    );
    heightmap.addVoronoi(
      pointCount: 8,
      coefficients: <double>[0.6, 0.3],
      random: random,
    );
    heightmap.addFbm(
      noise,
      mulX: 0.12,
      mulY: 0.12,
      octaves: 3,
      delta: 0.1,
      scale: 0.4,
    );
    heightmap.scaleFbm(
      noise,
      mulX: 0.08,
      mulY: 0.08,
      octaves: 3,
      delta: 0.8,
      scale: 0.2,
    );

    final minMax = heightmap.getMinMax();
    return <double>[
      _roundSignatureValue(minMax.min),
      _roundSignatureValue(minMax.max),
      for (final point in _signaturePoints)
        _roundSignatureValue(heightmap.getValue(point.x, point.y)),
    ];
  } finally {
    noise?.dispose();
    random?.dispose();
    heightmap?.dispose();
  }
}

const _signaturePoints = <({int x, int y})>[
  (x: 0, y: 0),
  (x: 4, y: 3),
  (x: 8, y: 8),
  (x: 12, y: 14),
  (x: 16, y: 16),
];

double _roundSignatureValue(double value) {
  return double.parse(value.toStringAsFixed(6));
}
