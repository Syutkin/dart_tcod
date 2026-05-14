# `libtcod` Phase 10 Symbol Inventory

This note records the raw binding surface owned by the first Pathfinding
planning task. It is intentionally narrow so the first path wrapper slice
depends on a small, reviewable subset of the `libtcod` path API.

## P10-02: Minimal Path Inventory

`P10-02` is an inventory-only step for the first map-backed A* pathfinding
slice: create a path from an existing `TcodMap`, compute it, inspect it, walk
it, reverse it, and delete it.

The goal of this note is to fix the exact raw symbols needed before adding the
managed path wrapper in `P10-03`, deterministic native behavior coverage in
`P10-04`, and invalid-coordinate/disposed-resource coverage in `P10-05`.

### Required Functions

- `TCOD_path_new_using_map`
- `TCOD_path_compute`
- `TCOD_path_walk`
- `TCOD_path_is_empty`
- `TCOD_path_size`
- `TCOD_path_get`
- `TCOD_path_get_origin`
- `TCOD_path_get_destination`
- `TCOD_path_reverse`
- `TCOD_path_delete`

### Required Types

- `TCOD_Map`
- `TCOD_Path`
- `TCOD_path_t`
- `Pointer<Int>` out parameters for coordinate reads and walking

### Wrapper Contract

- The first Dart path wrapper should be map-backed only and should be created
  from an existing `TcodMap`.
- The caller must keep the source `TcodMap` alive for as long as the path can
  be used, because the native path stores the map pointer rather than taking
  ownership of the map.
- The path wrapper should own only the `TCOD_path_t` returned by
  `TCOD_path_new_using_map` and should dispose it with `TCOD_path_delete`.
- `diagonalCost` should be explicit on creation and validated as a finite
  positive value before native allocation.
- `compute(originX, originY, destinationX, destinationY)` should map to
  `TCOD_path_compute` and use the same zero-based `(x, y)` convention as
  `TcodMap`.
- Coordinate arguments should be checked against the Dart-owned dimensions on
  the source `TcodMap` before native calls where the wrapper has enough context
  to do so.
- `get(index)`, `origin`, `destination`, `walk(...)`, `isEmpty`, `size`, and
  `reverse()` should map directly to the required functions above.
- `get(index)` should validate `index` against the current `size` before
  calling native code, because `TCOD_path_get` does not report index errors.
- `walk(...)` should return `null` when native walking returns false, and a
  coordinate value when native walking advances successfully.
- The first Dart path wrapper should use only the top-level C functions above
  and must not depend on `TCOD_Path` fields directly.

### Explicitly Deferred Symbols

These symbols are not owned by `P10-02` and must not be treated as part of the
minimal Pathfinding inventory.

- `TCOD_path_new_using_function`
- `TCOD_path_func_t`
- `TCOD_dijkstra_new_using_function`
- `TCOD_pf_*`
- `TCOD_frontier_*`

Map-backed Dijkstra symbols were added after the first A* slice:
`TCOD_dijkstra_new`, `TCOD_dijkstra_compute`,
`TCOD_dijkstra_get_distance`, `TCOD_dijkstra_path_set`,
`TCOD_dijkstra_is_empty`, `TCOD_dijkstra_size`,
`TCOD_dijkstra_reverse`, `TCOD_dijkstra_get`,
`TCOD_dijkstra_path_walk`, and `TCOD_dijkstra_delete`.

### Boundaries With Neighbor Tasks

- `P10-02` owns only the raw symbol inventory for the first map-backed path
  slice.
- `P10-03` will own managed wrapper lifecycle, map lifetime validation, native
  allocation failure handling, and public path API shape.
- `P10-04` will own deterministic grid-based behavior coverage against the
  real native implementation.
- `P10-05` will own invalid-coordinate, invalid-index, disposed-path, and
  disposed-map error coverage.
- `P10-06` reviewed callback-backed paths and is a no-go for the public API in
  this phase. `TCOD_path_new_using_function` and `TCOD_path_func_t` stay
  deferred because Dart FFI callback lifetime, error propagation, and disposal
  semantics add risk without a proven workflow gap. Prefer map-backed
  `TcodPath` or Dart-owned `TcodPathfinder` grids.

### Verification Rule

The matching unit test for `P10-02` should prove that `TcodBindings.fromLookup`
can serve this first Pathfinding slice with only:

- `TCOD_path_new_using_map`
- `TCOD_path_compute`
- `TCOD_path_walk`
- `TCOD_path_is_empty`
- `TCOD_path_size`
- `TCOD_path_get`
- `TCOD_path_get_origin`
- `TCOD_path_get_destination`
- `TCOD_path_reverse`
- `TCOD_path_delete`

If a future change needs extra lookups for this slice, then this note and the
Phase 10 TODO breakdown should be updated in the same change set.
