void requireValidTcodNoiseDimensions(int dimensions) {
  if (dimensions < 1 || dimensions > 4) {
    throw RangeError.range(dimensions, 1, 4, 'dimensions');
  }
}

void requireFiniteTcodNoiseValue(double value, String name) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be finite');
  }
}

void requirePositiveFiniteTcodNoiseValue(double value, String name) {
  requireFiniteTcodNoiseValue(value, name);
  if (value <= 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void requireValidTcodNoiseSeedPair({
  required int? seed,
  required Object? random,
}) {
  if (seed != null && random != null) {
    throw ArgumentError('Pass either seed or random, not both.', 'seed');
  }
}
