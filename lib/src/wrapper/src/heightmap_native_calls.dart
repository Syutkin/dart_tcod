import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../heightmap/src/tcod_heightmap_validation.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for libtcod heightmap calls.
final class TcodHeightmapNativeCalls {
  TcodHeightmapNativeCalls(this._bindingsLibrary);

  factory TcodHeightmapNativeCalls.forDefaultRuntime() {
    return TcodHeightmapNativeCalls(tcodDefaultBindings());
  }

  factory TcodHeightmapNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodHeightmapNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_heightmap_t> createHeightmap({
    required int width,
    required int height,
  }) {
    requirePositiveTcodHeightmapDimension(width, 'width');
    requirePositiveTcodHeightmapDimension(height, 'height');

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_heightmap_new(width, height),
      operation: 'create heightmap',
      nativeSymbol: 'TCOD_heightmap_new',
      fallbackMessage: 'Heightmap allocation returned NULL.',
    );
  }

  void deleteHeightmap(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {
    requireNonNullPointer(
      heightmap,
      operation: 'delete heightmap',
      nativeSymbol: 'TCOD_heightmap_delete',
    );
    _bindingsLibrary.TCOD_heightmap_delete(heightmap);
  }

  double getValue(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    int x,
    int y,
  ) {
    _requireHeightmap(
      heightmap,
      'get heightmap value',
      'TCOD_heightmap_get_value',
    );
    // libtcod 2.3 implements cell access inline in heightmap.h.
    final map = heightmap.ref;
    if (map.values == ffi.nullptr ||
        x < 0 ||
        y < 0 ||
        x >= map.w ||
        y >= map.h) {
      return 0;
    }
    return map.values[y * map.w + x];
  }

  double getInterpolatedValue(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    double x,
    double y,
  ) {
    _requireHeightmap(
      heightmap,
      'get interpolated heightmap value',
      'TCOD_heightmap_get_interpolated_value',
    );
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    return _bindingsLibrary.TCOD_heightmap_get_interpolated_value(
      heightmap,
      x,
      y,
    );
  }

  void setValue(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    int x,
    int y,
    double value,
  ) {
    _requireHeightmap(
      heightmap,
      'set heightmap value',
      'TCOD_heightmap_set_value',
    );
    requireFiniteTcodHeightmapValue(value, 'value');
    final map = heightmap.ref;
    if (map.values == ffi.nullptr ||
        x < 0 ||
        y < 0 ||
        x >= map.w ||
        y >= map.h) {
      return;
    }
    map.values[y * map.w + x] = value;
  }

  double getSlope(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    int x,
    int y,
  ) {
    _requireHeightmap(
      heightmap,
      'get heightmap slope',
      'TCOD_heightmap_get_slope',
    );
    return _bindingsLibrary.TCOD_heightmap_get_slope(heightmap, x, y);
  }

  ({double x, double y, double z}) getNormal(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    double x,
    double y, {
    required double waterLevel,
  }) {
    _requireHeightmap(
      heightmap,
      'get heightmap normal',
      'TCOD_heightmap_get_normal',
    );
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    requireFiniteTcodHeightmapValue(waterLevel, 'waterLevel');
    return withNativeAllocationScope((scope) {
      final normal = scope.allocateArray<ffi.Float>(3);
      _bindingsLibrary.TCOD_heightmap_get_normal(
        heightmap,
        x,
        y,
        normal,
        waterLevel,
      );
      return (x: normal[0], y: normal[1], z: normal[2]);
    });
  }

  int countCells(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double min,
    required double max,
  }) {
    _requireHeightmap(
      heightmap,
      'count heightmap cells',
      'TCOD_heightmap_count_cells',
    );
    requireValidTcodHeightmapRange(min: min, max: max);
    return _bindingsLibrary.TCOD_heightmap_count_cells(heightmap, min, max);
  }

  bool hasLandOnBorder(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double waterLevel,
  }) {
    _requireHeightmap(
      heightmap,
      'query heightmap border land',
      'TCOD_heightmap_has_land_on_border',
    );
    requireFiniteTcodHeightmapValue(waterLevel, 'waterLevel');
    return _bindingsLibrary.TCOD_heightmap_has_land_on_border(
      heightmap,
      waterLevel,
    );
  }

  ({double min, double max}) getMinMax(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
  ) {
    _requireHeightmap(
      heightmap,
      'get heightmap min/max',
      'TCOD_heightmap_get_minmax',
    );
    return withNativeAllocationScope((scope) {
      final min = scope.allocate<ffi.Float>();
      final max = scope.allocate<ffi.Float>();
      _bindingsLibrary.TCOD_heightmap_get_minmax(heightmap, min, max);
      return (min: min.value, max: max.value);
    });
  }

  void copy(
    ffi.Pointer<bindings.TCOD_heightmap_t> source,
    ffi.Pointer<bindings.TCOD_heightmap_t> destination,
  ) {
    _requireHeightmap(source, 'copy heightmap', 'TCOD_heightmap_copy');
    _requireHeightmap(destination, 'copy heightmap', 'TCOD_heightmap_copy');
    _bindingsLibrary.TCOD_heightmap_copy(source, destination);
  }

  void add(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, double value) {
    _requireHeightmap(heightmap, 'add heightmap value', 'TCOD_heightmap_add');
    requireFiniteTcodHeightmapValue(value, 'value');
    _bindingsLibrary.TCOD_heightmap_add(heightmap, value);
  }

  void scale(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, double value) {
    _requireHeightmap(heightmap, 'scale heightmap', 'TCOD_heightmap_scale');
    requireFiniteTcodHeightmapValue(value, 'value');
    _bindingsLibrary.TCOD_heightmap_scale(heightmap, value);
  }

  void clamp(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double min,
    required double max,
  }) {
    _requireHeightmap(heightmap, 'clamp heightmap', 'TCOD_heightmap_clamp');
    requireValidTcodHeightmapRange(min: min, max: max);
    _bindingsLibrary.TCOD_heightmap_clamp(heightmap, min, max);
  }

  void normalize(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double min,
    required double max,
  }) {
    _requireHeightmap(
      heightmap,
      'normalize heightmap',
      'TCOD_heightmap_normalize',
    );
    requireValidTcodHeightmapRange(min: min, max: max);
    _bindingsLibrary.TCOD_heightmap_normalize(heightmap, min, max);
  }

  void clear(ffi.Pointer<bindings.TCOD_heightmap_t> heightmap) {
    _requireHeightmap(heightmap, 'clear heightmap', 'TCOD_heightmap_clear');
    _bindingsLibrary.TCOD_heightmap_clear(heightmap);
  }

  void lerpHeightmap(
    ffi.Pointer<bindings.TCOD_heightmap_t> first,
    ffi.Pointer<bindings.TCOD_heightmap_t> second,
    ffi.Pointer<bindings.TCOD_heightmap_t> output, {
    required double coefficient,
  }) {
    _requireHeightmap(first, 'lerp heightmaps', 'TCOD_heightmap_lerp_hm');
    _requireHeightmap(second, 'lerp heightmaps', 'TCOD_heightmap_lerp_hm');
    _requireHeightmap(output, 'lerp heightmaps', 'TCOD_heightmap_lerp_hm');
    requireFiniteTcodHeightmapValue(coefficient, 'coefficient');
    _bindingsLibrary.TCOD_heightmap_lerp_hm(first, second, output, coefficient);
  }

  void addHeightmap(
    ffi.Pointer<bindings.TCOD_heightmap_t> first,
    ffi.Pointer<bindings.TCOD_heightmap_t> second,
    ffi.Pointer<bindings.TCOD_heightmap_t> output,
  ) {
    _combineHeightmaps(
      first,
      second,
      output,
      operation: 'add heightmaps',
      nativeSymbol: 'TCOD_heightmap_add_hm',
    );
    _bindingsLibrary.TCOD_heightmap_add_hm(first, second, output);
  }

  void multiplyHeightmap(
    ffi.Pointer<bindings.TCOD_heightmap_t> first,
    ffi.Pointer<bindings.TCOD_heightmap_t> second,
    ffi.Pointer<bindings.TCOD_heightmap_t> output,
  ) {
    _combineHeightmaps(
      first,
      second,
      output,
      operation: 'multiply heightmaps',
      nativeSymbol: 'TCOD_heightmap_multiply_hm',
    );
    _bindingsLibrary.TCOD_heightmap_multiply_hm(first, second, output);
  }

  void addHill(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double x,
    required double y,
    required double radius,
    required double height,
  }) {
    _hill(
      heightmap,
      x: x,
      y: y,
      radius: radius,
      height: height,
      operation: 'add heightmap hill',
      nativeSymbol: 'TCOD_heightmap_add_hill',
    );
    _bindingsLibrary.TCOD_heightmap_add_hill(heightmap, x, y, radius, height);
  }

  void digHill(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double x,
    required double y,
    required double radius,
    required double height,
  }) {
    _hill(
      heightmap,
      x: x,
      y: y,
      radius: radius,
      height: height,
      operation: 'dig heightmap hill',
      nativeSymbol: 'TCOD_heightmap_dig_hill',
    );
    _bindingsLibrary.TCOD_heightmap_dig_hill(heightmap, x, y, radius, height);
  }

  void digBezier(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    List<({int x, int y})> points, {
    required double startRadius,
    required double startDepth,
    required double endRadius,
    required double endDepth,
  }) {
    _requireHeightmap(
      heightmap,
      'dig heightmap bezier',
      'TCOD_heightmap_dig_bezier',
    );
    requireExactTcodHeightmapPointCount(
      points.length,
      expected: 4,
      name: 'points',
    );
    requirePositiveFiniteTcodHeightmapValue(startRadius, 'startRadius');
    requireFiniteTcodHeightmapValue(startDepth, 'startDepth');
    requirePositiveFiniteTcodHeightmapValue(endRadius, 'endRadius');
    requireFiniteTcodHeightmapValue(endDepth, 'endDepth');
    withNativeAllocationScope((scope) {
      final pointsX = scope.allocateArray<ffi.Int>(4);
      final pointsY = scope.allocateArray<ffi.Int>(4);
      for (var index = 0; index < points.length; index += 1) {
        pointsX[index] = points[index].x;
        pointsY[index] = points[index].y;
      }
      _bindingsLibrary.TCOD_heightmap_dig_bezier(
        heightmap,
        pointsX,
        pointsY,
        startRadius,
        startDepth,
        endRadius,
        endDepth,
      );
    });
  }

  void rainErosion(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required int dropCount,
    required double erosionCoefficient,
    required double sedimentationCoefficient,
    required ffi.Pointer<bindings.TCOD_Random> random,
  }) {
    _requireHeightmap(
      heightmap,
      'apply heightmap rain erosion',
      'TCOD_heightmap_rain_erosion',
    );
    requireNonNegativeTcodHeightmapCount(dropCount, 'dropCount');
    requireFiniteTcodHeightmapValue(erosionCoefficient, 'erosionCoefficient');
    requireFiniteTcodHeightmapValue(
      sedimentationCoefficient,
      'sedimentationCoefficient',
    );
    _bindingsLibrary.TCOD_heightmap_rain_erosion(
      heightmap,
      dropCount,
      erosionCoefficient,
      sedimentationCoefficient,
      random,
    );
  }

  void kernelTransform(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    List<({int dx, int dy, double weight})> kernel, {
    required double minLevel,
    required double maxLevel,
  }) {
    _requireHeightmap(
      heightmap,
      'transform heightmap kernel',
      'TCOD_heightmap_kernel_transform',
    );
    requirePositiveTcodHeightmapCount(kernel.length, 'kernel.length');
    requireValidTcodHeightmapRange(min: minLevel, max: maxLevel);
    withNativeAllocationScope((scope) {
      final dx = scope.allocateArray<ffi.Int>(kernel.length);
      final dy = scope.allocateArray<ffi.Int>(kernel.length);
      final weight = scope.allocateArray<ffi.Float>(kernel.length);
      for (var index = 0; index < kernel.length; index += 1) {
        dx[index] = kernel[index].dx;
        dy[index] = kernel[index].dy;
        requireFiniteTcodHeightmapValue(
          kernel[index].weight,
          'kernel[$index].weight',
        );
        weight[index] = kernel[index].weight;
      }
      _bindingsLibrary.TCOD_heightmap_kernel_transform(
        heightmap,
        kernel.length,
        dx,
        dy,
        weight,
        minLevel,
        maxLevel,
      );
    });
  }

  void addVoronoi(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required int pointCount,
    required List<double> coefficients,
    required ffi.Pointer<bindings.TCOD_Random> random,
  }) {
    _requireHeightmap(
      heightmap,
      'add heightmap voronoi',
      'TCOD_heightmap_add_voronoi',
    );
    requirePositiveTcodHeightmapCount(pointCount, 'pointCount');
    requirePositiveTcodHeightmapCount(
      coefficients.length,
      'coefficients.length',
    );
    withNativeAllocationScope((scope) {
      final coefficientPointer = scope.allocateArray<ffi.Float>(
        coefficients.length,
      );
      for (var index = 0; index < coefficients.length; index += 1) {
        requireFiniteTcodHeightmapValue(
          coefficients[index],
          'coefficients[$index]',
        );
        coefficientPointer[index] = coefficients[index];
      }
      _bindingsLibrary.TCOD_heightmap_add_voronoi(
        heightmap,
        pointCount,
        coefficients.length,
        coefficientPointer,
        random,
      );
    });
  }

  void midPointDisplacement(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required ffi.Pointer<bindings.TCOD_Random> random,
    required double roughness,
  }) {
    _requireHeightmap(
      heightmap,
      'apply heightmap midpoint displacement',
      'TCOD_heightmap_mid_point_displacement',
    );
    requireFiniteTcodHeightmapValue(roughness, 'roughness');
    _bindingsLibrary.TCOD_heightmap_mid_point_displacement(
      heightmap,
      random,
      roughness,
    );
  }

  void addFbm(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    bindings.TCOD_noise_t noise, {
    required double mulX,
    required double mulY,
    required double addX,
    required double addY,
    required double octaves,
    required double delta,
    required double scale,
  }) {
    _fbm(
      heightmap,
      noise,
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
      operation: 'add heightmap fbm',
      nativeSymbol: 'TCOD_heightmap_add_fbm',
    );
    _bindingsLibrary.TCOD_heightmap_add_fbm(
      heightmap,
      noise,
      mulX,
      mulY,
      addX,
      addY,
      octaves,
      delta,
      scale,
    );
  }

  void scaleFbm(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    bindings.TCOD_noise_t noise, {
    required double mulX,
    required double mulY,
    required double addX,
    required double addY,
    required double octaves,
    required double delta,
    required double scale,
  }) {
    _fbm(
      heightmap,
      noise,
      mulX: mulX,
      mulY: mulY,
      addX: addX,
      addY: addY,
      octaves: octaves,
      delta: delta,
      scale: scale,
      operation: 'scale heightmap fbm',
      nativeSymbol: 'TCOD_heightmap_scale_fbm',
    );
    _bindingsLibrary.TCOD_heightmap_scale_fbm(
      heightmap,
      noise,
      mulX,
      mulY,
      addX,
      addY,
      octaves,
      delta,
      scale,
    );
  }

  void _combineHeightmaps(
    ffi.Pointer<bindings.TCOD_heightmap_t> first,
    ffi.Pointer<bindings.TCOD_heightmap_t> second,
    ffi.Pointer<bindings.TCOD_heightmap_t> output, {
    required String operation,
    required String nativeSymbol,
  }) {
    _requireHeightmap(first, operation, nativeSymbol);
    _requireHeightmap(second, operation, nativeSymbol);
    _requireHeightmap(output, operation, nativeSymbol);
  }

  void _hill(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap, {
    required double x,
    required double y,
    required double radius,
    required double height,
    required String operation,
    required String nativeSymbol,
  }) {
    _requireHeightmap(heightmap, operation, nativeSymbol);
    requireFiniteTcodHeightmapValue(x, 'x');
    requireFiniteTcodHeightmapValue(y, 'y');
    requirePositiveFiniteTcodHeightmapValue(radius, 'radius');
    requireFiniteTcodHeightmapValue(height, 'height');
  }

  void _fbm(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    bindings.TCOD_noise_t noise, {
    required double mulX,
    required double mulY,
    required double addX,
    required double addY,
    required double octaves,
    required double delta,
    required double scale,
    required String operation,
    required String nativeSymbol,
  }) {
    _requireHeightmap(heightmap, operation, nativeSymbol);
    requireNonNullPointer(
      noise,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
    requireFiniteTcodHeightmapValue(mulX, 'mulX');
    requireFiniteTcodHeightmapValue(mulY, 'mulY');
    requireFiniteTcodHeightmapValue(addX, 'addX');
    requireFiniteTcodHeightmapValue(addY, 'addY');
    requirePositiveFiniteTcodHeightmapValue(octaves, 'octaves');
    requireFiniteTcodHeightmapValue(delta, 'delta');
    requireFiniteTcodHeightmapValue(scale, 'scale');
  }

  void _requireHeightmap(
    ffi.Pointer<bindings.TCOD_heightmap_t> heightmap,
    String operation,
    String nativeSymbol,
  ) {
    requireNonNullPointer(
      heightmap,
      operation: operation,
      nativeSymbol: nativeSymbol,
    );
  }
}
