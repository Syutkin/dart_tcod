# `libtcod` Phase 12 Symbol Inventory

This note records the raw binding surface owned by the first BSP planning
task. It is intentionally narrow so the first BSP wrapper slice depends on a
small, reviewable subset of the `libtcod` BSP API.

## P12-01: Initial BSP Inventory

`P12-01` is an inventory-only step for the first BSP slice: create a sized BSP
root, inspect its node state, split it, traverse it, remove children, and delete
it.

The goal of this note is to fix the exact raw symbols needed before adding the
managed BSP wrapper in `P12-02`, wrapper unit coverage in `P12-03`, and guarded
native smoke coverage in `P12-04`.

### Required Functions

- `TCOD_bsp_new_with_size`
- `TCOD_bsp_delete`
- `TCOD_bsp_left`
- `TCOD_bsp_right`
- `TCOD_bsp_father`
- `TCOD_bsp_is_leaf`
- `TCOD_bsp_contains`
- `TCOD_bsp_find_node`
- `TCOD_bsp_resize`
- `TCOD_bsp_split_once`
- `TCOD_bsp_split_recursive`
- `TCOD_bsp_remove_sons`
- `TCOD_bsp_traverse_pre_order`
- `TCOD_bsp_traverse_in_order`
- `TCOD_bsp_traverse_post_order`
- `TCOD_bsp_traverse_level_order`
- `TCOD_bsp_traverse_inverted_level_order`

### Required Types

- `TCOD_bsp_t`
- `TCOD_bsp_callback_t`
- `TCOD_bsp_callback_tFunction`
- `Pointer<TCOD_Random>` for optional recursive split randomizer ownership

### Required Node Fields

The first wrapper may snapshot these generated `TCOD_bsp_t` fields into Dart
values, but it should not expose native pointers:

- `x`
- `y`
- `w`
- `h`
- `position`
- `level`
- `horizontal`

### Wrapper Contract

- The first Dart BSP wrapper should expose a size-backed root constructor that
  maps to `TCOD_bsp_new_with_size`.
- The wrapper should own only the root pointer it creates and dispose it with
  `TCOD_bsp_delete`.
- Child and parent pointers returned from `TCOD_bsp_left`, `TCOD_bsp_right`,
  `TCOD_bsp_father`, and `TCOD_bsp_find_node` should be borrowed views or
  snapshots, not independently disposed resources.
- `splitOnce`, `splitRecursive`, `resize`, and `removeChildren` should operate
  on the selected node while preserving root ownership.
- Public traversal should be Dart-friendly and should not expose raw
  `TCOD_bsp_callback_t` or `void*` user data.
- Recursive splitting may accept an optional owned `TcodRandom`; passing no
  randomizer should use a null native randomizer pointer.
- The P12-02 wrapper uses live native-owned BSP nodes. Child, parent, and
  find-node results are borrowed views tied to the root owner rather than
  python-tcod style detached snapshots.
- Public traversal is implemented in Dart over `left` and `right` child views;
  raw `TCOD_bsp_traverse_*` callback functions remain internal.

### Explicitly Deferred Symbols

These symbols are not owned by `P12-01` and must not be treated as part of the
initial BSP inventory:

- `TCOD_bsp_new`

`TCOD_bsp_new` creates an empty BSP node. The first safe public API should
prefer the sized constructor because it gives Dart-owned validation and
snapshot metadata a concrete root rectangle from creation.

### Boundaries With Neighbor Tasks

- `P12-01` owns only the raw symbol inventory for the first BSP slice.
- `P12-02` will own managed wrapper lifecycle, borrowed child/parent semantics,
  traversal API shape, and native call error handling.
- `P12-03` will own construction, splitting, traversal, and disposal unit
  coverage.
- `P12-04` will own guarded native smoke coverage against the real native
  implementation.

### Verification Rule

The matching unit test for `P12-01` should prove that `TcodBindings.fromLookup`
can serve this BSP slice with only the required functions above. It should also
prove that `TCOD_bsp_callback_t` traversal symbols are resolvable without
invoking a Dart callback.

If a future change needs extra lookups for this slice, then this note and the
Phase 12 TODO breakdown should be updated in the same change set.
