import '../../bindings/tcod.g.dart' as bindings;

/// Libtcod noise sampling algorithm.
enum TcodNoiseAlgorithm {
  /// Perlin noise.
  perlin(bindings.TCOD_noise_type_t.TCOD_NOISE_PERLIN),

  /// Simplex noise.
  simplex(bindings.TCOD_noise_type_t.TCOD_NOISE_SIMPLEX),

  /// Wavelet noise.
  wavelet(bindings.TCOD_noise_type_t.TCOD_NOISE_WAVELET);

  const TcodNoiseAlgorithm(this.nativeValue);

  final bindings.TCOD_noise_type_t nativeValue;
}

/// Libtcod noise implementation mode.
enum TcodNoiseImplementation {
  /// Plain noise.
  simple,

  /// Fractional Brownian motion.
  fbm,

  /// Turbulence noise.
  turbulence,
}
