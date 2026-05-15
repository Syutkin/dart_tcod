import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../random/src/tcod_random.dart';
import '../../wrapper/wrapper.dart';
import 'tcod_noise_config.dart';
import 'tcod_noise_validation.dart';

typedef CreateNativeNoiseCallback =
    ffi.Pointer<bindings.TCOD_Noise> Function({
      required int dimensions,
      required double hurst,
      required double lacunarity,
      required ffi.Pointer<bindings.TCOD_Random> random,
    });
typedef DeleteNativeNoiseCallback =
    void Function(ffi.Pointer<bindings.TCOD_Noise> nativeNoise);
typedef SetNativeNoiseAlgorithmCallback =
    void Function(
      ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
      TcodNoiseAlgorithm algorithm,
    );
typedef SampleNativeNoiseCallback =
    double Function(
      ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
      List<double> point,
      TcodNoiseAlgorithm algorithm,
    );
typedef SampleNativeNoiseOctavesCallback =
    double Function(
      ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
      List<double> point,
      double octaves,
      TcodNoiseAlgorithm algorithm,
    );
typedef SampleNativeNoiseGrid2DCallback =
    List<double> Function(
      ffi.Pointer<bindings.TCOD_Noise> nativeNoise, {
      required int width,
      required int height,
      required double originX,
      required double originY,
      required double stepX,
      required double stepY,
      required TcodNoiseAlgorithm algorithm,
    });
typedef SampleNativeNoiseGrid2DOctavesCallback =
    List<double> Function(
      ffi.Pointer<bindings.TCOD_Noise> nativeNoise, {
      required int width,
      required int height,
      required double originX,
      required double originY,
      required double stepX,
      required double stepY,
      required double octaves,
      required TcodNoiseAlgorithm algorithm,
    });

/// Safe owner for a native libtcod noise sampler.
final class TcodNoise extends OwnedNativeResource {
  TcodNoise._(
    this.dimensions,
    this.hurst,
    this.lacunarity,
    this._nativeNoise,
    this._deleteNativeNoise,
    this._setNativeAlgorithm,
    this._sampleNativeNoise,
    this._sampleNativeFbm,
    this._sampleNativeTurbulence, {
    required SampleNativeNoiseGrid2DCallback sampleNativeGrid2D,
    required SampleNativeNoiseGrid2DOctavesCallback sampleNativeFbmGrid2D,
    required SampleNativeNoiseGrid2DOctavesCallback
    sampleNativeTurbulenceGrid2D,
    required TcodNoiseAlgorithm algorithm,
    required TcodNoiseImplementation implementation,
    required double octaves,
    required TcodRandom? ownedRandom,
    required TcodRandom? borrowedRandom,
  }) : _algorithm = algorithm,
       _implementation = implementation,
       _octaves = octaves,
       _ownedRandom = ownedRandom,
       _borrowedRandom = borrowedRandom,
       _sampleNativeGrid2D = sampleNativeGrid2D,
       _sampleNativeFbmGrid2D = sampleNativeFbmGrid2D,
       _sampleNativeTurbulenceGrid2D = sampleNativeTurbulenceGrid2D;

  /// Create a configurable native noise sampler.
  factory TcodNoise.create({
    required int dimensions,
    TcodNoiseAlgorithm algorithm = TcodNoiseAlgorithm.simplex,
    TcodNoiseImplementation implementation = TcodNoiseImplementation.simple,
    double hurst = 0.5,
    double lacunarity = 2.0,
    double octaves = 4.0,
    int? seed,
    TcodRandom? random,
  }) {
    requireValidTcodNoiseSeedPair(seed: seed, random: random);

    TcodRandom? ownedRandom;
    try {
      if (seed != null) {
        ownedRandom = TcodRandom.create(seed: seed);
      }
      final nativeCalls = TcodNoiseNativeCalls.forDefaultRuntime();
      final effectiveRandom = ownedRandom ?? random;
      final nativeRandom = effectiveRandom == null
          ? ffi.nullptr
          : nativeRandomHandleForOperation(
              effectiveRandom,
              operation: 'create noise',
            );
      return _createTcodNoise(
        dimensions: dimensions,
        algorithm: algorithm,
        implementation: implementation,
        hurst: hurst,
        lacunarity: lacunarity,
        octaves: octaves,
        ownedRandom: ownedRandom,
        borrowedRandom: random,
        nativeRandom: nativeRandom,
        createNativeNoise: nativeCalls.createNoise,
        deleteNativeNoise: nativeCalls.deleteNoise,
        setNativeAlgorithm: nativeCalls.setType,
        sampleNativeNoise: nativeCalls.getEx,
        sampleNativeFbm: nativeCalls.getFbmEx,
        sampleNativeTurbulence: nativeCalls.getTurbulenceEx,
        sampleNativeGrid2D: nativeCalls.getVectorized2D,
        sampleNativeFbmGrid2D: nativeCalls.getFbmVectorized2D,
        sampleNativeTurbulenceGrid2D: nativeCalls.getTurbulenceVectorized2D,
      );
    } catch (_) {
      ownedRandom?.dispose();
      rethrow;
    }
  }

