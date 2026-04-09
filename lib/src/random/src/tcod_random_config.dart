import '../../bindings/tcod.g.dart' as bindings;

const int maxTcodRandomSeed = 0xFFFFFFFF;

/// Public-safe RNG algorithm selection for the first random wrapper slice.
enum TcodRandomAlgorithm {
  mersenneTwister(0),
  cmwc(1);

  const TcodRandomAlgorithm(this.value);

  final int value;
}

/// Public-safe distribution selection for the first random wrapper slice.
enum TcodRandomDistribution {
  linear(0),
  gaussian(1),
  gaussianRange(2),
  gaussianInverse(3),
  gaussianRangeInverse(4);

  const TcodRandomDistribution(this.value);

  final int value;
}

extension TcodRandomAlgorithmBindings on TcodRandomAlgorithm {
  bindings.TCOD_random_algo_t get nativeValue =>
      bindings.TCOD_random_algo_t.fromValue(value);
}

extension TcodRandomDistributionBindings on TcodRandomDistribution {
  bindings.TCOD_distribution_t get nativeValue =>
      bindings.TCOD_distribution_t.fromValue(value);
}

void requireValidTcodRandomSeed(int seed) {
  if (seed < 0 || seed > maxTcodRandomSeed) {
    throw RangeError.range(seed, 0, maxTcodRandomSeed, 'seed');
  }
}

void requireValidTcodRandomRange(num min, num max) {
  if (max < min) {
    throw ArgumentError.value(
      max,
      'max',
      'must be greater than or equal to min',
    );
  }
}
