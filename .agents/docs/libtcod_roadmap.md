# `dart_tcod` Full Implementation Roadmap

## Summary

This roadmap defines the long-term implementation plan for `dart_tcod`: a Dart package that exposes `libtcod` through `dart:ffi`, with generated raw bindings kept internal and a thin, safe public Dart API layered on top.

The roadmap is intentionally phased. Each phase is small enough to implement, review, and validate independently. Later phases must not start before the runtime, ownership, packaging, and API boundaries from earlier phases are stable.

Day-to-day execution tracking lives in `.agents/docs/libtcod_todo.md`. Keep the TODO aligned with this roadmap, but keep this file focused on phase scope and architecture.

## Roadmap/TODO Sync

- This roadmap owns phase scope, architecture, dependencies, and done criteria.
- `.agents/docs/libtcod_todo.md` owns task status, next/later ordering, and completed implementation slices.
- Every implementation slice must update both files when scope or status changes.
- Phase headings and numbers must stay consistent between both files.

Primary initial target:

- Dart Native desktop on Linux, macOS, and Windows.
- `libtcod` 2.2.x.
- Public API style: safe object wrappers over internal raw FFI.
- Native delivery: bundled binaries via Dart hooks/native assets, plus optional system-installed fallback.

## Principles

- Ship vertical slices, not broad incomplete surfaces.
- Keep raw bindings internal until the safe wrapper model is proven.
- Prefer a narrow public API over premature breadth.
- Make native resource ownership explicit and testable.
- Add tests and docs alongside every milestone.
- Keep examples aligned with implemented functionality only.
- Treat Linux, macOS, and Windows as equal desktop targets for runtime and core milestones.

## Terminology

- `raw bindings`: generated `dart:ffi` declarations mirroring selected C API.
- `safe wrappers`: public Dart classes hiding pointers, allocation details, and ABI concerns.
- `bundled assets`: desktop dynamic libraries produced or staged through Dart hooks/native assets.
- `Context`: `libtcod` presentation/runtime object used to present consoles.
- `Console`: tile grid storing chars and colors.
- `Tileset`: font/tile resource used by a `Context`.

## Dependency Graph

```text
Phase 0  Project foundation
  -> Phase 1  Desktop runtime loader
    -> Phase 2  Hooks/native-assets packaging foundation
      -> Phase 3  Generated raw FFI layer
        -> Phase 4  Shared wrapper infrastructure
          -> Phase 5  Console / Context / Tileset core
            -> Phase 6  Input and event APIs
            -> Phase 7  Colors, chars, text utilities
            -> Phase 8  RNG
            -> Phase 9  Map / FOV
            -> Phase 10 Pathfinding
            -> Phase 11 Image
            -> Phase 12 BSP
            -> Phase 13 Noise
            -> Phase 14 Heightmap
          -> Phase 15 Examples, CI, packaging, release management
```

## Not In Early Milestones

The following items are explicitly deferred until the runtime, packaging, and core console stack are stable:

- Broad public export of generated raw FFI symbols.
- High-level gameplay helpers beyond direct `libtcod` concepts.
- Large utility layers that reinterpret `libtcod` semantics.
- Experimental APIs without a clear resource ownership model.

## Phase 0: Project Foundation

### Goal

Prepare the Dart package so later FFI and desktop packaging work has a stable structure, naming convention, and documentation baseline.

### User-visible outcome

- Repository has a clear roadmap and implementation instructions.
- Public package metadata and README no longer look like a template.

### Internal work

- Establish `doc/`, `.agents/docs/`, `lib/src/`, `tool/`, `hook/`, and
  `test/` conventions.
- Reserve internal namespaces for raw bindings, loading, memory, wrappers, and platform packaging.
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

## Phase 1: Desktop Runtime Loader

### Goal

Create the cross-platform runtime policy for locating and opening `libtcod` on Linux, macOS, and Windows.

### User-visible outcome

- A Dart entry point can attempt to load `libtcod` on all three desktop platforms and fail with clear diagnostics.
- Applications can configure the default `libtcod` path in code before the
  first native wrapper call.

### Raw/native work

- Implement dynamic library discovery policy.
- Support an internal explicit `libraryPath`, environment override, bundled native-asset lookup hook, current-working-directory lookup, and system fallback names.
- Introduce platform-aware naming and error handling.

### Safe Dart API

- Keep runtime loading behind safe public wrappers instead of a required long-lived public library handle.
- Provide pre-load runtime configuration for applications that need an explicit
  native library path without relying on environment variables.
- Defer all functional `libtcod` operations.

### Test strategy

- Unit tests for path precedence and error text.
- Unit tests for Linux, macOS, and Windows default-name resolution.
- Tests for unsupported platform handling.

