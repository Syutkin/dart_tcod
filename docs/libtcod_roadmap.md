# `dart_tcod` Full Implementation Roadmap

## Summary

This roadmap defines the long-term implementation plan for `dart_tcod`: a Dart package that exposes `libtcod` through `dart:ffi`, with generated raw bindings kept internal and a thin, safe public Dart API layered on top.

The roadmap is intentionally phased. Each phase is small enough to implement, review, and validate independently. Later phases must not start before the runtime, ownership, and API boundaries from earlier phases are stable.

Primary initial target:

- Dart Native on Linux.
- `libtcod` 2.2.x.
- Public API style: safe object wrappers over internal raw FFI.

## Principles

- Ship vertical slices, not broad incomplete surfaces.
- Keep raw bindings internal until the safe wrapper model is proven.
- Prefer a narrow public API over premature breadth.
- Make native resource ownership explicit and testable.
- Add tests and docs alongside every milestone.
- Keep examples aligned with implemented functionality only.

## Terminology

- `raw bindings`: generated `dart:ffi` declarations mirroring selected C API.
- `safe wrappers`: public Dart classes hiding pointers, allocation details, and ABI concerns.
- `Context`: `libtcod` presentation/runtime object used to present consoles.
- `Console`: tile grid storing chars and colors.
- `Tileset`: font/tile resource used by a `Context`.

## Dependency Graph

```text
Phase 0  Project foundation
  -> Phase 1  Native loading and runtime contracts
    -> Phase 2  Generated raw FFI layer
      -> Phase 3  Shared wrapper infrastructure
        -> Phase 4  Console / Context / Tileset core
          -> Phase 5  Input and event APIs
          -> Phase 6  Colors, chars, text utilities
          -> Phase 7  RNG
          -> Phase 8  Map / FOV
          -> Phase 9  Pathfinding
          -> Phase 10 BSP / Noise / Heightmap / Image
        -> Phase 11 Examples, CI, packaging, platform expansion
```

## Not In Early Milestones

The following items are explicitly deferred until the core runtime and console stack is stable:

- Broad public export of generated raw FFI symbols.
- Multi-platform packaging and bundled native binaries.
- High-level gameplay helpers beyond direct `libtcod` concepts.
- Large utility layers that reinterpret `libtcod` semantics.
- Experimental APIs without a clear resource ownership model.

## Phase 0: Project Foundation

### Goal

Prepare the Dart package so later FFI work has a stable structure, naming convention, and documentation baseline.

### User-visible outcome

- Repository has a clear roadmap and implementation instructions.
- Public package metadata and README no longer look like a template.

### Internal work

- Establish `docs/`, `lib/src/`, `tool/`, and `test/` conventions.
- Reserve internal namespaces for raw bindings, loading, memory, and wrappers.
- Define baseline terminology and phase order.

### Public API scope

- No meaningful runtime API yet.

### Risks

- Structure drift before native work starts.

### Tests

- None beyond keeping static analysis clean.

### Done criteria

- Docs are present and consistent.
- File structure conventions are agreed and documented.

## Phase 1: Native Loading and Runtime Contracts

### Goal

Create the loader and runtime policy for locating and opening `libtcod` on Linux.

### User-visible outcome

- A Dart entry point can attempt to load `libtcod` and fail with clear diagnostics.

### Raw/native work

- Implement dynamic library discovery policy.
- Support explicit `libraryPath`, environment override, and default library names.
- Normalize loader errors into project-specific exceptions.

### Safe Dart API

- Expose a minimal library bootstrap such as `TcodLibrary.load(...)`.
- Defer all functional `libtcod` operations.

### Test strategy

- Unit tests for path precedence and error text.
- Tests for unsupported platform handling.
- Tests for repeated load behavior if a singleton or cache is used.

### Risks

- Linux distro differences in library naming and linker paths.
- Confusing error messages when transitive native dependencies are missing.

### Done criteria

- Loader behavior is deterministic and documented.
- A caller can distinguish “library not found” from “symbol load failed”.

## Phase 2: Generated Raw FFI Layer

### Goal

Generate and stabilize the internal raw FFI layer for the first supported subset of the C API.

### User-visible outcome

- None directly; this is internal infrastructure.

### Raw/native work

- Add `ffi` and `ffigen` dependencies.
- Introduce a generation script under `tool/`.
- Pin header inputs for the selected `libtcod` 2.2.x subset.
- Generate bindings only for symbols needed by near-term phases.

### Safe Dart API

- No direct public export of generated symbols.

### Test strategy

- Validate generation is reproducible.
- Add smoke tests that instantiate binding classes and resolve expected symbols against a loaded library.

### Risks

- C++ headers or unsupported constructs leaking into generation inputs.
- Struct layout mismatches if headers are not tightly controlled.

