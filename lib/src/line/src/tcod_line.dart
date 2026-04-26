/// Bresenham line helpers.
final class TcodLine {
  const TcodLine._();

  /// Return a Bresenham line from [start] to [end], including both endpoints.
  static List<({int x, int y})> bresenham(
    ({int x, int y}) start,
    ({int x, int y}) end,
  ) {
    if (_isAfter(start, end)) {
      return bresenham(end, start).reversed.toList(growable: false);
    }

    final dx = (end.x - start.x).abs();
    final dy = (end.y - start.y).abs();
    final stepX = start.x <= end.x ? 1 : -1;
    final stepY = start.y <= end.y ? 1 : -1;
    final points = <({int x, int y})>[];

    var x = start.x;
    var y = start.y;
    if (dx >= dy) {
      var error = -(dx ~/ 2);
      for (var index = 0; index <= dx; index++) {
        points.add((x: x, y: y));
        x += stepX;
        error += dy;
        if (error > 0) {
          y += stepY;
          error -= dx;
        }
      }
    } else {
      var error = -(dy ~/ 2);
      for (var index = 0; index <= dy; index++) {
        points.add((x: x, y: y));
        y += stepY;
        error += dx;
        if (error > 0) {
          x += stepX;
          error -= dy;
        }
      }
    }

    return List.unmodifiable(points);
  }

  static bool _isAfter(({int x, int y}) start, ({int x, int y}) end) {
    return start.x > end.x || (start.x == end.x && start.y > end.y);
  }
}