  /// Number of dimensions sampled by this noise generator.
  final int dimensions;

  /// Hurst exponent used when the native noise object was created.
  final double hurst;

  /// Lacunarity used when the native noise object was created.
  final double lacunarity;

  ffi.Pointer<bindings.TCOD_Noise> _nativeNoise;
  final DeleteNativeNoiseCallback _deleteNativeNoise;
  final SetNativeNoiseAlgorithmCallback _setNativeAlgorithm;
  final SampleNativeNoiseCallback _sampleNativeNoise;
  final SampleNativeNoiseOctavesCallback _sampleNativeFbm;
  final SampleNativeNoiseOctavesCallback _sampleNativeTurbulence;
  final SampleNativeNoiseGrid2DCallback _sampleNativeGrid2D;
  final SampleNativeNoiseGrid2DOctavesCallback _sampleNativeFbmGrid2D;
  final SampleNativeNoiseGrid2DOctavesCallback _sampleNativeTurbulenceGrid2D;
  final TcodRandom? _ownedRandom;
  final TcodRandom? _borrowedRandom;
  TcodNoiseAlgorithm _algorithm;
  TcodNoiseImplementation _implementation;
  double _octaves;

  /// Current noise algorithm.
  TcodNoiseAlgorithm get algorithm => _algorithm;

  set algorithm(TcodNoiseAlgorithm value) {
    ensureNotDisposed('set algorithm');
    _ensureBorrowedRandomNotDisposed('set algorithm');
    _setNativeAlgorithm(
      nativeNoiseHandleForOperation(this, operation: 'set algorithm'),
      value,
    );
    _algorithm = value;
  }

  /// Current noise implementation.
  TcodNoiseImplementation get implementation => _implementation;

  set implementation(TcodNoiseImplementation value) {
    ensureNotDisposed('set implementation');
    _implementation = value;
  }

  /// Level of detail used for fBm and turbulence sampling.
  double get octaves => _octaves;

  set octaves(double value) {
    ensureNotDisposed('set octaves');
    requirePositiveFiniteTcodNoiseValue(value, 'octaves');
    _octaves = value;
  }

  /// Return the noise value at the `(x, y, z, w)` point.
  double getPoint({double x = 0, double y = 0, double z = 0, double w = 0}) {
    ensureNotDisposed('getPoint');
    _ensureBorrowedRandomNotDisposed('getPoint');
    final point = _pointForDimensions(x: x, y: y, z: z, w: w);
    final nativeNoise = nativeNoiseHandleForOperation(
      this,
      operation: 'getPoint',
    );
    return switch (implementation) {
      TcodNoiseImplementation.simple => _sampleNativeNoise(
        nativeNoise,
        point,
        algorithm,
      ),
      TcodNoiseImplementation.fbm => _sampleNativeFbm(
        nativeNoise,
        point,
        octaves,
        algorithm,
      ),
      TcodNoiseImplementation.turbulence => _sampleNativeTurbulence(
        nativeNoise,
        point,
        octaves,
        algorithm,
      ),
    };
  }

