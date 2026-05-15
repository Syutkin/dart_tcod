import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _HeightmapNewNative =
    ffi.Pointer<bindings.TCOD_heightmap_t> Function(ffi.Int, ffi.Int);
typedef _HeightmapDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_heightmap_t>);
typedef _HeightmapGetValueNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Int,
      ffi.Int,
    );
typedef _HeightmapGetInterpolatedValueNative =
    ffi.Float Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapSetValueNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Int,
      ffi.Int,
      ffi.Float,
    );
typedef _HeightmapGetNormalNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
      ffi.Float,
      ffi.Pointer<ffi.Float>,
      ffi.Float,
    );
typedef _HeightmapRangeQueryNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapLandBorderNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_heightmap_t>, ffi.Float);
typedef _HeightmapGetMinMaxNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );
typedef _HeightmapCopyNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_heightmap_t>,
    );
typedef _HeightmapValueTransformNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_heightmap_t>, ffi.Float);
typedef _HeightmapRangeTransformNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_heightmap_t>);
typedef _HeightmapCombineNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_heightmap_t>,
    );
typedef _HeightmapLerpNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
    );
typedef _HeightmapHillNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapBezierNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapRainErosionNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Int,
      ffi.Float,
      ffi.Float,
      ffi.Pointer<bindings.TCOD_Random>,
    );
typedef _HeightmapKernelTransformNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Float>,
      ffi.Float,
      ffi.Float,
    );
typedef _HeightmapVoronoiNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Int,
      ffi.Int,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<bindings.TCOD_Random>,
    );
typedef _HeightmapMidPointDisplacementNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      ffi.Pointer<bindings.TCOD_Random>,
      ffi.Float,
    );
typedef _HeightmapFbmNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_heightmap_t>,
      bindings.TCOD_noise_t,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _GetErrorNative = ffi.Pointer<ffi.Char> Function();
typedef _ClearErrorNative = ffi.Void Function();

ffi.Pointer<ffi.Char> _fakeErrorPointer = ffi.nullptr;
ffi.Pointer<bindings.TCOD_heightmap_t> _createdHeightmapPointer = ffi.nullptr;
({int width, int height})? _capturedCreateArgs;
ffi.Pointer<bindings.TCOD_heightmap_t>? _deletedHeightmap;
Object? _capturedArgs;
double _nextFloatResult = 0;
int _nextIntResult = 0;
bool _nextBoolResult = false;
String? _nextHeightmapErrorMessage;

