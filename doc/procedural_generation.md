# Procedural Generation

`dart_tcod` includes several native-backed tools that are useful for dungeon
generation: random numbers, BSP trees, scalar noise, and heightmaps.

The tutorial example in `example/` uses all of these through
`generateDungeonRandom(...)`. Each new floor can be generated with classic
rectangular rooms, BSP room partitioning, noise caves, or heightmap caves.

## Classic Rectangular Rooms

The original tutorial-style generator, `generateDungeon(...)`, is the simplest
flow and does not need a native spatial structure:

1. Try up to `maxRooms` random rectangles.
2. Reject rooms that overlap existing rooms.
3. Carve accepted room interiors into floor tiles.
4. Connect each new room to the previous room with an L-shaped tunnel.
5. Place the player in the first room and stairs in the last room.

```dart
final newRoom = RectangularRoom(x, y, roomWidth, roomHeight);
if (rooms.any(newRoom.intersects)) {
  continue;
}

for (final point in newRoom.inner) {
  dungeon.setTile(point.x, point.y, tileTypes.floor);
}

if (rooms.isNotEmpty) {
  for (final point in tunnelBetween(rooms.last.center, newRoom.center, rng)) {
    dungeon.setTile(point.x, point.y, tileTypes.floor);
  }
}
```

This style is predictable and easy to tune. It produces separated rooms joined
by corridors, which is useful for traditional roguelike floors.

## BSP Rooms

`generateDungeonBsp(...)` uses `TcodBsp` to partition the map into leaves before
placing rooms. The root BSP owns the native tree, and child nodes are borrowed
views, so the root is disposed when generation is finished.

1. Create one root BSP covering the map.
2. Split it recursively with the tutorial RNG.
3. Iterate leaf nodes and carve one room inside each valid leaf.
4. Connect room centers with the same L-shaped tunnel helper.
5. Reuse room-based entity and light placement.

```dart
final bsp = TcodBsp.create(x: 0, y: 0, width: mapWidth, height: mapHeight);

try {
  bsp.splitRecursive(
    depth: depth,
    minWidth: roomMinSize + 2,
    minHeight: roomMinSize + 2,
    random: rng,
  );

  for (final leaf in bsp.preOrder().where((node) => node.isLeaf)) {
    final room = roomInBspLeaf(leaf, rng: rng);
    if (room == null) {
      continue;
    }
    // Carve and connect the room.
  }
} finally {
  bsp.dispose();
}
```

BSP gives the generator more global structure than blind random room placement:
rooms are distributed by the tree partitions instead of only by rejection
sampling.

## Noise Caves

`generateDungeonNoise(...)` samples `TcodNoise` over the map to make large cave
areas. Noise is good for organic shapes, but it can produce disconnected floor
regions, so the tutorial runs a connectivity pass afterward.

1. Create 2D fBm noise using the same tutorial RNG.
2. Sample the map with `sampleGrid2D(...)`.
3. Add a small center bias so the cave is likely to have a playable core.
4. Threshold the sampled value into floor or wall.
5. Flood-fill regions and connect separated regions with tunnels.

```dart
final noise = TcodNoise.create(
  dimensions: 2,
  random: rng,
  implementation: TcodNoiseImplementation.fbm,
  octaves: 4,
);

try {
  final values = noise.sampleGrid2D(
    width: mapWidth,
    height: mapHeight,
    stepX: 0.075,
    stepY: 0.075,
  );
  final value = values[x][y];
  final isFloor = value + centerBias > -0.18;
} finally {
  noise.dispose();
}
```

The noise generator is useful when you want one broad connected cavern rather
than distinct rooms.

## Heightmap Caves

`TcodHeightmap` stores a native grid of floating-point terrain values. A common
flow is:

1. Create a heightmap with the same size as the dungeon.
2. Add broad terrain variation with midpoint displacement and fBm noise.
3. Push values toward cave-like shapes with hills and rain erosion.
4. Normalize the values into a predictable range.
5. Threshold each cell into floor or wall tiles.
6. Connect disconnected floor regions with tunnels.

The tutorial keeps this flow in `generateDungeonHeightmap(...)`:

```dart
final heightmap = TcodHeightmap.create(width: mapWidth, height: mapHeight);
final noise = TcodNoise.create(
  dimensions: 2,
  random: rng,
  implementation: TcodNoiseImplementation.fbm,
);

try {
  heightmap.midPointDisplacement(random: rng, roughness: 0.65);
  heightmap.addFbm(noise, mulX: 0.09, mulY: 0.09, octaves: 4, scale: 0.55);
  heightmap.addHill(
    x: mapWidth / 2,
    y: mapHeight / 2,
    radius: math.min(mapWidth, mapHeight) * 0.35,
    height: 1.2,
  );
  heightmap.rainErosion(
    dropCount: math.max(60, mapWidth * mapHeight ~/ 7),
    erosionCoefficient: 0.04,
    sedimentationCoefficient: 0.03,
    random: rng,
  );
  heightmap.normalize();

  final isFloor = heightmap.getValue(x, y) > 0.52;
} finally {
  noise.dispose();
  heightmap.dispose();
}
```

For playability, the example keeps map borders closed, biases floors toward the
center of the map, flood-fills floor regions, and connects separated regions
with tunnels before placing the player, stairs, items, monsters, and light
sources.

For a broader user-facing overview of `TcodHeightmap` operations, including
cell access, terrain shaping, noise-backed generation, and disposal rules, read
[`heightmaps.md`](heightmaps.md).
