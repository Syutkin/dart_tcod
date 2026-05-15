# Phase 13 Noise Symbol Inventory

Phase 13 exposes the first safe procedural noise slice as an owned
`TcodNoise` wrapper. The public API follows python-tcod's scalar noise shape
for dimensions, algorithm, implementation, octaves, and single-point sampling.
It also includes a Dart-friendly 2D grid sampling helper for map generation.

## Included Raw Symbols

### Lifecycle

- `TCOD_noise_new`
- `TCOD_noise_delete`

### Configuration

- `TCOD_noise_set_type`
- `TCOD_noise_type_t`

### Scalar Sampling

- `TCOD_noise_get`
- `TCOD_noise_get_ex`
- `TCOD_noise_get_fbm`
- `TCOD_noise_get_fbm_ex`
- `TCOD_noise_get_turbulence`
- `TCOD_noise_get_turbulence_ex`

The public wrapper uses the `_ex` variants so `TcodNoise.algorithm` remains an
explicit Dart enum instead of relying on hidden native defaults. The non-`_ex`
symbols stay covered by raw/native-call regression tests because they are part
of the scalar libtcod noise surface.

### Vectorized 2D Sampling

- `TCOD_noise_get_vectorized`
- `TCOD_noise_get_fbm_vectorized`
- `TCOD_noise_get_turbulence_vectorized`

The public wrapper exposes these through `TcodNoise.sampleGrid2D(...)`, which
returns column-major `values[x][y]` output to match the package's tile and map
buffer conventions. Raw coordinate and output pointers stay internal.

## Public Shape

- `TcodNoise.create(...)`
- `TcodNoiseAlgorithm`
- `TcodNoiseImplementation`
- `TcodNoise.getPoint(...)`
- `TcodNoise.sampleGrid2D(...)`

The wrapper owns `TCOD_Noise*` and disposes it with `TCOD_noise_delete`. A
`seed` creates an owned `TcodRandom` for deterministic native construction.
Passing `random` borrows an existing `TcodRandom`; callers must keep it alive
for the lifetime of the noise object.