void main() {
  setUp(_resetFakeState);
  tearDown(_resetFakeState);

  group('TcodHeightmapNativeCalls', () {
    test('createHeightmap and deleteHeightmap route through raw bindings', () {
      _createdHeightmapPointer =
          ffi.Pointer<bindings.TCOD_heightmap_t>.fromAddress(0xA01);
      final calls = TcodHeightmapNativeCalls(_fakeBindings);

      final heightmap = calls.createHeightmap(width: 10, height: 8);
      calls.deleteHeightmap(heightmap);

      expect(heightmap.address, 0xA01);
      expect(_capturedCreateArgs, (width: 10, height: 8));
      expect(_deletedHeightmap?.address, 0xA01);
    });

    test('createHeightmap converts null allocation into native exception', () {
      _nextHeightmapErrorMessage = 'allocation failed';
      final calls = TcodHeightmapNativeCalls(_fakeBindings);

      expect(
        () => calls.createHeightmap(width: 10, height: 8),
        throwsA(
          isA<TcodNativeException>()
              .having(
                (error) => error.nativeSymbol,
                'nativeSymbol',
                'TCOD_heightmap_new',
              )
              .having(
                (error) => error.nativeMessage,
                'nativeMessage',
                'allocation failed',
              ),
        ),
      );
    });

    test('query methods route and marshal out values', () {
      _nextFloatResult = 1.25;
      _nextIntResult = 6;
      _nextBoolResult = true;
      final calls = TcodHeightmapNativeCalls(_fakeBindings);
      final heightmap = _heightmapPointer(0xA02);

      expect(calls.getValue(heightmap, 1, 2), 1.25);
      expect(_capturedArgs, (symbol: 'get_value', address: 0xA02, x: 1, y: 2));
      expect(calls.getInterpolatedValue(heightmap, 1.5, 2.5), 1.25);
      expect(_capturedArgs, (
        symbol: 'get_interpolated_value',
        address: 0xA02,
        x: 1.5,
        y: 2.5,
      ));
      calls.setValue(heightmap, 3, 4, 5.5);
      expect(_capturedArgs, (
        symbol: 'set_value',
        address: 0xA02,
        x: 3,
        y: 4,
        value: 5.5,
      ));
      expect(calls.getSlope(heightmap, 5, 6), 1.25);
      expect(_capturedArgs, (symbol: 'get_slope', address: 0xA02, x: 5, y: 6));
      final normal = calls.getNormal(heightmap, 1, 2, waterLevel: 0.5);
      expect(normal.x, closeTo(0.1, 0.000001));
      expect(normal.y, closeTo(0.2, 0.000001));
      expect(normal.z, closeTo(0.3, 0.000001));
      expect(_capturedArgs, (
        symbol: 'get_normal',
        address: 0xA02,
        x: 1.0,
        y: 2.0,
        waterLevel: 0.5,
      ));
      expect(calls.countCells(heightmap, min: 0.25, max: 0.75), 6);
      expect(_capturedArgs, (
        symbol: 'count_cells',
        address: 0xA02,
        min: 0.25,
        max: 0.75,
      ));
      expect(calls.hasLandOnBorder(heightmap, waterLevel: 0.4), isTrue);
      final borderArgs =
          _capturedArgs as ({String symbol, int address, double waterLevel});
      expect(borderArgs.symbol, 'has_land_on_border');
      expect(borderArgs.address, 0xA02);
      expect(borderArgs.waterLevel, closeTo(0.4, 0.000001));
      final minMax = calls.getMinMax(heightmap);
      expect(minMax.min, closeTo(-1, 0.000001));
      expect(minMax.max, closeTo(1, 0.000001));
      expect(_capturedArgs, (symbol: 'get_minmax', address: 0xA02));
    });

    test('transform and combination methods route arguments', () {
      final calls = TcodHeightmapNativeCalls(_fakeBindings);
      final first = _heightmapPointer(0xA10);
      final second = _heightmapPointer(0xA11);
      final output = _heightmapPointer(0xA12);

      calls.copy(first, output);
      expect(_capturedArgs, (symbol: 'copy', source: 0xA10, dest: 0xA12));
      calls.add(first, 1.5);
      expect(_capturedArgs, (symbol: 'add', address: 0xA10, value: 1.5));
      calls.scale(first, 2.5);
      expect(_capturedArgs, (symbol: 'scale', address: 0xA10, value: 2.5));
      calls.clamp(first, min: 0, max: 1);
      expect(_capturedArgs, (
        symbol: 'clamp',
        address: 0xA10,
        min: 0.0,
        max: 1.0,
      ));
      calls.normalize(first, min: -1, max: 1);
      expect(_capturedArgs, (
        symbol: 'normalize',
        address: 0xA10,
        min: -1.0,
        max: 1.0,
      ));
      calls.clear(first);
      expect(_capturedArgs, (symbol: 'clear', address: 0xA10));
      calls.lerpHeightmap(first, second, output, coefficient: 0.25);
      expect(_capturedArgs, (
        symbol: 'lerp_hm',
        first: 0xA10,
        second: 0xA11,
        output: 0xA12,
        coefficient: 0.25,
      ));
      calls.addHeightmap(first, second, output);
      expect(_capturedArgs, (
        symbol: 'add_hm',
        first: 0xA10,
        second: 0xA11,
        output: 0xA12,
      ));
      calls.multiplyHeightmap(first, second, output);
      expect(_capturedArgs, (
        symbol: 'multiply_hm',
        first: 0xA10,
        second: 0xA11,
        output: 0xA12,
      ));
    });

    test('terrain and array-backed methods marshal arguments', () {
      final calls = TcodHeightmapNativeCalls(_fakeBindings);
      final heightmap = _heightmapPointer(0xA20);
      final random = ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xB20);
      final noise = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC20);

      calls.addHill(heightmap, x: 1, y: 2, radius: 3, height: 4);
      expect(_capturedArgs, (
        symbol: 'add_hill',
        address: 0xA20,
        x: 1.0,
        y: 2.0,
        radius: 3.0,
        height: 4.0,
      ));
      calls.digHill(heightmap, x: 2, y: 3, radius: 4, height: -1);
      expect(_capturedArgs, (
        symbol: 'dig_hill',
        address: 0xA20,
        x: 2.0,
        y: 3.0,
        radius: 4.0,
        height: -1.0,
      ));
      calls.digBezier(
        heightmap,
        const [(x: 0, y: 1), (x: 2, y: 3), (x: 4, y: 5), (x: 6, y: 7)],
        startRadius: 1,
        startDepth: 2,
        endRadius: 3,
        endDepth: 4,
      );
      final bezierArgs =
          _capturedArgs
              as ({
                String symbol,
                int address,
                List<int> pointsX,
                List<int> pointsY,
                double startRadius,
                double startDepth,
                double endRadius,
                double endDepth,
              });
      expect(bezierArgs.symbol, 'dig_bezier');
      expect(bezierArgs.address, 0xA20);
      expect(bezierArgs.pointsX, const [0, 2, 4, 6]);
      expect(bezierArgs.pointsY, const [1, 3, 5, 7]);
      expect(bezierArgs.startRadius, 1);
      expect(bezierArgs.startDepth, 2);
      expect(bezierArgs.endRadius, 3);
      expect(bezierArgs.endDepth, 4);
      calls.rainErosion(
        heightmap,
        dropCount: 10,
        erosionCoefficient: 0.1,
        sedimentationCoefficient: 0.2,
        random: random,
      );
      final rainArgs =
          _capturedArgs
              as ({
                String symbol,
                int address,
                int dropCount,
                double erosionCoefficient,
                double sedimentationCoefficient,
                int random,
              });
      expect(rainArgs.symbol, 'rain_erosion');
      expect(rainArgs.address, 0xA20);
      expect(rainArgs.dropCount, 10);
      expect(rainArgs.erosionCoefficient, closeTo(0.1, 0.000001));
      expect(rainArgs.sedimentationCoefficient, closeTo(0.2, 0.000001));
      expect(rainArgs.random, 0xB20);
      calls.kernelTransform(
        heightmap,
        const [(dx: -1, dy: 0, weight: 0.25), (dx: 1, dy: 0, weight: 0.75)],
        minLevel: 0,
        maxLevel: 1,
      );
      final kernelArgs =
          _capturedArgs
              as ({
                String symbol,
                int address,
                List<int> dx,
                List<int> dy,
                List<double> weight,
                double minLevel,
                double maxLevel,
              });
      expect(kernelArgs.symbol, 'kernel_transform');
      expect(kernelArgs.address, 0xA20);
      expect(kernelArgs.dx, const [-1, 1]);
      expect(kernelArgs.dy, const [0, 0]);
      expect(kernelArgs.weight[0], closeTo(0.25, 0.000001));
      expect(kernelArgs.weight[1], closeTo(0.75, 0.000001));
      expect((kernelArgs.minLevel, kernelArgs.maxLevel), (0.0, 1.0));
      calls.addVoronoi(
        heightmap,
        pointCount: 5,
        coefficients: const [0.25, 0.5],
        random: random,
      );
      final voronoiArgs =
          _capturedArgs
              as ({
                String symbol,
                int address,
                int pointCount,
                List<double> coefficients,
                int random,
              });
      expect(voronoiArgs.symbol, 'add_voronoi');
      expect(voronoiArgs.address, 0xA20);
      expect(voronoiArgs.pointCount, 5);
      expect(voronoiArgs.coefficients[0], closeTo(0.25, 0.000001));
      expect(voronoiArgs.coefficients[1], closeTo(0.5, 0.000001));
      expect(voronoiArgs.random, 0xB20);
      calls.midPointDisplacement(heightmap, random: random, roughness: 0.75);
      expect(_capturedArgs, (
        symbol: 'mid_point_displacement',
        address: 0xA20,
        random: 0xB20,
        roughness: 0.75,
      ));
      calls.addFbm(
        heightmap,
        noise,
        mulX: 1,
        mulY: 2,
        addX: 3,
        addY: 4,
        octaves: 5,
        delta: 6,
        scale: 7,
      );
      expect(_capturedArgs, (
        symbol: 'add_fbm',
        address: 0xA20,
        noise: 0xC20,
        mulX: 1.0,
        mulY: 2.0,
        addX: 3.0,
        addY: 4.0,
        octaves: 5.0,
        delta: 6.0,
        scale: 7.0,
      ));
      calls.scaleFbm(
        heightmap,
        noise,
        mulX: 8,
        mulY: 9,
        addX: 10,
        addY: 11,
        octaves: 12,
        delta: 13,
        scale: 14,
      );
      expect(_capturedArgs, (
        symbol: 'scale_fbm',
        address: 0xA20,
        noise: 0xC20,
        mulX: 8.0,
        mulY: 9.0,
        addX: 10.0,
        addY: 11.0,
        octaves: 12.0,
        delta: 13.0,
        scale: 14.0,
      ));
    });

    test('guards null pointers and invalid parameters', () {
      final calls = TcodHeightmapNativeCalls(_fakeBindings);
      final heightmap = _heightmapPointer(0xA30);
      final noise = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xC30);

      expect(() => calls.deleteHeightmap(ffi.nullptr), throwsArgumentError);
      expect(() => calls.getValue(ffi.nullptr, 0, 0), throwsArgumentError);
      expect(() => calls.copy(ffi.nullptr, heightmap), throwsArgumentError);
      expect(() => calls.copy(heightmap, ffi.nullptr), throwsArgumentError);
      expect(
        () => calls.setValue(heightmap, 0, 0, double.nan),
        throwsArgumentError,
      );
      expect(() => calls.clamp(heightmap, min: 1, max: 0), throwsArgumentError);
      expect(
        () => calls.digBezier(
          heightmap,
          const [(x: 0, y: 0)],
          startRadius: 1,
          startDepth: 0,
          endRadius: 1,
          endDepth: 0,
        ),
        throwsRangeError,
      );
      expect(
        () => calls.kernelTransform(
          heightmap,
          const [],
          minLevel: 0,
          maxLevel: 1,
        ),
        throwsRangeError,
      );
      expect(
        () => calls.addVoronoi(
          heightmap,
          pointCount: 1,
          coefficients: const [],
          random: ffi.nullptr,
        ),
        throwsRangeError,
      );
      expect(
        () => calls.addFbm(
          heightmap,
          ffi.nullptr,
          mulX: 1,
          mulY: 1,
          addX: 0,
          addY: 0,
          octaves: 1,
          delta: 0,
          scale: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => calls.scaleFbm(
          heightmap,
          noise,
          mulX: 1,
          mulY: 1,
          addX: 0,
          addY: 0,
          octaves: 0,
          delta: 0,
          scale: 1,
        ),
        throwsRangeError,
      );
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_heightmap_new' => ffi.Pointer.fromFunction<_HeightmapNewNative>(
      _fakeHeightmapNew,
    ).cast<T>(),
    'TCOD_heightmap_delete' => ffi.Pointer.fromFunction<_HeightmapDeleteNative>(
      _fakeHeightmapDelete,
    ).cast<T>(),
    'TCOD_heightmap_get_value' =>
      ffi.Pointer.fromFunction<_HeightmapGetValueNative>(
        _fakeHeightmapGetValue,
        0.0,
      ).cast<T>(),
    'TCOD_heightmap_get_interpolated_value' =>
      ffi.Pointer.fromFunction<_HeightmapGetInterpolatedValueNative>(
        _fakeHeightmapGetInterpolatedValue,
        0.0,
      ).cast<T>(),
    'TCOD_heightmap_set_value' =>
      ffi.Pointer.fromFunction<_HeightmapSetValueNative>(
        _fakeHeightmapSetValue,
      ).cast<T>(),
    'TCOD_heightmap_get_slope' =>
      ffi.Pointer.fromFunction<_HeightmapGetValueNative>(
        _fakeHeightmapGetSlope,
        0.0,
      ).cast<T>(),
    'TCOD_heightmap_get_normal' =>
      ffi.Pointer.fromFunction<_HeightmapGetNormalNative>(
        _fakeHeightmapGetNormal,
      ).cast<T>(),
    'TCOD_heightmap_count_cells' =>
      ffi.Pointer.fromFunction<_HeightmapRangeQueryNative>(
        _fakeHeightmapCountCells,
        0,
      ).cast<T>(),
    'TCOD_heightmap_has_land_on_border' =>
      ffi.Pointer.fromFunction<_HeightmapLandBorderNative>(
        _fakeHeightmapHasLandOnBorder,
        false,
      ).cast<T>(),
    'TCOD_heightmap_get_minmax' =>
      ffi.Pointer.fromFunction<_HeightmapGetMinMaxNative>(
        _fakeHeightmapGetMinMax,
      ).cast<T>(),
    'TCOD_heightmap_copy' => ffi.Pointer.fromFunction<_HeightmapCopyNative>(
      _fakeHeightmapCopy,
    ).cast<T>(),
    'TCOD_heightmap_add' =>
      ffi.Pointer.fromFunction<_HeightmapValueTransformNative>(
        _fakeHeightmapAdd,
      ).cast<T>(),
    'TCOD_heightmap_scale' =>
      ffi.Pointer.fromFunction<_HeightmapValueTransformNative>(
        _fakeHeightmapScale,
      ).cast<T>(),
    'TCOD_heightmap_clamp' =>
      ffi.Pointer.fromFunction<_HeightmapRangeTransformNative>(
        _fakeHeightmapClamp,
      ).cast<T>(),
    'TCOD_heightmap_normalize' =>
      ffi.Pointer.fromFunction<_HeightmapRangeTransformNative>(
        _fakeHeightmapNormalize,
      ).cast<T>(),
    'TCOD_heightmap_clear' => ffi.Pointer.fromFunction<_HeightmapClearNative>(
      _fakeHeightmapClear,
    ).cast<T>(),
    'TCOD_heightmap_lerp_hm' => ffi.Pointer.fromFunction<_HeightmapLerpNative>(
      _fakeHeightmapLerp,
    ).cast<T>(),
    'TCOD_heightmap_add_hm' =>
      ffi.Pointer.fromFunction<_HeightmapCombineNative>(
        _fakeHeightmapAddHm,
      ).cast<T>(),
    'TCOD_heightmap_multiply_hm' =>
      ffi.Pointer.fromFunction<_HeightmapCombineNative>(
        _fakeHeightmapMultiplyHm,
      ).cast<T>(),
    'TCOD_heightmap_add_hill' => ffi.Pointer.fromFunction<_HeightmapHillNative>(
      _fakeHeightmapAddHill,
    ).cast<T>(),
    'TCOD_heightmap_dig_hill' => ffi.Pointer.fromFunction<_HeightmapHillNative>(
      _fakeHeightmapDigHill,
    ).cast<T>(),
    'TCOD_heightmap_dig_bezier' =>
      ffi.Pointer.fromFunction<_HeightmapBezierNative>(
        _fakeHeightmapDigBezier,
      ).cast<T>(),
    'TCOD_heightmap_rain_erosion' =>
      ffi.Pointer.fromFunction<_HeightmapRainErosionNative>(
        _fakeHeightmapRainErosion,
      ).cast<T>(),
    'TCOD_heightmap_kernel_transform' =>
      ffi.Pointer.fromFunction<_HeightmapKernelTransformNative>(
        _fakeHeightmapKernelTransform,
      ).cast<T>(),
    'TCOD_heightmap_add_voronoi' =>
      ffi.Pointer.fromFunction<_HeightmapVoronoiNative>(
        _fakeHeightmapAddVoronoi,
      ).cast<T>(),
    'TCOD_heightmap_mid_point_displacement' =>
      ffi.Pointer.fromFunction<_HeightmapMidPointDisplacementNative>(
        _fakeHeightmapMidPointDisplacement,
      ).cast<T>(),
    'TCOD_heightmap_add_fbm' => ffi.Pointer.fromFunction<_HeightmapFbmNative>(
      _fakeHeightmapAddFbm,
    ).cast<T>(),
    'TCOD_heightmap_scale_fbm' => ffi.Pointer.fromFunction<_HeightmapFbmNative>(
      _fakeHeightmapScaleFbm,
    ).cast<T>(),
    'TCOD_get_error' => ffi.Pointer.fromFunction<_GetErrorNative>(
      _fakeGetError,
    ).cast<T>(),
    'TCOD_clear_error' => ffi.Pointer.fromFunction<_ClearErrorNative>(
      _fakeClearError,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

ffi.Pointer<bindings.TCOD_heightmap_t> _heightmapPointer(int address) {
  return ffi.Pointer<bindings.TCOD_heightmap_t>.fromAddress(address);
}

ffi.Pointer<bindings.TCOD_heightmap_t> _fakeHeightmapNew(
  int width,
  int height,
) {
  _capturedCreateArgs = (width: width, height: height);
  return _createdHeightmapPointer;
}

void _fakeHeightmapDelete(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {
  _deletedHeightmap = heightmap;
}

double _fakeHeightmapGetValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
) {
  _capturedArgs = (symbol: 'get_value', address: heightmap.address, x: x, y: y);
  return _nextFloatResult;
}

double _fakeHeightmapGetInterpolatedValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
) {
  _capturedArgs = (
    symbol: 'get_interpolated_value',
    address: heightmap.address,
    x: x,
    y: y,
  );
  return _nextFloatResult;
}

void _fakeHeightmapSetValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
  double value,
) {
  _capturedArgs = (
    symbol: 'set_value',
    address: heightmap.address,
    x: x,
    y: y,
    value: value,
  );
}

double _fakeHeightmapGetSlope(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
) {
  _capturedArgs = (symbol: 'get_slope', address: heightmap.address, x: x, y: y);
  return _nextFloatResult;
}

void _fakeHeightmapGetNormal(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  ffi.Pointer<ffi.Float> normal,
  double waterLevel,
) {
  _capturedArgs = (
    symbol: 'get_normal',
    address: heightmap.address,
    x: x,
    y: y,
    waterLevel: waterLevel,
  );
  normal[0] = 0.1;
  normal[1] = 0.2;
  normal[2] = 0.3;
}

int _fakeHeightmapCountCells(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {
  _capturedArgs = (
    symbol: 'count_cells',
    address: heightmap.address,
    min: min,
    max: max,
  );
  return _nextIntResult;
}

bool _fakeHeightmapHasLandOnBorder(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double waterLevel,
) {
  _capturedArgs = (
    symbol: 'has_land_on_border',
    address: heightmap.address,
    waterLevel: waterLevel,
  );
  return _nextBoolResult;
}

void _fakeHeightmapGetMinMax(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<ffi.Float> min,
  ffi.Pointer<ffi.Float> max,
) {
  _capturedArgs = (symbol: 'get_minmax', address: heightmap.address);
  min.value = -1;
  max.value = 1;
}

void _fakeHeightmapCopy(
  ffi.Pointer<bindings.TCOD_heightmap_t> source,
  ffi.Pointer<bindings.TCOD_heightmap_t> destination,
) {
  _capturedArgs = (
    symbol: 'copy',
    source: source.address,
    dest: destination.address,
  );
}

void _fakeHeightmapAdd(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double value,
) {
  _capturedArgs = (symbol: 'add', address: heightmap.address, value: value);
}

void _fakeHeightmapScale(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double value,
) {
  _capturedArgs = (symbol: 'scale', address: heightmap.address, value: value);
}

void _fakeHeightmapClamp(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {
  _capturedArgs = (
    symbol: 'clamp',
    address: heightmap.address,
    min: min,
    max: max,
  );
}

void _fakeHeightmapNormalize(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {
  _capturedArgs = (
    symbol: 'normalize',
    address: heightmap.address,
    min: min,
    max: max,
  );
}

void _fakeHeightmapClear(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {
  _capturedArgs = (symbol: 'clear', address: heightmap.address);
}

void _fakeHeightmapLerp(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
  double coefficient,
) {
  _capturedArgs = (
    symbol: 'lerp_hm',
    first: first.address,
    second: second.address,
    output: output.address,
    coefficient: coefficient,
  );
}

void _fakeHeightmapAddHm(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {
  _capturedArgs = (
    symbol: 'add_hm',
    first: first.address,
    second: second.address,
    output: output.address,
  );
}

void _fakeHeightmapMultiplyHm(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {
  _capturedArgs = (
    symbol: 'multiply_hm',
    first: first.address,
    second: second.address,
    output: output.address,
  );
}

void _fakeHeightmapAddHill(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  double radius,
  double height,
) {
  _capturedArgs = (
    symbol: 'add_hill',
    address: heightmap.address,
    x: x,
    y: y,
    radius: radius,
    height: height,
  );
}

void _fakeHeightmapDigHill(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  double radius,
  double height,
) {
  _capturedArgs = (
    symbol: 'dig_hill',
    address: heightmap.address,
    x: x,
    y: y,
    radius: radius,
    height: height,
  );
}

void _fakeHeightmapDigBezier(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<ffi.Int> pointsX,
  ffi.Pointer<ffi.Int> pointsY,
  double startRadius,
  double startDepth,
  double endRadius,
  double endDepth,
) {
  _capturedArgs = (
    symbol: 'dig_bezier',
    address: heightmap.address,
    pointsX: List<int>.generate(4, (index) => pointsX[index]),
    pointsY: List<int>.generate(4, (index) => pointsY[index]),
    startRadius: startRadius,
    startDepth: startDepth,
    endRadius: endRadius,
    endDepth: endDepth,
  );
}

void _fakeHeightmapRainErosion(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int dropCount,
  double erosionCoefficient,
  double sedimentationCoefficient,
  ffi.Pointer<bindings.TCOD_Random> random,
) {
  _capturedArgs = (
    symbol: 'rain_erosion',
    address: heightmap.address,
    dropCount: dropCount,
    erosionCoefficient: erosionCoefficient,
    sedimentationCoefficient: sedimentationCoefficient,
    random: random.address,
  );
}

void _fakeHeightmapKernelTransform(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int kernelSize,
  ffi.Pointer<ffi.Int> dx,
  ffi.Pointer<ffi.Int> dy,
  ffi.Pointer<ffi.Float> weight,
  double minLevel,
  double maxLevel,
) {
  _capturedArgs = (
    symbol: 'kernel_transform',
    address: heightmap.address,
    dx: List<int>.generate(kernelSize, (index) => dx[index]),
    dy: List<int>.generate(kernelSize, (index) => dy[index]),
    weight: List<double>.generate(kernelSize, (index) => weight[index]),
    minLevel: minLevel,
    maxLevel: maxLevel,
  );
}

void _fakeHeightmapAddVoronoi(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int pointCount,
  int coefficientCount,
  ffi.Pointer<ffi.Float> coefficients,
  ffi.Pointer<bindings.TCOD_Random> random,
) {
  _capturedArgs = (
    symbol: 'add_voronoi',
    address: heightmap.address,
    pointCount: pointCount,
    coefficients: List<double>.generate(
      coefficientCount,
      (index) => coefficients[index],
    ),
    random: random.address,
  );
}

void _fakeHeightmapMidPointDisplacement(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<bindings.TCOD_Random> random,
  double roughness,
) {
  _capturedArgs = (
    symbol: 'mid_point_displacement',
    address: heightmap.address,
    random: random.address,
    roughness: roughness,
  );
}

void _fakeHeightmapAddFbm(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  bindings.TCOD_noise_t noise,
  double mulX,
  double mulY,
  double addX,
  double addY,
  double octaves,
  double delta,
  double scale,
) {
  _capturedArgs = (
    symbol: 'add_fbm',
    address: heightmap.address,
    noise: noise.address,
    mulX: mulX,
    mulY: mulY,
    addX: addX,
    addY: addY,
    octaves: octaves,
    delta: delta,
    scale: scale,
  );
}

void _fakeHeightmapScaleFbm(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  bindings.TCOD_noise_t noise,
  double mulX,
  double mulY,
  double addX,
  double addY,
  double octaves,
  double delta,
  double scale,
) {
  _capturedArgs = (
    symbol: 'scale_fbm',
    address: heightmap.address,
    noise: noise.address,
    mulX: mulX,
    mulY: mulY,
    addX: addX,
    addY: addY,
    octaves: octaves,
    delta: delta,
    scale: scale,
  );
}

ffi.Pointer<ffi.Char> _fakeGetError() {
  if (_fakeErrorPointer == ffi.nullptr) {
    if (_nextHeightmapErrorMessage case final message?) {
      _fakeErrorPointer = message.toNativeUtf8().cast<ffi.Char>();
    }
  }
  return _fakeErrorPointer;
}

void _fakeClearError() {}

void _resetFakeState() {
  if (_fakeErrorPointer != ffi.nullptr) {
    pkg_ffi.calloc.free(_fakeErrorPointer);
    _fakeErrorPointer = ffi.nullptr;
  }
  _createdHeightmapPointer = ffi.nullptr;
  _capturedCreateArgs = null;
  _deletedHeightmap = null;
  _capturedArgs = null;
  _nextFloatResult = 0;
  _nextIntResult = 0;
  _nextBoolResult = false;
  _nextHeightmapErrorMessage = null;
}
