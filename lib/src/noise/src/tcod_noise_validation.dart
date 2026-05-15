void requireValidTcodNoiseDimensions(int dimensions) {
  if (dimensions < 1 || dimensions > 4) {
    throw RangeError.range(dimensions, 1, 4, 'dimensions');
  }
}

void requirePositiveTcodNoiseGridSize(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

int requireValidTcodNoiseGridCellCount({
  required int width,
  required int height,
}) {
  requirePositiveTcodNoiseGridSize(width, 'width');
  requirePositiveTcodNoiseGridSize(height, 'height');
  const maxNativeCellCount = 0x7fffffff;
  if (width > maxNativeCellCount ~/ height) {
    throw RangeError.range(
      width * height,
      1,
      maxNativeCellCount,
      'width * height',
    );
  }
  return width * height;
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
