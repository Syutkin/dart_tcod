void requirePositiveTcodBspDimension(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}

void requireNonNegativeTcodBspDepth(int value, String name) {
  if (value < 0) {
    throw RangeError.range(value, 0, null, name);
  }
}

void requirePositiveFiniteTcodBspRatio(double value, String name) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(value, name, 'must be finite and positive');
  }
}

void requireValidTcodBspSplitPosition({
  required int x,
  required int y,
  required int width,
  required int height,
  required bool horizontal,
  required int position,
}) {
  final min = horizontal ? y : x;
  final max = horizontal ? y + height : x + width;
  if (position <= min || position >= max) {
    throw RangeError.value(
      position,
      'position',
      'must be strictly inside the selected BSP axis',
    );
  }
}
