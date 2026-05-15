# Heightmaps

`TcodHeightmap` owns a native grid of floating-point values. It is useful for
terrain generation, cave masks, island masks, erosion experiments, and any
workflow where a continuous scalar field is easier to shape than boolean tiles.

Use the public package entrypoint:

```dart
import 'package:dart_tcod/dart_tcod.dart';
```

Call `dispose()` when a heightmap is no longer needed.

## Basic Cell Access

```dart
final heightmap = TcodHeightmap.create(width: 80, height: 45);

try {
  heightmap.clear();
  heightmap.addHill(x: 40, y: 22, radius: 18, height: 1);
  heightmap.normalize();

  final center = heightmap.getValue(40, 22);
  final range = heightmap.getMinMax();
} finally {
  heightmap.dispose();
}
```

Useful query helpers include:

- `getValue(...)` and `setValue(...)`;
- `getInterpolatedValue(...)`;
- `getSlope(...)`;
- `getNormal(...)`;
- `getMinMax()`;
- `countCells(...)`;
- `hasLandOnBorder(...)`.

## Shaping A Heightmap

Heightmaps support whole-map transforms and terrain operations:

- `clear()`, `add(...)`, `scale(...)`, `clamp(...)`, and `normalize(...)`;
- `copyFrom(...)`;
- `addHeightmap(...)`, `multiplyHeightmap(...)`, and `lerpHeightmap(...)`;
- `addHill(...)`, `digHill(...)`, and `digBezier(...)`;
- `rainErosion(...)`;
- `kernelTransform(...)`;
- `addVoronoi(...)`;
- `midPointDisplacement(...)`;
- `addFbm(...)` and `scaleFbm(...)`.

Heightmaps can be combined with `TcodRandom` and `TcodNoise` for richer
generation. The heightmap owns only itself; random and noise values are borrowed
for each call and must remain alive while the call runs.

```dart
final rng = TcodRandom.create(seed: 12345);
final noise = TcodNoise.create(
  dimensions: 2,
  random: rng,
  implementation: TcodNoiseImplementation.fbm,
);
final heightmap = TcodHeightmap.create(width: 80, height: 45);

try {
  heightmap.midPointDisplacement(random: rng, roughness: 0.65);
  heightmap.addFbm(
    noise,
    mulX: 0.08,
    mulY: 0.08,
    octaves: 4,
    scale: 0.5,
  );
  heightmap.rainErosion(
    dropCount: 500,
    erosionCoefficient: 0.04,
    sedimentationCoefficient: 0.03,
    random: rng,
  );
  heightmap.normalize();

  final isFloor = heightmap.getValue(x, y) > 0.52;
} finally {
  heightmap.dispose();
  noise.dispose();
  rng.dispose();
}
```

## Cave Generation Flow

For cave generation, a practical flow is:

1. Create one heightmap at dungeon size.
2. Add broad structure with midpoint displacement.
3. Add local variation with fBm noise and hills.
4. Optionally smooth or erode the field.
5. Normalize to a stable range.
6. Threshold each cell into floor or wall.
7. Run a connectivity pass before placing actors and stairs.

The tutorial example implements this in `generateDungeonHeightmap(...)`.

Related guides:

- Procedural generation: [`procedural_generation.md`](procedural_generation.md)
- Native resource ownership: [`wrapper_ownership.md`](wrapper_ownership.md)
