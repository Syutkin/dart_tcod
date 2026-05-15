import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/heightmap/src/tcod_heightmap.dart' as internal;
import 'package:dart_tcod/src/noise/src/tcod_noise.dart' as noise_internal;
import 'package:dart_tcod/src/random/src/tcod_random.dart' as random_internal;
import 'package:test/test.dart';

void main() {
  group('TcodHeightmap', () {
    test('is available from the public package entrypoint', () {
      final heightmap = _createHeightmap(width: 10, height: 8);

      expect(heightmap, isA<TcodHeightmap>());
      expect(heightmap.width, 10);
      expect(heightmap.height, 8);
      expect(heightmap.cellCount, 80);

      heightmap.dispose();
    });

    test('test seam preserves dimensions and dispose calls cleanup once', () {
      final pointer = ffi.Pointer<bindings.TCOD_heightmap_t>.fromAddress(0xA10);
      ffi.Pointer<bindings.TCOD_heightmap_t>? deletedPointer;
      var deleteCalls = 0;

      final heightmap = internal.createTcodHeightmapForTest(
        width: 12,
        height: 9,
        createNativeHeightmap: ({required width, required height}) {
          expect(width, 12);
          expect(height, 9);
          return pointer;
        },
        deleteNativeHeightmap: (nativeHeightmap) {
          deleteCalls++;
          deletedPointer = nativeHeightmap;
        },
      );

      heightmap.dispose();
      heightmap.dispose();

      expect(deleteCalls, 1);
      expect(deletedPointer?.address, 0xA10);
    });

    test('rejects invalid dimensions before native creation', () {
      var createCalls = 0;

      expect(() => _createHeightmap(width: 0), throwsRangeError);
      expect(() => _createHeightmap(height: -1), throwsRangeError);
      expect(createCalls, 0);

      expect(
        () => internal.createTcodHeightmapForTest(
          width: 0,
          height: 4,
          createNativeHeightmap: ({required width, required height}) {
            createCalls++;
            return ffi.Pointer<bindings.TCOD_heightmap_t>.fromAddress(0xA11);
          },
          deleteNativeHeightmap: (_) {},
        ),
        throwsRangeError,
      );
      expect(createCalls, 0);
    });

    test('routes representative queries and cell writes', () {
      ({int x, int y})? capturedGetValue;
      ({int x, int y, double value})? capturedSetValue;
      ({double x, double y})? capturedInterpolated;
      ({int x, int y})? capturedSlope;
      ({double x, double y, double waterLevel})? capturedNormal;
      ({double min, double max})? capturedCount;
      double? capturedBorderWaterLevel;

      final heightmap = _createHeightmap(
        getValue: (x, y) {
          capturedGetValue = (x: x, y: y);
          return 1.25;
        },
        setValue: (x, y, value) {
          capturedSetValue = (x: x, y: y, value: value);
        },
        getInterpolatedValue: (x, y) {
          capturedInterpolated = (x: x, y: y);
          return 2.5;
        },
        getSlope: (x, y) {
          capturedSlope = (x: x, y: y);
          return 3.75;
        },
        getNormal: (x, y, {required waterLevel}) {
          capturedNormal = (x: x, y: y, waterLevel: waterLevel);
          return (x: 0.1, y: 0.2, z: 0.3);
        },
        getMinMax: () => (min: -1, max: 1),
        countCells: ({required min, required max}) {
          capturedCount = (min: min, max: max);
          return 6;
        },
        hasLandOnBorder: ({required waterLevel}) {
          capturedBorderWaterLevel = waterLevel;
          return true;
        },
      );

      expect(heightmap.getValue(2, 3), 1.25);
      heightmap.setValue(1, 4, 9.5);
      expect(heightmap.getInterpolatedValue(1.25, 2.5), 2.5);
      expect(heightmap.getSlope(5, 4), 3.75);
      expect(heightmap.getNormal(1, 2, waterLevel: 0.5), (
        x: 0.1,
        y: 0.2,
        z: 0.3,
      ));
      expect(heightmap.getMinMax(), (min: -1.0, max: 1.0));
      expect(heightmap.countCells(min: 0.25, max: 0.75), 6);
      expect(heightmap.hasLandOnBorder(waterLevel: 0.4), isTrue);

      expect(capturedGetValue, (x: 2, y: 3));
      expect(capturedSetValue, (x: 1, y: 4, value: 9.5));
      expect(capturedInterpolated, (x: 1.25, y: 2.5));
      expect(capturedSlope, (x: 5, y: 4));
      expect(capturedNormal, (x: 1.0, y: 2.0, waterLevel: 0.5));
      expect(capturedCount, (min: 0.25, max: 0.75));
      expect(capturedBorderWaterLevel, 0.4);

      heightmap.dispose();
    });

    test('routes transforms, combinations, and generation helpers', () {
      final calls = <Object>[];
      final heightmap = _createHeightmap(
        clear: () => calls.add('clear'),
        add: (value) => calls.add((kind: 'add', value: value)),
        scale: (value) => calls.add((kind: 'scale', value: value)),
        clamp: ({required min, required max}) =>
            calls.add((kind: 'clamp', min: min, max: max)),
        normalize: ({required min, required max}) =>
            calls.add((kind: 'normalize', min: min, max: max)),
        copyFrom: (source) => calls.add((kind: 'copy', source: source.address)),
        addHeightmap: (other, output) => calls.add((
          kind: 'addHeightmap',
          other: other.address,
          output: output.address,
        )),
        multiplyHeightmap: (other, output) => calls.add((
          kind: 'multiplyHeightmap',
          other: other.address,
          output: output.address,
        )),
        lerpHeightmap: (other, output, {required coefficient}) => calls.add((
          kind: 'lerpHeightmap',
          other: other.address,
          output: output.address,
          coefficient: coefficient,
        )),
        addHill: ({required x, required y, required radius, required height}) =>
            calls.add((
              kind: 'addHill',
              x: x,
              y: y,
              radius: radius,
              height: height,
            )),
        digHill: ({required x, required y, required radius, required height}) =>
            calls.add((
              kind: 'digHill',
              x: x,
              y: y,
              radius: radius,
              height: height,
            )),
        digBezier:
            (
              points, {
              required startRadius,
              required startDepth,
              required endRadius,
              required endDepth,
            }) => calls.add((
              kind: 'digBezier',
              points: points,
              startRadius: startRadius,
              startDepth: startDepth,
              endRadius: endRadius,
              endDepth: endDepth,
            )),
        rainErosion:
            ({
              required dropCount,
              required erosionCoefficient,
              required sedimentationCoefficient,
              required random,
            }) => calls.add((
              kind: 'rainErosion',
              dropCount: dropCount,
              erosionCoefficient: erosionCoefficient,
              sedimentationCoefficient: sedimentationCoefficient,
              random: random.address,
            )),
        kernelTransform: (kernel, {required minLevel, required maxLevel}) =>
            calls.add((
              kind: 'kernelTransform',
              kernel: kernel,
              minLevel: minLevel,
              maxLevel: maxLevel,
            )),
        addVoronoi:
            ({required pointCount, required coefficients, required random}) =>
                calls.add((
                  kind: 'addVoronoi',
                  pointCount: pointCount,
                  coefficients: coefficients,
                  random: random.address,
                )),
        midPointDisplacement: ({required random, required roughness}) =>
            calls.add((
              kind: 'midPointDisplacement',
              random: random.address,
              roughness: roughness,
            )),
        addFbm:
            (
              noise, {
              required mulX,
              required mulY,
              required addX,
              required addY,
              required octaves,
              required delta,
              required scale,
            }) => calls.add((
              kind: 'addFbm',
              noise: noise.address,
              mulX: mulX,
              mulY: mulY,
              addX: addX,
              addY: addY,
              octaves: octaves,
              delta: delta,
              scale: scale,
            )),
        scaleFbm:
            (
              noise, {
              required mulX,
              required mulY,
              required addX,
              required addY,
              required octaves,
              required delta,
              required scale,
            }) => calls.add((
              kind: 'scaleFbm',
              noise: noise.address,
              mulX: mulX,
              mulY: mulY,
              addX: addX,
              addY: addY,
              octaves: octaves,
              delta: delta,
              scale: scale,
            )),
      );
      final other = _createHeightmap(address: 0xA21);
      final output = _createHeightmap(address: 0xA22);
      final random = _createRandom();
      final noise = _createNoise();

      heightmap
        ..clear()
        ..add(1.5)
        ..scale(2.5)
        ..clamp(min: 0, max: 1)
        ..normalize(min: -1, max: 1)
        ..copyFrom(other)
        ..addHeightmap(other, output: output)
        ..multiplyHeightmap(other, output: output)
        ..lerpHeightmap(other, output: output, coefficient: 0.25)
        ..addHill(x: 1, y: 2, radius: 3, height: 4)
        ..digHill(x: 2, y: 3, radius: 4, height: -1)
        ..digBezier(
          const [(x: 0, y: 0), (x: 1, y: 2), (x: 3, y: 4), (x: 5, y: 6)],
          startRadius: 1,
          startDepth: 2,
          endRadius: 3,
          endDepth: 4,
        )
        ..rainErosion(
          dropCount: 10,
          erosionCoefficient: 0.1,
          sedimentationCoefficient: 0.2,
          random: random,
        )
        ..kernelTransform(
          const [(dx: -1, dy: 0, weight: 0.25), (dx: 1, dy: 0, weight: 0.75)],
          minLevel: 0,
          maxLevel: 1,
        )
        ..addVoronoi(
          pointCount: 5,
          coefficients: const [0.25, 0.5],
          random: random,
        )
        ..midPointDisplacement(random: random, roughness: 0.75)
        ..addFbm(
          noise,
          mulX: 1,
          mulY: 2,
          addX: 3,
          addY: 4,
          octaves: 5,
          delta: 6,
          scale: 7,
        )
        ..scaleFbm(
          noise,
          mulX: 8,
          mulY: 9,
          addX: 10,
          addY: 11,
          octaves: 12,
          delta: 13,
          scale: 14,
        );

      expect(calls.first, 'clear');
      expect(calls, contains((kind: 'copy', source: 0xA21)));
      expect(
        calls,
        contains((
          kind: 'lerpHeightmap',
          other: 0xA21,
          output: 0xA22,
          coefficient: 0.25,
        )),
      );
      expect(
        calls,
        contains((
          kind: 'rainErosion',
          dropCount: 10,
          erosionCoefficient: 0.1,
          sedimentationCoefficient: 0.2,
          random: 0xB11,
        )),
      );
      expect(
        calls,
        contains((
          kind: 'addFbm',
          noise: 0xC11,
          mulX: 1.0,
          mulY: 2.0,
          addX: 3.0,
          addY: 4.0,
          octaves: 5.0,
          delta: 6.0,
          scale: 7.0,
        )),
      );

      heightmap.dispose();
      other.dispose();
      output.dispose();
      random.dispose();
      noise.dispose();
    });

    test('validates input before callbacks route', () {
      final heightmap = _createHeightmap(width: 4, height: 3);
      final otherWrongSize = _createHeightmap(
        width: 5,
        height: 3,
        address: 0xA31,
      );
      var callbackCalls = 0;
      final guarded = _createHeightmap(
        getValue: (x, y) {
          callbackCalls++;
          return 0;
        },
        setValue: (x, y, value) {
          callbackCalls++;
        },
        add: (value) {
          callbackCalls++;
        },
        addHill: ({required x, required y, required radius, required height}) {
          callbackCalls++;
        },
        digBezier:
            (
              points, {
              required startRadius,
              required startDepth,
              required endRadius,
              required endDepth,
            }) {
              callbackCalls++;
            },
        kernelTransform: (kernel, {required minLevel, required maxLevel}) {
          callbackCalls++;
        },
        addVoronoi:
            ({required pointCount, required coefficients, required random}) {
              callbackCalls++;
            },
        addFbm:
            (
              noise, {
              required mulX,
              required mulY,
              required addX,
              required addY,
              required octaves,
              required delta,
              required scale,
            }) {
              callbackCalls++;
            },
      );

      expect(() => heightmap.getValue(-1, 0), throwsRangeError);
      expect(() => heightmap.setValue(4, 0, 1), throwsRangeError);
      expect(() => heightmap.setValue(0, 0, double.nan), throwsArgumentError);
      expect(() => guarded.getValue(-1, 0), throwsRangeError);
      expect(() => guarded.setValue(0, 0, double.nan), throwsArgumentError);
      expect(
        () => heightmap.getInterpolatedValue(double.infinity, 0),
        throwsArgumentError,
      );
      expect(() => heightmap.countCells(min: 2, max: 1), throwsArgumentError);
      expect(() => heightmap.add(double.nan), throwsArgumentError);
      expect(() => guarded.add(double.nan), throwsArgumentError);
      expect(() => heightmap.clamp(min: 1, max: 0), throwsArgumentError);
      expect(() => heightmap.copyFrom(otherWrongSize), throwsArgumentError);
      expect(
        () => heightmap.addHill(x: 0, y: 0, radius: 0, height: 1),
        throwsRangeError,
      );
      expect(
        () => guarded.addHill(x: 0, y: 0, radius: 0, height: 1),
        throwsRangeError,
      );
      expect(
        () => heightmap.digBezier(
          const [(x: 0, y: 0)],
          startRadius: 1,
          startDepth: 0,
          endRadius: 1,
          endDepth: 0,
        ),
        throwsRangeError,
      );
      expect(
        () => guarded.digBezier(
          const [(x: 0, y: 0)],
          startRadius: 1,
          startDepth: 0,
          endRadius: 1,
          endDepth: 0,
        ),
        throwsRangeError,
      );
      expect(
        () => heightmap.kernelTransform(const [], minLevel: 0, maxLevel: 1),
        throwsRangeError,
      );
      expect(
        () => guarded.kernelTransform(const [], minLevel: 0, maxLevel: 1),
        throwsRangeError,
      );
      expect(
        () => heightmap.addVoronoi(pointCount: 0, coefficients: const [1]),
        throwsRangeError,
      );
      expect(
        () => guarded.addVoronoi(pointCount: 0, coefficients: const [1]),
        throwsRangeError,
      );
      final noise = _createNoise();
      try {
        expect(() => heightmap.addFbm(noise, octaves: 0), throwsRangeError);
        expect(() => guarded.addFbm(noise, octaves: 0), throwsRangeError);
      } finally {
        noise.dispose();
      }

      expect(callbackCalls, 0);
      heightmap.dispose();
      otherWrongSize.dispose();
      guarded.dispose();
    });

    test('disposed source and output heightmaps reject combinations', () {
      final heightmap = _createHeightmap();
      final source = _createHeightmap(address: 0xA41);
      final other = _createHeightmap(address: 0xA42);
      final output = _createHeightmap(address: 0xA43);
      var copyCalls = 0;
      var combineCalls = 0;
      final guarded = _createHeightmap(
        copyFrom: (_) {
          copyCalls++;
        },
        addHeightmap: (_, _) {
          combineCalls++;
        },
        multiplyHeightmap: (_, _) {
          combineCalls++;
        },
        lerpHeightmap: (_, _, {required coefficient}) {
          combineCalls++;
        },
      );

      source.dispose();
      other.dispose();
      output.dispose();

      expect(
        () => guarded.copyFrom(source),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => guarded.addHeightmap(other, output: heightmap),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => guarded.addHeightmap(heightmap, output: output),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => guarded.multiplyHeightmap(other, output: heightmap),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => guarded.multiplyHeightmap(heightmap, output: output),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => guarded.lerpHeightmap(other, output: heightmap, coefficient: 0.5),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () =>
            guarded.lerpHeightmap(heightmap, output: output, coefficient: 0.5),
        throwsA(isA<TcodDisposedException>()),
      );

      expect(copyCalls, 0);
      expect(combineCalls, 0);
      heightmap.dispose();
      guarded.dispose();
    });

    test('checks borrowed random and noise lifetimes', () {
      final heightmap = _createHeightmap();
      final random = _createRandom();
      final noise = _createNoise();

      random.dispose();
      noise.dispose();

      expect(
        () => heightmap.rainErosion(
          dropCount: 1,
          erosionCoefficient: 0.1,
          sedimentationCoefficient: 0.2,
          random: random,
        ),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => heightmap.addVoronoi(
          pointCount: 1,
          coefficients: const [1],
          random: random,
        ),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => heightmap.midPointDisplacement(random: random, roughness: 0.5),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => heightmap.addFbm(noise),
        throwsA(isA<TcodDisposedException>()),
      );
      expect(
        () => heightmap.scaleFbm(noise),
        throwsA(isA<TcodDisposedException>()),
      );

      heightmap.dispose();
    });

    test(
      'disposed heightmap rejects public operations before dependencies',
      () {
        final heightmap = _createHeightmap();
        final random = _createRandom();
        final noise = _createNoise();
        final other = _createHeightmap(address: 0xA51);
        final output = _createHeightmap(address: 0xA52);

        random.dispose();
        noise.dispose();

        heightmap.dispose();

        try {
          expect(
            () => heightmap.getValue(0, 0),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.setValue(0, 0, 1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.getInterpolatedValue(0, 0),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.getSlope(0, 0),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.getNormal(0, 0),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.getMinMax(),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.countCells(min: 0, max: 1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.hasLandOnBorder(),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.clear(),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(() => heightmap.add(1), throwsA(isA<TcodDisposedException>()));
          expect(
            () => heightmap.scale(1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.clamp(min: 0, max: 1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.normalize(),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.copyFrom(other),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.addHeightmap(other, output: output),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.multiplyHeightmap(other, output: output),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.lerpHeightmap(
              other,
              output: output,
              coefficient: 0.5,
            ),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.addHill(x: 0, y: 0, radius: 1, height: 1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.digHill(x: 0, y: 0, radius: 1, height: 1),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.digBezier(
              const [(x: 0, y: 0), (x: 1, y: 1), (x: 2, y: 2), (x: 3, y: 3)],
              startRadius: 1,
              startDepth: 0,
              endRadius: 1,
              endDepth: 0,
            ),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.rainErosion(
              dropCount: 1,
              erosionCoefficient: 0.1,
              sedimentationCoefficient: 0.2,
              random: random,
            ),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.kernelTransform(
              const [(dx: 0, dy: 0, weight: 1)],
              minLevel: 0,
              maxLevel: 1,
            ),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.addVoronoi(
              pointCount: 1,
              coefficients: const [1],
              random: random,
            ),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () =>
                heightmap.midPointDisplacement(random: random, roughness: 0.5),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.addFbm(noise),
            throwsA(isA<TcodDisposedException>()),
          );
          expect(
            () => heightmap.scaleFbm(noise),
            throwsA(isA<TcodDisposedException>()),
          );
        } finally {
          other.dispose();
          output.dispose();
        }
      },
    );
  });
}

TcodHeightmap _createHeightmap({
  int width = 8,
  int height = 6,
  int address = 0xA20,
  internal.HeightmapCellQueryCallback getValue = _defaultGetValue,
  internal.HeightmapInterpolatedQueryCallback getInterpolatedValue =
      _defaultGetInterpolatedValue,
  internal.HeightmapSetValueCallback setValue = _noopSetValue,
  internal.HeightmapCellQueryCallback getSlope = _defaultGetSlope,
  internal.HeightmapNormalCallback getNormal = _defaultGetNormal,
  internal.HeightmapMinMaxCallback getMinMax = _defaultGetMinMax,
  internal.HeightmapCountCellsCallback countCells = _defaultCountCells,
  internal.HeightmapHasLandOnBorderCallback hasLandOnBorder =
      _defaultHasLandOnBorder,
  internal.HeightmapVoidCallback clear = _noopVoid,
  internal.HeightmapValueCallback add = _noopValue,
  internal.HeightmapValueCallback scale = _noopValue,
  internal.HeightmapRangeCallback clamp = _noopRange,
  internal.HeightmapRangeCallback normalize = _noopRange,
  internal.HeightmapCopyCallback copyFrom = _noopCopy,
  internal.HeightmapCombineCallback addHeightmap = _noopCombine,
  internal.HeightmapCombineCallback multiplyHeightmap = _noopCombine,
  internal.HeightmapLerpCallback lerpHeightmap = _noopLerp,
  internal.HeightmapHillCallback addHill = _noopHill,
  internal.HeightmapHillCallback digHill = _noopHill,
  internal.HeightmapDigBezierCallback digBezier = _noopDigBezier,
  internal.HeightmapRainErosionCallback rainErosion = _noopRainErosion,
  internal.HeightmapKernelTransformCallback kernelTransform =
      _noopKernelTransform,
  internal.HeightmapAddVoronoiCallback addVoronoi = _noopAddVoronoi,
  internal.HeightmapMidPointDisplacementCallback midPointDisplacement =
      _noopMidPointDisplacement,
  internal.HeightmapFbmCallback addFbm = _noopFbm,
  internal.HeightmapFbmCallback scaleFbm = _noopFbm,
}) {
  return internal.createTcodHeightmapForTest(
    width: width,
    height: height,
    createNativeHeightmap: ({required width, required height}) {
      return ffi.Pointer<bindings.TCOD_heightmap_t>.fromAddress(address);
    },
    deleteNativeHeightmap: (_) {},
    getValue: getValue,
    getInterpolatedValue: getInterpolatedValue,
    setValue: setValue,
    getSlope: getSlope,
    getNormal: getNormal,
    getMinMax: getMinMax,
    countCells: countCells,
    hasLandOnBorder: hasLandOnBorder,
    clear: clear,
    add: add,
    scale: scale,
    clamp: clamp,
    normalize: normalize,
    copyFrom: copyFrom,
    addHeightmap: addHeightmap,
    multiplyHeightmap: multiplyHeightmap,
    lerpHeightmap: lerpHeightmap,
    addHill: addHill,
    digHill: digHill,
    digBezier: digBezier,
    rainErosion: rainErosion,
    kernelTransform: kernelTransform,
    addVoronoi: addVoronoi,
    midPointDisplacement: midPointDisplacement,
    addFbm: addFbm,
    scaleFbm: scaleFbm,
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

TcodNoise _createNoise() {
  return noise_internal.createTcodNoiseForTest(
    dimensions: 2,
    createNativeNoise:
        ({
          required dimensions,
          required hurst,
          required lacunarity,
          required random,
        }) => ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC11),
    deleteNativeNoise: (_) {},
  );
}

double _defaultGetValue(int x, int y) => 0;
double _defaultGetInterpolatedValue(double x, double y) => 0;
double _defaultGetSlope(int x, int y) => 0;
({double x, double y, double z}) _defaultGetNormal(
  double x,
  double y, {
  required double waterLevel,
}) => (x: 0, y: 0, z: 1);
({double min, double max}) _defaultGetMinMax() => (min: 0, max: 1);
int _defaultCountCells({required double min, required double max}) => 0;
bool _defaultHasLandOnBorder({required double waterLevel}) => false;
void _noopSetValue(int x, int y, double value) {}
void _noopVoid() {}
void _noopValue(double value) {}
void _noopRange({required double min, required double max}) {}
void _noopCopy(ffi.Pointer<bindings.TCOD_heightmap_t> source) {}
void _noopCombine(
  ffi.Pointer<bindings.TCOD_heightmap_t> other,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {}
void _noopLerp(
  ffi.Pointer<bindings.TCOD_heightmap_t> other,
  ffi.Pointer<bindings.TCOD_heightmap_t> output, {
  required double coefficient,
}) {}
void _noopHill({
  required double x,
  required double y,
  required double radius,
  required double height,
}) {}
void _noopDigBezier(
  List<({int x, int y})> points, {
  required double startRadius,
  required double startDepth,
  required double endRadius,
  required double endDepth,
}) {}
void _noopRainErosion({
  required int dropCount,
  required double erosionCoefficient,
  required double sedimentationCoefficient,
  required ffi.Pointer<bindings.TCOD_Random> random,
}) {}
void _noopKernelTransform(
  List<({int dx, int dy, double weight})> kernel, {
  required double minLevel,
  required double maxLevel,
}) {}
void _noopAddVoronoi({
  required int pointCount,
  required List<double> coefficients,
  required ffi.Pointer<bindings.TCOD_Random> random,
}) {}
void _noopMidPointDisplacement({
  required ffi.Pointer<bindings.TCOD_Random> random,
  required double roughness,
}) {}
void _noopFbm(
  ffi.Pointer<bindings.TCOD_Noise> noise, {
  required double mulX,
  required double mulY,
  required double addX,
  required double addY,
  required double octaves,
  required double delta,
  required double scale,
}) {}