### Risks

- Platform-specific differences in library naming and linker behavior.
- Confusing error messages when transitive native dependencies are missing.

### Done criteria

- Loader behavior is deterministic.
- A caller can distinguish explicit-path failure, bundled-asset failure, and system fallback failure through diagnostics.

## Phase 2: Hooks/Native-Assets Packaging Foundation

### Goal

Introduce the packaging foundation for bundled desktop binaries via Dart hooks/native assets.

### User-visible outcome

- The package contains build-hook scaffolding and a documented asset strategy for all three desktop platforms.

### Raw/native work

- Add `hook/build.dart`.
- Add hook helper dependencies in `pubspec.yaml`.
- Define the asset naming policy and where per-platform bundled binaries will come from.
- Keep system-installed fallback available during development.
- Treat missing packaged binaries for supported vendored targets as
  release-validation errors, while leaving unsupported targets outside the
  vendored matrix as non-errors.

### Safe Dart API

- No new public surface beyond the runtime loader.

### Test strategy

- Hook script compiles and does not break `dart test` or `dart run`.
- Loader unit tests can inject bundled-asset paths independent of real binaries.
- CI validates bundled-runtime layout on Linux, macOS, and Windows by building
  the native runtime, generating unit-test coverage, and running native smoke
  tests against the packaged `tcod/` layout.

### Done criteria

- Desktop packaging direction is encoded in repo structure, package
  dependencies, runtime seams, and CI coverage for the supported desktop
  runtime layout.
- The expected runtime package refresh procedure under `tcod/` is documented.

## Phase 3: Generated Raw FFI Layer

### Goal

Generate and stabilize the internal raw FFI layer for the first supported subset of the C API.

### User-visible outcome

- None directly; this is internal infrastructure.

### Raw/native work

- Add `ffi` and `ffigen` dependencies.
- Introduce a generation script under `tool/`.
- Pin header inputs for the selected `libtcod` 2.2.x subset.
- Read those headers from the local upstream `libtcod/` checkout under `libtcod/src/libtcod/`.
- Use `libtcod/docs/` as the local upstream documentation source while defining the generated subset.
- Generate bindings only for symbols needed by near-term phases.

### Safe Dart API

- No direct public export of generated symbols.

### Test strategy

- Validate generation is reproducible.
- Keep generated bindings internal and validate them indirectly through wrapper
  tests and native-enabled integration coverage once public wrapper slices begin
  to depend on them.

### Risks

- C++ headers or unsupported constructs leaking into generation inputs.
- Struct layout mismatches if headers are not tightly controlled.

### Done criteria

- Bindings regenerate cleanly.
- Generated code remains internal and consumable by wrapper code.

## Phase 4: Shared Wrapper Infrastructure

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

## Phase 5: Console / Context / Tileset Core

### Goal

Deliver the first real vertical slice: open a context, create a console, draw tiles, and present them across all three desktop platforms.

### User-visible outcome

- A desktop example can open a window and draw simple content with `libtcod`.

### Raw/native work

- Bind the required context creation and presentation API.
- Bind the console creation, mutation, and destruction API.
- Bind tileset loading and assignment API.
- Cover core structs and enums needed for these calls.

### Safe Dart API

- Expose `TcodContextOptions`.
- Expose `TcodContext`.
- Expose `TcodConsole`.
- Expose `TcodTileset` with fallback font selection by platform default, family or path.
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
- Example-based manual validation for Linux, macOS, and Windows.

### Risks

- Struct initialization errors during context creation.
- Display-dependent test instability in CI.

### Done criteria

- A minimal example renders successfully on all three desktop platforms.
- Public API for core rendering concepts is documented and stable enough for follow-on phases.

## Phase 6: Input and Event APIs

### Goal

Expose SDL3 event polling/waiting for libtcod contexts in a Dart-friendly
form.

### User-visible outcome

- Consumers can run a render loop, receive quit/keyboard/mouse events, and
  work in tile coordinates when a context is involved.

### Raw/native work

- Extend the generated raw layer to include the minimal SDL3 event queue
  surface.
- Include `SDL_Event` and the SDL3 event payload types/constants needed for
  quit, keyboard, mouse motion, mouse button, and mouse wheel handling.
- Bind `SDL_PollEvent`, `SDL_WaitEvent`, `SDL_WaitEventTimeout`, and
  `SDL_PumpEvents`.
- Use `TCOD_context_convert_event_coordinates` to adapt SDL mouse events to
  libtcod tile coordinates before Dart-side mapping.

### Safe Dart API

- Add a minimal event model with immutable Dart value types for quit,
  keyboard, and mouse events.
