# Phase 13 Noise Symbol Inventory

Phase 13 exposes the first safe procedural noise slice as an owned
`TcodNoise` wrapper. The public API follows the scalar parts of python-tcod's
`tcod.noise.Noise`: dimensions, algorithm, implementation, octaves, and
single-point sampling.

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

## Deferred Symbols

- `TCOD_noise_get_vectorized`
- `TCOD_noise_get_fbm_vectorized`
- `TCOD_noise_get_turbulence_vectorized`

Vectorized/grid sampling is deferred until the package has an explicit Dart
collection API for row-major output, shape validation, and allocation ownership.
It should not be exposed only as raw pointer arrays.

## Public Shape

- `TcodNoise.create(...)`
- `TcodNoiseAlgorithm`
- `TcodNoiseImplementation`
- `TcodNoise.getPoint(...)`

The wrapper owns `TCOD_Noise*` and disposes it with `TCOD_noise_delete`. A
`seed` creates an owned `TcodRandom` for deterministic native construction.
Passing `random` borrows an existing `TcodRandom`; callers must keep it alive
for the lifetime of the noise object.
