void requirePositiveTcodMapDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void requireNonNegativeTcodMapRadius(int value, String name) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void requireValidTcodMapCoordinates({
  required int width,
  required int height,
  required int x,
  required int y,
}) {
  requireTcodMapCoordinate(x, maxExclusive: width, name: 'x');
  requireTcodMapCoordinate(y, maxExclusive: height, name: 'y');
}

void requireTcodMapCoordinate(
  int value, {
  required int maxExclusive,
  required String name,
}) {
  if (value < 0 || value >= maxExclusive) {
    throw RangeError.range(value, 0, maxExclusive - 1, name);
  }
}