  /// Return a two-dimensional grid of noise values.
  ///
  /// The returned grid is column-major and should be accessed as
  /// `values[x][y]`, matching the package's tile buffer conventions.
  List<List<double>> sampleGrid2D({
    required int width,
    required int height,
    double originX = 0,
    double originY = 0,
    double stepX = 1,
    double stepY = 1,
  }) {
    ensureNotDisposed('sampleGrid2D');
    _ensureBorrowedRandomNotDisposed('sampleGrid2D');
    _require2DNoise('sampleGrid2D');
    requireValidTcodNoiseGridCellCount(width: width, height: height);
    requireFiniteTcodNoiseValue(originX, 'originX');
    requireFiniteTcodNoiseValue(originY, 'originY');
    requireFiniteTcodNoiseValue(stepX, 'stepX');
    requireFiniteTcodNoiseValue(stepY, 'stepY');

    final nativeNoise = nativeNoiseHandleForOperation(
      this,
      operation: 'sampleGrid2D',
    );
    final flatSamples = switch (implementation) {
      TcodNoiseImplementation.simple => _sampleNativeGrid2D(
        nativeNoise,
        width: width,
        height: height,
        originX: originX,
        originY: originY,
        stepX: stepX,
        stepY: stepY,
        algorithm: algorithm,
      ),
      TcodNoiseImplementation.fbm => _sampleNativeFbmGrid2D(
        nativeNoise,
        width: width,
        height: height,
        originX: originX,
        originY: originY,
        stepX: stepX,
        stepY: stepY,
        octaves: octaves,
        algorithm: algorithm,
      ),
      TcodNoiseImplementation.turbulence => _sampleNativeTurbulenceGrid2D(
        nativeNoise,
        width: width,
        height: height,
        originX: originX,
        originY: originY,
        stepX: stepX,
        stepY: stepY,
        octaves: octaves,
        algorithm: algorithm,
      ),
    };
    return _gridFromFlatSamples(flatSamples, width: width, height: height);
  }

  @override
  void disposeResource() {
    final nativeNoise = _nativeNoise;
    _nativeNoise = ffi.nullptr;
    _deleteNativeNoise(nativeNoise);
    _ownedRandom?.dispose();
  }

  void _ensureBorrowedRandomNotDisposed(String operation) {
    final random = _borrowedRandom;
    if (random == null) {
      return;
    }
    nativeRandomHandleForOperation(random, operation: '$operation random');
  }

  void _require2DNoise(String operation) {
    if (dimensions != 2) {
      throw StateError('$operation requires a 2D noise object.');
    }
  }

  List<double> _pointForDimensions({
    required double x,
    required double y,
    required double z,
    required double w,
  }) {
    final coordinates = <double>[x, y, z, w];
    for (var index = 0; index < coordinates.length; index += 1) {
      requireFiniteTcodNoiseValue(coordinates[index], _coordinateNames[index]);
    }
    return coordinates.take(dimensions).toList(growable: false);
  }
}

TcodNoise createTcodNoiseForTest({
  required int dimensions,
  TcodNoiseAlgorithm algorithm = TcodNoiseAlgorithm.simplex,
  TcodNoiseImplementation implementation = TcodNoiseImplementation.simple,
  double hurst = 0.5,
  double lacunarity = 2.0,
  double octaves = 4.0,
  TcodRandom? random,
  ffi.Pointer<bindings.TCOD_Random>? nativeRandom,
  required CreateNativeNoiseCallback createNativeNoise,
  required DeleteNativeNoiseCallback deleteNativeNoise,
  SetNativeNoiseAlgorithmCallback setNativeAlgorithm = _noopSetNativeAlgorithm,
  SampleNativeNoiseCallback sampleNativeNoise = _noopSampleNativeNoise,
  SampleNativeNoiseOctavesCallback sampleNativeFbm = _noopSampleNativeFbm,
  SampleNativeNoiseOctavesCallback sampleNativeTurbulence =
      _noopSampleNativeTurbulence,
  SampleNativeNoiseGrid2DCallback sampleNativeGrid2D = _noopSampleNativeGrid2D,
  SampleNativeNoiseGrid2DOctavesCallback sampleNativeFbmGrid2D =
      _noopSampleNativeFbmGrid2D,
  SampleNativeNoiseGrid2DOctavesCallback sampleNativeTurbulenceGrid2D =
      _noopSampleNativeFbmGrid2D,
}) {
  return _createTcodNoise(
    dimensions: dimensions,
    algorithm: algorithm,
    implementation: implementation,
    hurst: hurst,
    lacunarity: lacunarity,
    octaves: octaves,
    ownedRandom: null,
    borrowedRandom: random,
    nativeRandom: random == null
        ? nativeRandom ?? ffi.nullptr
        : nativeRandomHandleForOperation(random, operation: 'create noise'),
    createNativeNoise: createNativeNoise,
    deleteNativeNoise: deleteNativeNoise,
    setNativeAlgorithm: setNativeAlgorithm,
    sampleNativeNoise: sampleNativeNoise,
    sampleNativeFbm: sampleNativeFbm,
    sampleNativeTurbulence: sampleNativeTurbulence,
    sampleNativeGrid2D: sampleNativeGrid2D,
    sampleNativeFbmGrid2D: sampleNativeFbmGrid2D,
    sampleNativeTurbulenceGrid2D: sampleNativeTurbulenceGrid2D,
  );
}

