# `libtcod` Phase 9 Symbol Inventory

This note records the raw binding surface owned by the first Map/FOV planning
task. It is intentionally narrow so the first map wrapper slice depends on a
small, reviewable subset of the `libtcod` FOV API.

`TcodMap.copyFrom`, `TcodMap.setInFov`, `TcodMap.isTransparent`, and
`TcodMap.isWalkable` were added after the first slice as follow-up Map/FOV
helpers. They are tracked separately from the original `P9-02` inventory below.

## P9-02: Minimal Map/FOV Inventory

`P9-02` is an inventory-only step for the first map and field-of-view slice:
`create/delete/clear/setProperties/computeFov/isInFov`.

The goal of this note is to fix the exact raw symbols needed before adding the
managed map wrapper in `P9-03`, focused mutation/query methods in `P9-04`, and
deterministic FOV tests in `P9-05`.

### Required Functions

- `TCOD_map_new`
- `TCOD_map_clear`
- `TCOD_map_set_properties`
- `TCOD_map_compute_fov`
- `TCOD_map_is_in_fov`
- `TCOD_map_delete`

### Required Types And Enums

- `TCOD_Map`
- `TCOD_Error`
- `TCOD_fov_algorithm_t`

## Follow-Up Map Helpers

### `TcodMap.copyFrom`

- `TcodMap.copyFrom(source)` maps to `TCOD_map_copy(source, dest)`.
- The destination wrapper keeps Dart-owned `width`, `height`, and `cellCount`
  in sync with the source after a successful native copy.
- The wrapper validates both source and destination lifecycle before copying.

### Direct Cell-State Helpers

- `TcodMap.setInFov(x, y, {fov})` maps to `TCOD_map_set_in_fov`.
- `TcodMap.isTransparent(x, y)` maps to `TCOD_map_is_transparent`.
- `TcodMap.isWalkable(x, y)` maps to `TCOD_map_is_walkable`.
- These helpers preserve the same zero-based `(x, y)` coordinate convention and
  bounds checks as the first Map/FOV slice.

### Wrapper Contract

- The first Dart map wrapper should expose creation with explicit positive
  `width` and `height` values.
- The Dart wrapper should retain `width`, `height`, and derived cell count as
  Dart-owned metadata for bounds checks instead of calling native size getters.
- Map and FOV coordinates should use zero-based `(x, y)` tile coordinates:
  `x` is the horizontal column in `[0, width)`, and `y` is the vertical row in
  `[0, height)`.
- `width` should mean columns, `height` should mean rows, and
  `cellCount == width * height`.
- FOV origin and query parameters should use the same `(x, y)` convention as
  all other map helpers.
- `clear({transparent, walkable})` should map to `TCOD_map_clear`.
- `setProperties(x, y, {transparent, walkable})` should map to
  `TCOD_map_set_properties`.
- `computeFov(x, y, {maxRadius, lightWalls, algorithm})` should map to
  `TCOD_map_compute_fov`.
- `isInFov(x, y)` should map to `TCOD_map_is_in_fov`.
- The first Dart map wrapper should use only the top-level C functions above
  and must not depend on `TCOD_Map` or `TCOD_MapCell` fields directly.

### Explicitly Deferred Symbols

These symbols are not owned by `P9-02` and must not be treated as part of the
minimal Map/FOV inventory. `TCOD_map_copy`, `TCOD_map_set_in_fov`,
`TCOD_map_is_transparent`, and `TCOD_map_is_walkable` were later promoted into
the follow-up helpers above.

- `TCOD_map_get_width`
- `TCOD_map_get_height`
- `TCOD_map_get_nb_cells`

### Boundaries With Neighbor Tasks

- `P9-02` owns only the raw symbol inventory for the first Map/FOV slice.
- `P9-03` will own managed wrapper lifecycle, Dart-owned dimensions, and
  explicit bounds checks.
- `P9-04` will own the public Dart API for cell mutation, FOV computation, and
  visibility queries.
- `P9-05` will own deterministic grid-based behavior coverage against the real
  native implementation.
- Pathfinding can depend on `TCOD_Map` later, but path allocation and traversal
  symbols remain Phase 10 work.
- Future map, FOV, pathfinding, and grid helpers should preserve the public
  `(x, y)` coordinate convention before adding convenience APIs.

### Verification Rule

The matching unit test for `P9-02` should prove that `TcodBindings.fromLookup`
can serve this Map/FOV slice with only:

- `TCOD_map_new`
- `TCOD_map_clear`
- `TCOD_map_set_properties`
- `TCOD_map_compute_fov`
- `TCOD_map_is_in_fov`
- `TCOD_map_delete`

If a future change needs extra lookups for this slice, then this note and the
Phase 9 TODO breakdown should be updated in the same change set.
