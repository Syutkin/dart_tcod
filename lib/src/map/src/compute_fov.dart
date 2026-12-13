import 'tcod_fov_algorithm.dart';
import 'tcod_map.dart';
import 'tcod_map_validation.dart';

/// Return a new visibility mask for [origin] on a rectangular map.
///
/// Both [transparency] and the result are indexed as `[x][y]`. A true input
/// cell lets light pass. A true output cell is visible from [origin].
/// A [maxRadius] of zero lets libtcod calculate FOV without a radius limit.
/// Use [lightWalls] to control whether opaque walls are lit.
List<List<bool>> computeFov(
  List<List<bool>> transparency,
  ({int x, int y}) origin, {
  int maxRadius = 0,
  bool lightWalls = true,
  TcodFovAlgorithm algorithm = TcodFovAlgorithm.basic,
}) {
  if (transparency.isEmpty || transparency.first.isEmpty) {
    throw ArgumentError('The transparency grid must have at least one cell.');
  }
  final width = transparency.length;
  final height = transparency.first.length;
  if (transparency.any((column) => column.length != height)) {
    throw ArgumentError('All transparency columns must have the same height.');
  }
  requireValidTcodMapCoordinates(
    width: width,
    height: height,
    x: origin.x,
    y: origin.y,
  );
  requireNonNegativeTcodMapRadius(maxRadius, 'maxRadius');

  final map = TcodMap.create(width: width, height: height);
  try {
    for (var x = 0; x < width; x++) {
      final column = transparency[x];
      for (var y = 0; y < height; y++) {
        map.setProperties(x, y, transparent: column[y], walkable: false);
      }
    }
    map.computeFov(
      origin.x,
      origin.y,
      maxRadius: maxRadius,
      lightWalls: lightWalls,
      algorithm: algorithm,
    );
    return List.generate(
      width,
      (x) => List.generate(height, (y) => map.isInFov(x, y)),
    );
  } finally {
    map.dispose();
  }
}
