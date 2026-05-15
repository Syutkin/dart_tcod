import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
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

final _allocatedHeightmaps = <ffi.Pointer<bindings.TCOD_heightmap_t>>[];

void main() {
  tearDown(_resetFakeState);

  group('P14-01 heightmap symbol inventory', () {
    test('keeps the selected heightmap subset available', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_heightmap_islandify',
        'TCOD_heightmap_heat_erosion',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);

        return switch (symbolName) {
          'TCOD_heightmap_new' => ffi.Pointer.fromFunction<_HeightmapNewNative>(
            _fakeHeightmapNew,
          ).cast<T>(),
          'TCOD_heightmap_delete' =>
            ffi.Pointer.fromFunction<_HeightmapDeleteNative>(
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
          'TCOD_heightmap_copy' =>
            ffi.Pointer.fromFunction<_HeightmapCopyNative>(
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
          'TCOD_heightmap_clear' =>
            ffi.Pointer.fromFunction<_HeightmapClearNative>(
              _fakeHeightmapClear,
            ).cast<T>(),
          'TCOD_heightmap_lerp_hm' =>
            ffi.Pointer.fromFunction<_HeightmapLerpNative>(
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
          'TCOD_heightmap_add_hill' =>
            ffi.Pointer.fromFunction<_HeightmapHillNative>(
              _fakeHeightmapAddHill,
            ).cast<T>(),
          'TCOD_heightmap_dig_hill' =>
            ffi.Pointer.fromFunction<_HeightmapHillNative>(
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
          'TCOD_heightmap_add_fbm' =>
            ffi.Pointer.fromFunction<_HeightmapFbmNative>(
              _fakeHeightmapAddFbm,
            ).cast<T>(),
          'TCOD_heightmap_scale_fbm' =>
            ffi.Pointer.fromFunction<_HeightmapFbmNative>(
              _fakeHeightmapScaleFbm,
            ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });

      final random = ffi.Pointer<bindings.TCOD_Random>.fromAddress(0xA01);
      final noise = ffi.Pointer<bindings.TCOD_Noise>.fromAddress(0xA02);
      final normal = pkg_ffi.calloc<ffi.Float>(3);
      final min = pkg_ffi.calloc<ffi.Float>();
      final max = pkg_ffi.calloc<ffi.Float>();
      final px = pkg_ffi.calloc<ffi.Int>(4);
      final py = pkg_ffi.calloc<ffi.Int>(4);
      final kernelDx = pkg_ffi.calloc<ffi.Int>(3);
      final kernelDy = pkg_ffi.calloc<ffi.Int>(3);
      final kernelWeight = pkg_ffi.calloc<ffi.Float>(3);
      final voronoiCoef = pkg_ffi.calloc<ffi.Float>(2);
      addTearDown(() {
        pkg_ffi.calloc
          ..free(normal)
          ..free(min)
          ..free(max)
          ..free(px)
          ..free(py)
          ..free(kernelDx)
          ..free(kernelDy)
          ..free(kernelWeight)
          ..free(voronoiCoef);
      });

      final heightmap = bindingsLibrary.TCOD_heightmap_new(4, 3);
      final other = bindingsLibrary.TCOD_heightmap_new(4, 3);
      final output = bindingsLibrary.TCOD_heightmap_new(4, 3);
      bindingsLibrary.TCOD_heightmap_set_value(heightmap, 1, 2, 3.5);
      final value = bindingsLibrary.TCOD_heightmap_get_value(heightmap, 1, 2);
      final interpolated =
          bindingsLibrary.TCOD_heightmap_get_interpolated_value(
            heightmap,
            1.25,
            2.5,
          );
      final slope = bindingsLibrary.TCOD_heightmap_get_slope(heightmap, 1, 2);
      bindingsLibrary.TCOD_heightmap_get_normal(heightmap, 1, 2, normal, 0.25);
      final cellCount = bindingsLibrary.TCOD_heightmap_count_cells(
        heightmap,
        0.25,
        0.75,
      );
      final hasLandOnBorder = bindingsLibrary.TCOD_heightmap_has_land_on_border(
        heightmap,
        0.5,
      );
      bindingsLibrary.TCOD_heightmap_get_minmax(heightmap, min, max);
      bindingsLibrary.TCOD_heightmap_copy(heightmap, output);
      bindingsLibrary.TCOD_heightmap_add(heightmap, 1);
      bindingsLibrary.TCOD_heightmap_scale(heightmap, 2);
      bindingsLibrary.TCOD_heightmap_clamp(heightmap, 0, 1);
      bindingsLibrary.TCOD_heightmap_normalize(heightmap, 0, 1);
      bindingsLibrary.TCOD_heightmap_clear(heightmap);
      bindingsLibrary.TCOD_heightmap_lerp_hm(heightmap, other, output, 0.5);
      bindingsLibrary.TCOD_heightmap_add_hm(heightmap, other, output);
      bindingsLibrary.TCOD_heightmap_multiply_hm(heightmap, other, output);
      bindingsLibrary.TCOD_heightmap_add_hill(heightmap, 1, 2, 3, 4);
      bindingsLibrary.TCOD_heightmap_dig_hill(heightmap, 1, 2, 3, 4);
      bindingsLibrary.TCOD_heightmap_dig_bezier(heightmap, px, py, 1, 2, 3, 4);
      bindingsLibrary.TCOD_heightmap_rain_erosion(
        heightmap,
        10,
        0.1,
        0.2,
        random,
      );
      bindingsLibrary.TCOD_heightmap_kernel_transform(
        heightmap,
        3,
        kernelDx,
        kernelDy,
        kernelWeight,
        0,
        1,
      );
      bindingsLibrary.TCOD_heightmap_add_voronoi(
        heightmap,
        5,
        2,
        voronoiCoef,
        random,
      );
      bindingsLibrary.TCOD_heightmap_mid_point_displacement(
        heightmap,
        random,
        0.75,
      );
      bindingsLibrary.TCOD_heightmap_add_fbm(
        heightmap,
        noise,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      );
      bindingsLibrary.TCOD_heightmap_scale_fbm(
        heightmap,
        noise,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      );
      bindingsLibrary.TCOD_heightmap_delete(heightmap);

      expect(heightmap.ref.w, 4);
      expect(heightmap.ref.h, 3);
      expect(heightmap.ref.values, isNot(ffi.nullptr));
      expect(value, 1.25);
      expect(interpolated, 2.5);
      expect(slope, 3.75);
      expect(normal[0], closeTo(0.1, 0.000001));
      expect(normal[1], closeTo(0.2, 0.000001));
      expect(normal[2], closeTo(0.3, 0.000001));
      expect(cellCount, 6);
      expect(hasLandOnBorder, isTrue);
      expect((min.value, max.value), (-1.0, 1.0));
      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_heightmap_new',
          'TCOD_heightmap_set_value',
          'TCOD_heightmap_get_value',
          'TCOD_heightmap_get_interpolated_value',
          'TCOD_heightmap_get_slope',
          'TCOD_heightmap_get_normal',
          'TCOD_heightmap_count_cells',
          'TCOD_heightmap_has_land_on_border',
          'TCOD_heightmap_get_minmax',
          'TCOD_heightmap_copy',
          'TCOD_heightmap_add',
          'TCOD_heightmap_scale',
          'TCOD_heightmap_clamp',
          'TCOD_heightmap_normalize',
          'TCOD_heightmap_clear',
          'TCOD_heightmap_lerp_hm',
          'TCOD_heightmap_add_hm',
          'TCOD_heightmap_multiply_hm',
          'TCOD_heightmap_add_hill',
          'TCOD_heightmap_dig_hill',
          'TCOD_heightmap_dig_bezier',
          'TCOD_heightmap_rain_erosion',
          'TCOD_heightmap_kernel_transform',
          'TCOD_heightmap_add_voronoi',
          'TCOD_heightmap_mid_point_displacement',
          'TCOD_heightmap_add_fbm',
          'TCOD_heightmap_scale_fbm',
          'TCOD_heightmap_delete',
        ]),
      );
      expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
    });
  });
}

