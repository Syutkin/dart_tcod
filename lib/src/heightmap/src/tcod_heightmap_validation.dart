void requirePositiveTcodHeightmapDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void requireValidTcodHeightmapCoordinates({
  required int width,
  required int height,
  required int x,
  required int y,
}) {
  requireTcodHeightmapCoordinate(x, maxExclusive: width, name: 'x');
  requireTcodHeightmapCoordinate(y, maxExclusive: height, name: 'y');
}

void requireTcodHeightmapCoordinate(
  int value, {
  required int maxExclusive,
  required String name,
}) {
  if (value < 0 || value >= maxExclusive) {
    throw RangeError.range(value, 0, maxExclusive - 1, name);
  }
}

void requireFiniteTcodHeightmapValue(double value, String name) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be finite');
  }
}

void requirePositiveFiniteTcodHeightmapValue(double value, String name) {
  requireFiniteTcodHeightmapValue(value, name);
  if (value <= 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void requireNonNegativeTcodHeightmapCount(int value, String name) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void requirePositiveTcodHeightmapCount(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void requireValidTcodHeightmapRange({
  required double min,
  required double max,
}) {
  requireFiniteTcodHeightmapValue(min, 'min');
  requireFiniteTcodHeightmapValue(max, 'max');
  if (min > max) {
    throw ArgumentError.value(min, 'min', 'must be <= max');
  }
}

void requireExactTcodHeightmapPointCount(
  int value, {
  required int expected,
  required String name,
}) {
  if (value != expected) {
    throw RangeError.value(
      value,
      name,
      'must contain exactly $expected points',
    );
  }
}