### Done criteria

- Bindings regenerate cleanly.
- Generated code remains internal and consumable by wrapper code.

## Phase 3: Shared Wrapper Infrastructure

### Goal

Build the reusable Dart-side machinery needed by all safe wrappers.

### User-visible outcome

- Public types begin to have stable error and lifecycle behavior.

### Raw/native work

- Add helpers for pointer validation, struct allocation patterns, and string conversions where needed.
- Define native error extraction strategy for `libtcod`.

### Safe Dart API

- Introduce shared wrapper conventions:
  - explicit `dispose()`
  - idempotent disposal
  - `Finalizer` as a fallback, not a primary lifecycle tool
  - project exception hierarchy
  - small immutable value types such as `TcodColor`

### Test strategy

- Unit tests for disposal guards, double-dispose, use-after-dispose checks, and error mapping.

### Risks

- Inconsistent ownership rules across wrapper classes.
- Hidden memory allocations in convenience helpers.

### Done criteria

- All future wrapper types can use the same lifecycle and error model.

## Phase 4: Console / Context / Tileset Core

### Goal

Deliver the first real vertical slice: open a context, create a console, draw tiles, and present them.

### User-visible outcome

- A Linux example can open a window and draw simple content with `libtcod`.

### Raw/native work

- Bind the required context creation and presentation API.
- Bind the console creation, mutation, and destruction API.
- Bind tileset loading and assignment API.
- Cover core structs and enums needed for these calls.

### Safe Dart API

- Expose `TcodContextOptions`.
- Expose `TcodContext`.
- Expose `TcodConsole`.
- Expose `TcodTileset`.
- Expose minimal draw methods first:
  - `clear`
  - `setChar`
  - `setForeground`
  - `setBackground`
  - `putCharEx`
  - `present`

Deferred within this phase:

- broad text-print helpers
- advanced blitting helpers
- non-essential enum surfaces

### Test strategy

- Unit tests for parameter validation and wrapper lifecycle.
- Integration tests, guarded by environment availability, for creating and disposing context/console/tileset.
- Example-based manual validation for a visible render cycle.

### Risks

- Struct initialization errors during context creation.
- Display-dependent test instability in CI.

### Done criteria

- A minimal example renders successfully on Linux.
- Public API for core rendering concepts is documented and stable enough for follow-on phases.

## Phase 5: Input and Event APIs

### Goal

Expose `libtcod` input polling/waiting in a Dart-friendly form.

### User-visible outcome

- Consumers can run a render loop and react to keyboard and mouse events.

### Raw/native work

- Bind event polling/wait APIs and supporting structs/enums.

### Safe Dart API

- Add event model types:
  - keyboard event wrapper
  - mouse event wrapper
  - event kind enum/value objects
- Prefer conversion to immutable Dart objects rather than exposing native structs.

Deferred:

- stream-based event abstraction unless simple polling proves insufficient

### Test strategy

- Unit tests for event conversion and enum mapping.
- Integration coverage only where deterministic input simulation is practical.

### Risks

- Event APIs may be harder to test headlessly than console APIs.

### Done criteria

- A basic app loop can present frames and handle exit/input conditions.

## Phase 6: Colors, Chars, and Text Utilities

### Goal

Fill in the most commonly used console manipulation helpers without widening the API uncontrollably.

### User-visible outcome

- Consumers can write clearer console code with common draw and text operations.

### Raw/native work

- Bind selected helper functions for printing, rect fills, and console manipulation that are commonly needed.

### Safe Dart API

- Expand `TcodColor` utilities if justified by native usage.
- Add a limited text output API.
- Add convenience methods only when they map clearly to `libtcod`.

### Test strategy

- Unit tests for argument validation and wrapper method routing.
- Integration tests for representative text and color operations.

### Risks

- Convenience methods can bloat quickly and create long-term maintenance cost.

### Done criteria

- Common single-console drawing workflows no longer require raw concepts.

## Phase 7: RNG

### Goal

Expose `libtcod` random number generation with explicit ownership and deterministic seeding support.

### User-visible outcome

- Consumers can create and use `libtcod` RNGs from Dart.

### Raw/native work

- Bind RNG creation, configuration, sampling, and destruction functions.

### Safe Dart API

- Expose `TcodRandom` or similar wrapper.
- Support explicit seed/configuration where native API allows it.
- Keep sampling methods narrow and typed.

### Test strategy

- Unit tests for disposal and parameter validation.
- Determinism tests for fixed seeds where `libtcod` behavior guarantees it.

### Risks

- Hidden assumptions around native RNG variants and reproducibility.

### Done criteria

- Consumers can use RNG safely without touching raw pointers.

## Phase 8: Map / FOV

