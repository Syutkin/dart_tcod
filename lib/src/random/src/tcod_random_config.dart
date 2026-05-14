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

void requireValidTcodRandomMean(num min, num max, num mean) {
  requireValidTcodRandomRange(min, max);
  if (mean < min || mean > max) {
    throw RangeError.value(mean, 'mean', 'must be between min and max');
  }
}

void requireValidTcodRandomDiceExpression(String expression) {
  if (expression.trim().isEmpty) {
    throw ArgumentError.value(expression, 'expression', 'must not be empty');
  }
}

void requireValidTcodRandomDiceValues({
  required int rolls,
  required int faces,
  required double multiplier,
  required double addSub,
}) {
  if (rolls <= 0) {
    throw RangeError.range(rolls, 1, null, 'rolls');
  }
  if (faces <= 0) {
    throw RangeError.range(faces, 1, null, 'faces');
  }
  if (!multiplier.isFinite) {
    throw ArgumentError.value(multiplier, 'multiplier', 'must be finite');
  }
  if (!addSub.isFinite) {
    throw ArgumentError.value(addSub, 'addSub', 'must be finite');
  }
}
