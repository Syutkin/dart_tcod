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
    required TcodNoiseAlgorithm algorithm,
    required TcodNoiseImplementation implementation,
    required double octaves,
    required TcodRandom? ownedRandom,
    required TcodRandom? borrowedRandom,
  }) : _algorithm = algorithm,
       _implementation = implementation,
       _octaves = octaves,
       _ownedRandom = ownedRandom,
       _borrowedRandom = borrowedRandom;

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

double _noopSampleNativeTurbulence(
  ffi.Pointer<bindings.TCOD_Noise> nativeNoise,
  List<double> point,
  double octaves,
  TcodNoiseAlgorithm algorithm,
) {
  return 0;
}