### Goal

Add the map representation and field-of-view APIs central to roguelike use cases.

### User-visible outcome

- Consumers can model walkability/transparency and compute visible tiles.

### Raw/native work

- Bind map allocation, mutation, FOV computation, and teardown APIs.

### Safe Dart API

- Expose `TcodMap` wrapper.
- Provide focused methods for setting cell properties and recomputing FOV.
- Return Dart-friendly visibility queries.

### Test strategy

- Unit tests for bounds and invalid-state handling.
- Deterministic grid-based FOV integration tests.

### Risks

- Coordinate conventions and off-by-one errors.

### Done criteria

- A sample map and FOV scenario is covered by tests and example code.

## Phase 9: Pathfinding

### Goal

Expose A* and related pathfinding support in a wrapper API that is predictable from Dart.

### User-visible outcome

- Consumers can compute paths on `libtcod` maps or cost callbacks.

### Raw/native work

- Bind path allocation, stepping, querying, and destruction APIs.

### Safe Dart API

- Expose a path wrapper with explicit lifecycle.
- Prefer simple synchronous traversal methods.
- Defer advanced callback abstractions unless truly needed.

### Test strategy

- Deterministic path scenarios on known grids.
- Error-case tests for invalid coordinates and disposed paths.

### Risks

- Callback-driven native APIs can complicate safe Dart interop.

### Done criteria

- Core pathfinding workflows are available without exposing callback-heavy raw APIs.

## Phase 10: BSP / Noise / Heightmap / Image

### Goal

Expand into the broader procedural-generation and utility modules once the base FFI/wrapper model is mature.

### User-visible outcome

- Consumers can access advanced generation utilities incrementally.

### Raw/native work

- Bind each subsystem in separate slices, not as one giant expansion.
- Verify each domain’s resource model before exposing wrappers.

### Safe Dart API

- Add one subsystem at a time:
  - `TcodBsp`
  - `TcodNoise`
  - `TcodHeightmap`
  - `TcodImage`
- Avoid a convenience-heavy redesign; stay close to `libtcod` concepts.

### Test strategy

- Deterministic tests where feasible.
- Domain-specific fixture tests for generated values and image mutations.

### Risks

- This phase contains the highest API-surface growth risk.
- Some subsystems may deserve deferral if their native semantics are awkward in Dart.

### Done criteria

- Each subsystem is released only after it has its own tests, docs, and wrapper conventions.

## Phase 11: Examples, CI, Packaging, and Platform Expansion

### Goal

Turn the implementation into a maintainable package with reliable validation and a path to broader platform support.

### User-visible outcome

- Better examples, automated validation, and clearer installation guidance.

### Raw/native work

- Add CI jobs for analysis, unit tests, and native-enabled integration coverage where feasible.
- Decide whether and how to support bundled native binaries or build-from-source workflows later.
- Evaluate macOS and Windows after Linux is stable.

### Safe Dart API

- No large new APIs by default.
- Tighten docs, examples, and compatibility notes.

### Test strategy

- CI matrix for non-native and native-enabled jobs.
- Example validation and smoke coverage.

### Risks

- Platform expansion can force loader and packaging redesign.

### Done criteria

- Linux path is reliable in CI.
- Packaging strategy for future platforms is documented before implementation starts.

## Milestone Delivery Rules

Every implementation milestone must:

- keep changes bounded to a single coherent slice
- update docs when public behavior changes
- add or adjust tests before the milestone is considered complete
- avoid exporting raw bindings publicly unless the roadmap explicitly calls for it
- preserve terminology and lifecycle rules from earlier phases

## Suggested First Small Steps

These are the first coding tasks to cut from the roadmap:

1. Introduce internal folder structure and package metadata cleanup.
2. Implement Linux dynamic loader and loader tests.
3. Add `ffi` and `ffigen`, plus a reproducible generation script.
4. Generate the first raw binding subset for context/console/tileset.
5. Add exception and disposal infrastructure.
6. Build the first `TcodContext`, `TcodConsole`, and `TcodTileset` wrappers.
7. Add a minimal render example and integration smoke test.

## Source Documentation

Use these as the primary references while implementing the roadmap:

- `libtcod` repository: <https://github.com/libtcod/libtcod>
- `libtcod` documentation root: <https://libtcod.readthedocs.io/en/latest/>
- `libtcod` context API: <https://libtcod.readthedocs.io/en/stable/api/context.html>
- `libtcod` console API: <https://libtcod.readthedocs.io/en/latest/core/console.html>
- Dart C interop guide: <https://dart.dev/interop/c-interop>
- Dart `dart:ffi` API reference: <https://api.dart.dev/dart-ffi/>
- `ffigen` package docs: <https://pub.dev/packages/ffigen>