ffi.Pointer<bindings.TCOD_heightmap_t> _fakeHeightmapNew(
  int width,
  int height,
) {
  final heightmap = pkg_ffi.calloc<bindings.TCOD_heightmap_t>();
  _allocatedHeightmaps.add(heightmap);
  heightmap.ref
    ..w = width
    ..h = height
    ..values = pkg_ffi.calloc<ffi.Float>(width * height);
  return heightmap;
}

void _fakeHeightmapDelete(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {}

double _fakeHeightmapGetValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
) {
  return 1.25;
}

double _fakeHeightmapGetInterpolatedValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
) {
  return 2.5;
}

void _fakeHeightmapSetValue(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
  double value,
) {}

double _fakeHeightmapGetSlope(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int x,
  int y,
) {
  return 3.75;
}

void _fakeHeightmapGetNormal(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  ffi.Pointer<ffi.Float> normal,
  double waterLevel,
) {
  normal[0] = 0.1;
  normal[1] = 0.2;
  normal[2] = 0.3;
}

int _fakeHeightmapCountCells(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {
  return 6;
}

bool _fakeHeightmapHasLandOnBorder(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double waterLevel,
) {
  return true;
}

void _fakeHeightmapGetMinMax(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<ffi.Float> min,
  ffi.Pointer<ffi.Float> max,
) {
  min.value = -1;
  max.value = 1;
}

void _fakeHeightmapCopy(
  ffi.Pointer<bindings.TCOD_heightmap_t> source,
  ffi.Pointer<bindings.TCOD_heightmap_t> destination,
) {}

void _fakeHeightmapAdd(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double value,
) {}

void _fakeHeightmapScale(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double value,
) {}

void _fakeHeightmapClamp(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {}

void _fakeHeightmapNormalize(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double min,
  double max,
) {}

void _fakeHeightmapClear(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {}

void _fakeHeightmapLerp(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
  double coefficient,
) {}

void _fakeHeightmapAddHm(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {}

void _fakeHeightmapMultiplyHm(
  ffi.Pointer<bindings.TCOD_heightmap_t> first,
  ffi.Pointer<bindings.TCOD_heightmap_t> second,
  ffi.Pointer<bindings.TCOD_heightmap_t> output,
) {}

void _fakeHeightmapAddHill(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  double radius,
  double height,
) {}

void _fakeHeightmapDigHill(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  double x,
  double y,
  double radius,
  double height,
) {}

void _fakeHeightmapDigBezier(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<ffi.Int> pointsX,
  ffi.Pointer<ffi.Int> pointsY,
  double startRadius,
  double startDepth,
  double endRadius,
  double endDepth,
) {}

void _fakeHeightmapRainErosion(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int dropCount,
  double erosionCoefficient,
  double sedimentationCoefficient,
  ffi.Pointer<bindings.TCOD_Random> random,
) {}

void _fakeHeightmapKernelTransform(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int kernelSize,
  ffi.Pointer<ffi.Int> dx,
  ffi.Pointer<ffi.Int> dy,
  ffi.Pointer<ffi.Float> weight,
  double minLevel,
  double maxLevel,
) {}

void _fakeHeightmapAddVoronoi(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  int pointCount,
  int coefficientCount,
  ffi.Pointer<ffi.Float> coefficients,
  ffi.Pointer<bindings.TCOD_Random> random,
) {}

void _fakeHeightmapMidPointDisplacement(
  ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ffi.Pointer<bindings.TCOD_Random> random,
  double roughness,
) {}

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
) {}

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
) {}

void _resetFakeState() {
  for (final heightmap in _allocatedHeightmaps) {
    pkg_ffi.calloc.free(heightmap.ref.values);
    pkg_ffi.calloc.free(heightmap);
  }
  _allocatedHeightmaps.clear();
}