- Add queue-style APIs on `TcodContext`, not a stream-first abstraction.
- Keep generated SDL3 bindings internal-only.

Deferred:

- text input
- controller/gamepad events
- broad window-event coverage
- stream/listener abstractions unless queue polling proves insufficient

### Test strategy

- Unit tests for SDL3 event type mapping to Dart event objects.
- Unit tests for keyboard and mouse field extraction from SDL3 payload
  structs.
- Unit tests that context coordinate conversion is invoked before mouse
  events are surfaced in tile space.
- Guarded integration coverage for a render loop that handles quit and
  representative mouse/keyboard input.
- No requirement for stream-based API tests in the first slice.

### Risks

- `ffigen` may currently treat `SDL_Event` as opaque because SDL unions are
  not included.
- SDL event testing can be flaky in headless environments.

### Done criteria

- A basic app loop can `present`, wait or poll SDL3 events, convert mouse
  coordinates through the context, and exit on quit/input conditions.

## Phase 7: Colors, Chars, and Text Utilities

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

## Phase 8: RNG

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

## Phase 9: Map / FOV

### Goal

Add the map representation and field-of-view APIs central to roguelike use cases.

### User-visible outcome

- Consumers can model walkability/transparency and compute visible tiles.

### Raw/native work

- Bind map allocation, copy, mutation, FOV computation, and teardown APIs.

### Safe Dart API

- Expose `TcodMap` wrapper.
- Provide a map copy method for replacing one map's native data from another.
- Provide focused methods for setting cell properties and recomputing FOV.
- Provide direct cell-state helpers for FOV, transparency, and walkability.
- Return Dart-friendly visibility queries.

### Test strategy

- Unit tests for bounds and invalid-state handling.
- Deterministic grid-based FOV integration tests.

### Risks

- Coordinate conventions and off-by-one errors.

### Done criteria

- A sample map and FOV scenario is covered by tests and example code.

## Phase 10: Pathfinding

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

## Phase 11: Image

### Goal

Add the Image subsystem as the first Phase 11 slice while keeping BSP, Noise, and Heightmap deferred.

### User-visible outcome

- Consumers can create, load, mutate, save, and blit `TcodImage` values through a safe Dart wrapper.

### Raw/native work

- Bind the selected `TCOD_image_*` raw calls through a dedicated native-call layer.
- Include `TCOD_image_blit_2x` as `TcodImage.blit2x(...)` for native semigraphic image blitting.
- Verify image ownership with `TCOD_image_delete` before exposing the wrapper publicly.

### Safe Dart API

- Add `TcodImage` with create/load/from-console constructors, pixel access, transforms, save, transparency, and console blitting.
- Defer `TcodBsp`, `TcodNoise`, and `TcodHeightmap` to later subsystem-specific slices.
- Avoid a convenience-heavy redesign; stay close to `libtcod` concepts.

### Test strategy

- Symbol inventory coverage for the selected `TCOD_image_*` subset.
- Native-call tests for marshalling, pointer checks, errors, and file paths.
- Fixture/smoke tests for image load/save, pixel mutation, and transforms.

### Risks

- This phase contains the highest API-surface growth risk.
- Image loading/saving depends on the bundled native library being built with image support.
- The double-resolution blit API should stay image-owned as `TcodImage.blit2x(...)`, not as a separate console ownership model.

### Done criteria

- `TcodImage` is released with its own tests, docs, smoke coverage, and wrapper conventions.
- BSP, Noise, and Heightmap remain deferred until their own subsystem-specific phases.

## Phase 12: BSP

### Goal

Expose BSP partitioning through a focused safe wrapper after the raw subset,
wrapper shape, and test plan are ready.

### User-visible outcome

- Consumers can create, split, and traverse `TcodBsp` values without touching
  raw pointers.

### Raw/native work

- Bind the selected BSP allocation, split, traversal, and destruction calls.
- Keep the raw BSP surface internal.

### Safe Dart API

- Add `TcodBsp` with owned native lifecycle and disposal safety.
- Keep traversal APIs narrow and Dart-friendly.

### Test strategy

- Unit tests for construction, splitting, traversal, and disposal.
- Guarded native smoke coverage for representative BSP workflows.

### Risks

- Native traversal callbacks can complicate safe Dart interop if exposed too
  broadly.

### Done criteria

- `TcodBsp` is available without exposing raw pointers.
- BSP behavior has focused wrapper tests and guarded native coverage.

## Phase 13: Noise

### Goal

Expose procedural noise generation through an owned wrapper with deterministic
coverage where upstream behavior supports it.

### User-visible outcome

- Consumers can construct and sample `TcodNoise` values from Dart.

### Raw/native work

