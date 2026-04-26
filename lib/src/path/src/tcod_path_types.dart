typedef TcodPathPoint = ({int x, int y});

void requireValidTcodPathDiagonalCost(double value) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(
      value,
      'diagonalCost',
      'must be finite and positive',
    );
  }
}
