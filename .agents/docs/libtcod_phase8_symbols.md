# `libtcod` Phase 8 Symbol Inventory

This note records the raw binding surface owned by the first RNG planning
tasks. It is intentionally narrow so the first random wrapper slice depends on
a small, reviewable subset of the `libtcod` random API.

## P8-02: Minimal RNG Inventory

`P8-02` is an inventory-only step for the first RNG slice:
`create/delete/configure/nextInt/nextDouble`.

The goal of this note is to fix the exact raw symbols needed before adding
internal wrappers in `P8-03` and public sampling APIs in `P8-04`.

### Required Functions

- `TCOD_random_new`
- `TCOD_random_new_from_seed`
- `TCOD_random_delete`
- `TCOD_random_set_distribution`
- `TCOD_random_get_int`
- `TCOD_random_get_double`

### Required Types And Enums

- `TCOD_Random`
- `TCOD_random_algo_t`
- `TCOD_distribution_t`

### Wrapper Contract

- The first Dart RNG wrapper should expose `TcodRandom.create({seed, algorithm,
  distribution})`.
- If `seed` is omitted, wrapper creation should call `TCOD_random_new`.
- If `seed` is provided, wrapper creation should call
  `TCOD_random_new_from_seed`.
- If `distribution` is omitted, wrapper creation should rely on libtcod's
  default distribution and should not call `TCOD_random_set_distribution`.
- If `distribution` is provided, wrapper creation should call
  `TCOD_random_set_distribution` after allocation.
- `nextInt(min, max)` should map to `TCOD_random_get_int`.
- `nextDouble(min, max)` should map to `TCOD_random_get_double`.
- The first Dart RNG wrapper should use only the top-level C functions above
  and must not depend on `TCOD_Random` union fields directly.

### Follow-Up Owned RNG Symbols

These symbols were deferred from the initial minimal RNG slice, then added as a
follow-up on the same explicit-ownership model:

- `TCOD_random_save`
- `TCOD_random_restore`
- `TCOD_random_get_float`
- `TCOD_random_get_int_mean`
- `TCOD_random_get_float_mean`
- `TCOD_random_get_double_mean`
- `TCOD_random_dice_new`
- `TCOD_random_dice_roll`
- `TCOD_random_dice_roll_s`

`TCOD_random_save` returns a new owned `TCOD_Random*` snapshot. Dart represents
that snapshot as `TcodRandomState` and releases it with `TCOD_random_delete`.
`TCOD_dice_t` is passed by value, so `TcodRandomDice` is a Dart value object
with no native disposal.

### Explicitly Deferred Symbols

These symbols are not owned by `P8-02` and must not be treated as part of the
minimal RNG inventory. They also remain out of the follow-up owned RNG API:

- `TCOD_random_get_instance`

`TCOD_random_get_instance` exposes libtcod's process-global mutable RNG. It
should only become public if a future wrapper slice adds an explicit borrowed
or non-owned lifecycle model.

### Boundaries With Neighbor Tasks

- `P8-02` owns only the raw symbol inventory for the first RNG slice.
- `P8-03` will own the managed wrapper lifecycle, ownership, and native call
  layer.
- `P8-04` will own the public Dart API for typed sampling methods.
- Parameter validation and deterministic seed behavior remain outside this
  inventory step.

### Verification Rule

The matching unit test for `P8-02` should prove that `TcodBindings.fromLookup`
can serve this RNG slice with only:

- `TCOD_random_new`
- `TCOD_random_new_from_seed`
- `TCOD_random_delete`
- `TCOD_random_set_distribution`
- `TCOD_random_get_int`
- `TCOD_random_get_double`

If a future change needs extra lookups for this slice, then this note and the
Phase 8 TODO breakdown should be updated in the same change set.