- Bind the selected scalar noise creation, sampling, and destruction calls.
- Bind 2D vectorized/grid sampling through a Dart collection API.
- Keep implementation details and raw pointers internal.

### Safe Dart API

- Add `TcodNoise` with owned native lifecycle and disposal safety.
- Keep sampling methods typed and close to python-tcod noise semantics:
  dimensions, algorithm, implementation, octaves, point sampling, and 2D grid
  sampling.

### Test strategy

- Unit tests for construction, sampling, and disposal.
- Guarded deterministic native smoke coverage for representative noise
  workflows.

### Risks

- Native noise configuration can grow a broad API surface if every variant is
  exposed at once.

### Done criteria

- `TcodNoise` is available without exposing raw pointers.
- Noise behavior has focused wrapper tests and guarded native coverage.
- 2D grid sampling is available without exposing raw coordinate/output pointers.

## Phase 14: Heightmap

### Goal

Expose heightmap generation and transformation through a focused safe wrapper.

### User-visible outcome

- Consumers can create, mutate, transform, and query `TcodHeightmap` values
  from Dart.

### Raw/native work

- Bind the selected heightmap construction, cell access, transform, and
  destruction calls.
- Keep raw heightmap operations internal.

### Safe Dart API

- Add `TcodHeightmap` with owned native lifecycle and disposal safety.
- Provide focused cell access and transform methods.

### Test strategy

- Unit tests for construction, cell access, transforms, and disposal.
- Guarded native smoke coverage for representative heightmap workflows.
- Documentation/example coverage for a basic heightmap generation flow.

### Risks

- Heightmap APIs include many operations; first slices should avoid exposing
  broad convenience surfaces.

### Done criteria

- `TcodHeightmap` is available without exposing raw pointers.
- Heightmap behavior has focused wrapper tests and guarded native coverage.
- The tutorial example demonstrates a basic heightmap generation flow.

## Phase 15: Examples, CI, Packaging, and Release Management

### Goal

Turn the implementation into a maintainable package with reliable validation and desktop release discipline.

### User-visible outcome

- Better examples, automated validation, and clearer installation guidance.

### Raw/native work

- Add CI jobs for analysis, unit tests, and native-enabled integration coverage on Linux, macOS, and Windows.
- Validate bundled-binary production and loading for all three platforms.
- Refine release packaging and compatibility notes.

### Safe Dart API

- No large new APIs by default.
- Tighten docs, examples, and compatibility notes.

### Test strategy

- CI matrix for non-native and native-enabled jobs.
- Example validation and smoke coverage.

### Risks

- Desktop packaging and release pipelines can force loader and packaging redesign.

### Done criteria

- Desktop CI is reliable.
- Packaging strategy is implemented rather than merely documented.

## Milestone Delivery Rules

Every implementation milestone must:

- keep changes bounded to a single coherent slice
- update docs when public behavior changes
- keep `.agents/docs/libtcod_roadmap.md` and `.agents/docs/libtcod_todo.md` synchronized when
  scope or status changes
- add or adjust tests before the milestone is considered complete
- avoid exporting raw bindings publicly unless the roadmap explicitly calls for it
- preserve terminology and lifecycle rules from earlier phases
- maintain desktop parity unless a milestone explicitly documents a temporary exception

## Suggested First Small Steps

These are the first coding tasks to cut from the roadmap:

1. Introduce internal folder structure and package metadata cleanup.
2. Implement desktop-aware runtime loader and loader tests.
3. Add hooks/native-assets scaffolding and bundled-asset seams.
4. Add `ffi` and `ffigen`, plus a reproducible generation script.
5. Generate the first raw binding subset for context/console/tileset.
6. Add exception and disposal infrastructure.
7. Build the first `TcodContext`, `TcodConsole`, and `TcodTileset` wrappers.
8. Add a minimal render example and integration smoke tests for all three desktop platforms.

## Source Documentation

Use these as the primary references while implementing the roadmap:

- `libtcod` repository: <https://github.com/libtcod/libtcod>
- `libtcod` documentation root: <https://libtcod.readthedocs.io/en/latest/>
- `libtcod` context API: <https://libtcod.readthedocs.io/en/stable/api/context.html>
- `libtcod` console API: <https://libtcod.readthedocs.io/en/latest/core/console.html>
- Dart hooks/native assets: <https://dart.dev/tools/hooks>
- Dart `@Native` asset binding: <https://api.dart.dev/dart-ffi/Native-class.html>
- Dart C interop guide: <https://dart.dev/interop/c-interop>
- Dart `dart:ffi` API reference: <https://api.dart.dev/dart-ffi/>
- `ffigen` package docs: <https://pub.dev/packages/ffigen>
