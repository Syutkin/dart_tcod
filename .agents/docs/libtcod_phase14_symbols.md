# Phase 14 Heightmap Symbols

P14-01 selects the raw `TCOD_heightmap_*` subset for the first safe
`TcodHeightmap` wrapper. This is an inventory only; public wrapper behavior is
owned by P14-02.

## Selected Raw Subset

### Lifecycle

- `TCOD_heightmap_new`
- `TCOD_heightmap_delete`

### Cell And Query APIs

- `TCOD_heightmap_get_value`
- `TCOD_heightmap_set_value`
- `TCOD_heightmap_get_interpolated_value`
- `TCOD_heightmap_get_slope`
- `TCOD_heightmap_get_normal`
- `TCOD_heightmap_get_minmax`
- `TCOD_heightmap_count_cells`
- `TCOD_heightmap_has_land_on_border`

### Whole-Map Transforms

- `TCOD_heightmap_clear`
- `TCOD_heightmap_add`
- `TCOD_heightmap_scale`
- `TCOD_heightmap_clamp`
- `TCOD_heightmap_normalize`
- `TCOD_heightmap_copy`

### Map Combination

- `TCOD_heightmap_lerp_hm`
- `TCOD_heightmap_add_hm`
- `TCOD_heightmap_multiply_hm`

### Terrain Operations

- `TCOD_heightmap_add_hill`
- `TCOD_heightmap_dig_hill`
- `TCOD_heightmap_dig_bezier`

### Generation And Filtering

- `TCOD_heightmap_rain_erosion`
- `TCOD_heightmap_kernel_transform`
- `TCOD_heightmap_add_voronoi`
- `TCOD_heightmap_mid_point_displacement`
- `TCOD_heightmap_add_fbm`
- `TCOD_heightmap_scale_fbm`

## Raw Shape Notes

- Generated `TCOD_heightmap_t` exposes `w`, `h`, and `values`, but the public
  wrapper must not expose the raw `values` pointer.
- `TcodRandom` and `TcodNoise` are borrowed dependencies for random/noise-backed
  operations. P14-02 should reject disposed dependencies before native calls.
- Array-backed calls require explicit Dart marshalling:
  - `TCOD_heightmap_dig_bezier`: four `px` and four `py` points.
  - `TCOD_heightmap_kernel_transform`: `dx`, `dy`, and `weight` arrays with a
    shared `kernel_size`.
  - `TCOD_heightmap_add_voronoi`: `coef` array with `nbCoef` entries.

## Excluded

- `TCOD_heightmap_islandify` is intentionally not public. Upstream marks it
  deprecated and documents that it does nothing.
- `TCOD_heightmap_heat_erosion` is not exported; it is commented out in
  `heightmap.h`.