TcodNoise _createTcodNoise({
  required int dimensions,
  required TcodNoiseAlgorithm algorithm,
  required TcodNoiseImplementation implementation,
  required double hurst,
  required double lacunarity,
  required double octaves,
  required TcodRandom? ownedRandom,
  required TcodRandom? borrowedRandom,
  required ffi.Pointer<bindings.TCOD_Random> nativeRandom,
  required CreateNativeNoiseCallback createNativeNoise,
  required DeleteNativeNoiseCallback deleteNativeNoise,
  required SetNativeNoiseAlgorithmCallback setNativeAlgorithm,
  required SampleNativeNoiseCallback sampleNativeNoise,
  required SampleNativeNoiseOctavesCallback sampleNativeFbm,
  required SampleNativeNoiseOctavesCallback sampleNativeTurbulence,
  required SampleNativeNoiseGrid2DCallback sampleNativeGrid2D,
  required SampleNativeNoiseGrid2DOctavesCallback sampleNativeFbmGrid2D,
  required SampleNativeNoiseGrid2DOctavesCallback sampleNativeTurbulenceGrid2D,
}) {
  requireValidTcodNoiseDimensions(dimensions);
  requireFiniteTcodNoiseValue(hurst, 'hurst');
  requirePositiveFiniteTcodNoiseValue(lacunarity, 'lacunarity');
  requirePositiveFiniteTcodNoiseValue(octaves, 'octaves');

  final nativeNoise = createNativeNoise(
    dimensions: dimensions,
    hurst: hurst,
    lacunarity: lacunarity,
    random: nativeRandom,
  );
  try {
    setNativeAlgorithm(nativeNoise, algorithm);
  } catch (_) {
    deleteNativeNoise(nativeNoise);
    ownedRandom?.dispose();
    rethrow;
  }

  final noise = TcodNoise._(
    dimensions,
    hurst,
    lacunarity,
    nativeNoise,
    deleteNativeNoise,
    setNativeAlgorithm,
    sampleNativeNoise,
    sampleNativeFbm,
    sampleNativeTurbulence,
    sampleNativeGrid2D: sampleNativeGrid2D,
    sampleNativeFbmGrid2D: sampleNativeFbmGrid2D,
    sampleNativeTurbulenceGrid2D: sampleNativeTurbulenceGrid2D,
    algorithm: algorithm,
    implementation: implementation,
    octaves: octaves,
    ownedRandom: ownedRandom,
    borrowedRandom: borrowedRandom,
  );
  noise.registerNativeFinalizer(nativeNoise, deleteNativeNoise);
  return noise;
}

ffi.Pointer<bindings.TCOD_Noise> nativeNoiseHandleForOperation(
  TcodNoise noise, {
  required String operation,
}) {
  noise.ensureNotDisposed(operation);
  return noise._nativeNoise;
}

const _coordinateNames = <String>['x', 'y', 'z', 'w'];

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

List<List<double>> _gridFromFlatSamples(
  List<double> samples, {
  required int width,
  required int height,
}) {
  final expectedLength = width * height;
  if (samples.length != expectedLength) {
    throw StateError(
      'Expected $expectedLength noise samples, got ${samples.length}.',
    );
  }
  return List<List<double>>.generate(
    width,
    (x) => List<double>.generate(height, (y) => samples[x * height + y]),
  );
}

double _noopSampleNativeTurbulence(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
  List<double> point,
  double octaves,
  TcodNoiseAlgorithm algorithm,
) {
  return 0;
}
