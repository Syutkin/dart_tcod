import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../noise/src/tcod_noise_config.dart';
import '../../noise/src/tcod_noise_validation.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for libtcod noise calls.
final class TcodNoiseNativeCalls {
  TcodNoiseNativeCalls(this._bindingsLibrary);

  factory TcodNoiseNativeCalls.forDefaultRuntime() {
    return TcodNoiseNativeCalls(tcodDefaultBindings());
  }

  factory TcodNoiseNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodNoiseNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Noise> createNoise({
    required int dimensions,
    required double hurst,
    required double lacunarity,
    required ffi.Pointer<bindings.TCOD_Random> random,
  }) {
    requireValidTcodNoiseDimensions(dimensions);
    requireFiniteTcodNoiseValue(hurst, 'hurst');
    requirePositiveFiniteTcodNoiseValue(lacunarity, 'lacunarity');

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_noise_new(
        dimensions,
        hurst,
        lacunarity,
        random,
      ),
      operation: 'create noise',
      nativeSymbol: 'TCOD_noise_new',
      fallbackMessage: 'Noise allocation returned NULL.',
    );
  }

  void deleteNoise(ffi.Pointer<bindings.TCOD_Noise> noise) {
    requireNonNullPointer(
      noise,
      operation: 'delete noise',
      nativeSymbol: 'TCOD_noise_delete',
    );
    _bindingsLibrary.TCOD_noise_delete(noise);
  }

  void setType(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    TcodNoiseAlgorithm algorithm,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'set noise algorithm',
      nativeSymbol: 'TCOD_noise_set_type',
    );
    _bindingsLibrary.TCOD_noise_set_type(noise, algorithm.nativeValue);
  }

  double get(ffi.Pointer<bindings.TCOD_Noise> noise, List<double> point) {
    requireNonNullPointer(
      noise,
      operation: 'sample noise',
      nativeSymbol: 'TCOD_noise_get',
    );
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get(noise, pointPointer);
    });
  }

  double getEx(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    List<double> point,
    TcodNoiseAlgorithm algorithm,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'sample noise',
      nativeSymbol: 'TCOD_noise_get_ex',
    );
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get_ex(
        noise,
        pointPointer,
        algorithm.nativeValue,
      );
    });
  }

  double getFbm(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    List<double> point,
    double octaves,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'sample fbm noise',
      nativeSymbol: 'TCOD_noise_get_fbm',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get_fbm(noise, pointPointer, octaves);
    });
  }

  double getFbmEx(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    List<double> point,
    double octaves,
    TcodNoiseAlgorithm algorithm,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'sample fbm noise',
      nativeSymbol: 'TCOD_noise_get_fbm_ex',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get_fbm_ex(
        noise,
        pointPointer,
        octaves,
        algorithm.nativeValue,
      );
    });
  }

  double getTurbulence(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    List<double> point,
    double octaves,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'sample turbulence noise',
      nativeSymbol: 'TCOD_noise_get_turbulence',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get_turbulence(
        noise,
        pointPointer,
        octaves,
      );
    });
  }

  double getTurbulenceEx(
    ffi.Pointer<bindings.TCOD_Noise> noise,
    List<double> point,
    double octaves,
    TcodNoiseAlgorithm algorithm,
  ) {
    requireNonNullPointer(
      noise,
      operation: 'sample turbulence noise',
      nativeSymbol: 'TCOD_noise_get_turbulence_ex',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return withNativeAllocationScope((scope) {
      final pointPointer = _allocatePoint(scope, point);
      return _bindingsLibrary.TCOD_noise_get_turbulence_ex(
        noise,
        pointPointer,
        octaves,
        algorithm.nativeValue,
      );
    });
  }

  List<double> getVectorized2D(
    ffi.Pointer<bindings.TCOD_Noise> noise, {
    required int width,
    required int height,
    required double originX,
    required double originY,
    required double stepX,
    required double stepY,
    required TcodNoiseAlgorithm algorithm,
  }) {
    _requireVectorized2DArgs(
      noise,
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      nativeSymbol: 'TCOD_noise_get_vectorized',
    );
    return _sampleVectorized2D(
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      sample: (sampleCount, x, y, out) {
        _bindingsLibrary.TCOD_noise_get_vectorized(
          noise,
          algorithm.nativeValue,
          sampleCount,
          x,
          y,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
      },
    );
  }

  List<double> getFbmVectorized2D(
    ffi.Pointer<bindings.TCOD_Noise> noise, {
    required int width,
    required int height,
    required double originX,
    required double originY,
    required double stepX,
    required double stepY,
    required double octaves,
    required TcodNoiseAlgorithm algorithm,
  }) {
    _requireVectorized2DArgs(
      noise,
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      nativeSymbol: 'TCOD_noise_get_fbm_vectorized',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return _sampleVectorized2D(
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      sample: (sampleCount, x, y, out) {
        _bindingsLibrary.TCOD_noise_get_fbm_vectorized(
          noise,
          algorithm.nativeValue,
          octaves,
          sampleCount,
          x,
          y,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
      },
    );
  }

  List<double> getTurbulenceVectorized2D(
    ffi.Pointer<bindings.TCOD_Noise> noise, {
    required int width,
    required int height,
    required double originX,
    required double originY,
    required double stepX,
    required double stepY,
    required double octaves,
    required TcodNoiseAlgorithm algorithm,
  }) {
    _requireVectorized2DArgs(
      noise,
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      nativeSymbol: 'TCOD_noise_get_turbulence_vectorized',
    );
    requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');
    return _sampleVectorized2D(
      width: width,
      height: height,
      originX: originX,
      originY: originY,
      stepX: stepX,
      stepY: stepY,
      sample: (sampleCount, x, y, out) {
        _bindingsLibrary.TCOD_noise_get_turbulence_vectorized(
          noise,
          algorithm.nativeValue,
          octaves,
          sampleCount,
          x,
          y,
          ffi.nullptr,
          ffi.nullptr,
          out,
        );
      },
    );
  }
}

ffi.Pointer<ffi.Float> _allocatePoint(
  NativeAllocationScope scope,
  List<double> point,
) {
  if (point.isEmpty || point.length > 4) {
    throw RangeError.range(point.length, 1, 4, 'point.length');
  }
  final pointPointer = scope.allocateArray<ffi.Float>(point.length);
  for (var index = 0; index < point.length; index += 1) {
    requireFiniteTcodNoiseValue(point[index], 'point[$index]');
    pointPointer[index] = point[index];
  }
  return pointPointer;
}

void _requireVectorized2DArgs(
  ffi.Pointer<bindings.TCOD_Noise> noise, {
  required int width,
  required int height,
  required double originX,
  required double originY,
  required double stepX,
  required double stepY,
  required String nativeSymbol,
}) {
  requireNonNullPointer(
    noise,
    operation: 'sample 2D noise grid',
    nativeSymbol: nativeSymbol,
  );
  requireValidTcodNoiseGridCellCount(width: width, height: height);
  requireFiniteTcodNoiseValue(originX, 'originX');
  requireFiniteTcodNoiseValue(originY, 'originY');
  requireFiniteTcodNoiseValue(stepX, 'stepX');
  requireFiniteTcodNoiseValue(stepY, 'stepY');
}

List<double> _sampleVectorized2D({
  required int width,
  required int height,
  required double originX,
  required double originY,
  required double stepX,
  required double stepY,
  required void Function(
    int sampleCount,
    ffi.Pointer<ffi.Float> x,
    ffi.Pointer<ffi.Float> y,
    ffi.Pointer<ffi.Float> out,
  )
  sample,
}) {
  final sampleCount = width * height;
  return withNativeAllocationScope((scope) {
    final xPointer = scope.allocateArray<ffi.Float>(sampleCount);
    final yPointer = scope.allocateArray<ffi.Float>(sampleCount);
    final outPointer = scope.allocateArray<ffi.Float>(sampleCount);

    for (var x = 0; x < width; x += 1) {
      for (var y = 0; y < height; y += 1) {
        final index = x * height + y;
        xPointer[index] = originX + x * stepX;
        yPointer[index] = originY + y * stepY;
      }
    }

    sample(sampleCount, xPointer, yPointer, outPointer);

    return List<double>.generate(sampleCount, (index) => outPointer[index]);
  });
}
