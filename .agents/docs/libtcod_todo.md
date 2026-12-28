# `dart_tcod` Execution TODO

This checklist is the execution tracker derived from `.agents/docs/libtcod_roadmap.md`.

- Roadmap: `.agents/docs/libtcod_roadmap.md` is the strategic source of truth for
  phase scope, architecture, dependencies, and done criteria.
- TODO: this file is the operational tracker for task status, next/later
  ordering, and completed implementation slices.
- Rule: roadmap phase headings and numbers must match TODO phase headings and
  numbers.
- Rule: when scope or status changes, update the roadmap first, then this file
  in the same change set.
- Rule: when a task is finished, check it off here and update affected status
  text in the same change set as the implementation slice.

## Phase 0: Project Foundation

Status: completed.

### Completed

- [x] P0-01 Replace template-facing package structure with `lib/src/` namespaces.
- [x] P0-02 Add high-level project documentation in `README.md`.
- [x] P0-03 Add a long-term phased roadmap in `.agents/docs/libtcod_roadmap.md`.
- [x] P0-04 Add repository-local Codex instructions in `.codex`.
- [x] P0-05 Reserve `tool/` for generation and maintenance scripts.
- [x] P0-06 Replace placeholder example and test intent with package smoke coverage.
- [x] P0-07 Add a detailed execution TODO derived from the roadmap.
- [x] P0-08 Keep roadmap and TODO cross-referenced and in sync after each implementation slice.
- [x] P0-09 Add a short contributor-facing note describing how roadmap/TODO updates should be done in practice.
- [x] P0-10 Review file and namespace conventions once the first safe wrapper slice lands.

### Next

No open Phase 0 tasks.

### Later

No later Phase 0 tasks.

### Exit Criteria

- Docs are present and consistent.
- File structure conventions are agreed and documented.
- Execution tracking is current enough to cut the next task directly from this file.

## Phase 1: Desktop Runtime Loader

Status: completed.

### Completed

- [x] P1-01 Add `ffi` as a runtime dependency.
- [x] P1-02 Introduce the internal runtime bootstrap loader.
- [x] P1-03 Add a project exception base type for loader/runtime failures.
- [x] P1-04 Add a loader-specific exception type for dynamic library open failures.
- [x] P1-05 Implement explicit `libraryPath` resolution.
- [x] P1-06 Implement `DART_TCOD_LIB_PATH` override handling.
- [x] P1-07 Add bundled-runtime resolution seam ahead of system fallback.
- [x] P1-08 Implement Linux default fallback names.
- [x] P1-09 Implement macOS default fallback names.
- [x] P1-10 Implement Windows default fallback names.
- [x] P1-11 Add platform-aware runtime target selection logic.
- [x] P1-12 Add loader unit tests for precedence rules.
- [x] P1-13 Add loader unit tests for Linux, macOS, and Windows fallback branches.
- [x] P1-14 Add unsupported-platform error coverage.
- [x] P1-15 Support implicit wrapper-driven runtime loading and current-working-directory fallback.
- [x] P1-16 Tighten failure diagnostics so bundled-path and system-fallback attempts remain easy to distinguish after raw symbol lookups begin.
- [x] P1-17 Add tests for transitive native dependency failure messaging where practical.
- [x] P1-18 Add loader smoke coverage against real vendored binaries in guarded native-enabled tests.
- [x] P1-19 Add public pre-load runtime configuration for programmatic `libtcod` path selection.

### Next

No open Phase 1 tasks.

### Later

No later Phase 1 tasks.

### Exit Criteria

- Loader behavior is deterministic.
- A caller can distinguish explicit-path failure, bundled-asset failure, and system fallback failure through diagnostics.

## Phase 2: Hooks/Native-Assets Packaging Foundation

Status: completed.

### Completed

- [x] P2-01 Add `hook/build.dart`.
- [x] P2-02 Add hook helper dependencies required by the current build script.
- [x] P2-03 Define bundled-runtime layout helpers for desktop targets.
- [x] P2-04 Wire bundled-runtime resolution into the runtime loader.
- [x] P2-05 Add unit tests for bundled-runtime path resolution.
- [x] P2-06 Keep system-installed fallback active after bundled resolution fails.
- [x] P2-07 Document the split between bundled runtime packages and upstream source checkout.
- [x] P2-08 Move bundled runtime assumptions to extracted packages under `tcod/`.
- [x] P2-09 Validate that the hook emits the expected code assets for the current extracted package layout.
- [x] P2-10 Add a guarded smoke check that a vendored runtime binary can actually be opened through the packaged path.
- [x] P2-11 Decide how missing vendored targets should be reported in build and release workflows.
- [x] P2-12 Add CI coverage for bundled runtime layout validation on Linux, macOS, and Windows.
- [x] P2-13 Document the expected runtime package refresh procedure under `tcod/`.

### Next

No open Phase 2 tasks.

### Later

No later Phase 2 tasks.

### Exit Criteria

- Desktop packaging direction is encoded in repo structure, package dependencies, and runtime seams.
- Bundled asset behavior is validated rather than only documented.
- Missing packaged binaries for supported vendored targets are treated as
  release-validation errors.

## Phase 3: Generated Raw FFI Layer

Status: completed. The generation pipeline, internal raw bindings, milestone
symbol inventories, native symbol-resolution smoke coverage, and generated
naming/type mapping review are checked in.

Binding split decision: keep `lib/src/bindings/tcod.g.dart` as a single
internal generated file for now. One `TcodBindings` class keeps runtime lookup,
shared raw types, and wrapper tests simple, while the subsystem symbol
inventory tests provide review boundaries.

### Completed

- [x] P3-01 Add `ffigen` to `dev_dependencies`.
- [x] P3-02 Add a checked-in `ffigen` configuration under `tool/`.
- [x] P3-03 Add a reproducible generation script under `tool/`.
- [x] P3-04 Add a shim header for controlled `ffigen` input.
- [x] P3-05 Point header discovery at the local `libtcod/` submodule instead of system includes.
- [x] P3-06 Generate internal bindings into the package source tree.
- [x] P3-07 Keep generated bindings internal-only and out of the public package entrypoint.
- [x] P3-08 Add initial internal validation that generated bindings can be consumed during infrastructure setup.
- [x] P3-09 Centralize vendored runtime version naming in the runtime layout layer.
- [x] P3-10 Remove the standalone generated-bindings test and validate raw bindings only indirectly through wrapper and native integration coverage.
- [x] P3-11 Audit the current `ffigen` config against the broad generated surface and remove accidental inclusions.
- [x] P3-12 Decide whether the broad generated file should be split by subsystem before wrapper work begins.
- [x] P3-13 Add a documented regeneration command to contributor-facing docs if the current script name or usage is not obvious enough.
- [x] P3-14 Add symbol-resolution smoke checks against a loaded library for the first native-enabled subset.
- [x] P3-15 Review generated naming and type mappings before the first public wrapper slice depends on them.

### Next

No open Phase 3 tasks.

### Later

No later Phase 3 tasks.

### Exit Criteria

- Bindings regenerate cleanly.
- Generated code remains internal and consumable by wrapper code.
- The generated surface is stable enough that wrapper work can depend on it without frequent regeneration churn.

## Phase 4: Shared Wrapper Infrastructure

Status: completed. The lifecycle, temporary-allocation, native-error, value
type, and ownership documentation foundations are in place for future wrapper
types.

Ownership note: finalizers are best-effort leak fallback only. Public wrapper
users should still call `dispose()` for deterministic native cleanup.

### Completed

- [x] P4-01 Reserve the internal `wrapper/` namespace.
- [x] P4-02 Add a base disposal guard for owned native resources.
- [x] P4-03 Add idempotent `dispose()` behavior helpers for wrapper classes.
- [x] P4-04 Add a use-after-dispose exception path for wrappers.
- [x] P4-05 Add a small internal allocation helper layer for common native struct patterns.
- [x] P4-06 Define native error extraction helpers using the generated raw bindings.
- [x] P4-07 Add unit tests for disposal, double-dispose, and use-after-dispose rules.
- [x] P4-08 Add `Finalizer` fallback strategy only after explicit disposal rules are covered by tests.
- [x] P4-09 Introduce small immutable value types such as `TcodColor`.
- [x] P4-10 Document wrapper ownership rules for future public API types.

### Next

No open Phase 4 tasks.

### Later

No later Phase 4 tasks.

### Exit Criteria

- All future wrapper types can use the same lifecycle and error model.

## Phase 5: Console / Context / Tileset Core

Status: completed. Raw inventories, internal native-call layers, public
context/console/tileset wrappers, minimal rendering methods, smoke coverage,
example coverage, and public rendering docs are in place.

### Completed

- [x] P5-02 Identify the exact raw symbols needed for minimal context creation.
- [x] P5-03 Identify the exact raw symbols needed for minimal console creation and mutation.
- [x] P5-04 Identify the exact raw symbols needed for minimal tileset loading.
- [x] P5-05 Add internal native call wrappers for context creation and disposal.
- [x] P5-06 Add internal native call wrappers for console creation and disposal.
- [x] P5-07 Add internal native call wrappers for tileset load and disposal.
- [x] P5-08 Add `TcodContextOptions`.
- [x] P5-09 Add `TcodContext`.
- [x] P5-10 Add `TcodConsole`.
- [x] P5-11 Add `TcodTileset`.
- [x] Resolve fallback fonts in Dart by platform default, family or file path.
- [x] P5-12 Add minimal draw methods: `clear`, `setChar`, `setForeground`, `setBackground`, `putCharEx`, `present`.
- [x] P5-15 Update the example to render real content instead of only loading the library.
- [x] P5-13 Add parameter validation tests for the first wrapper methods.
- [x] P5-14 Add guarded integration smoke tests for creating and disposing context, console, and tileset.
- [x] P5-16 Add documentation for the first public rendering slice.

### Next

No open Phase 5 tasks.

### Later

No later Phase 5 tasks.

### Exit Criteria

- A minimal example renders successfully on all three desktop platforms.
- Public API for core rendering concepts is documented and stable enough for follow-on phases.

## Phase 6: Input and Event APIs

Status: completed. SDL3 event generation, native queue helpers, immutable event
types, queue-style APIs, stream convenience, input constants, and smoke coverage
are in place.

### Completed

- [x] P6-02 Identify the minimal SDL3 event queue symbols and payload structs required from vendored headers.
- [x] P6-03 Extend the raw generation setup so `ffigen` emits usable SDL3 event unions/functions/constants instead of an opaque `SDL_Event`.
- [x] P6-04 Add internal native helpers for SDL3 polling/waiting and context-based coordinate conversion.
- [x] P6-05 Add immutable Dart event value types for quit, keyboard, and mouse events derived from SDL3 payloads.
- [x] P6-06 Add minimal queue-style event APIs on `TcodContext`, such as `pollEvent` and `waitForEvent` with timeout support.
- [x] P6-07 Add unit tests for SDL3-to-Dart event mapping and coordinate conversion routing.
- [x] P6-08 Add guarded integration coverage for a minimal SDL3 event loop where deterministic injection is practical.
- [x] P6-09 Reassess stream-based APIs only after the queue-based API is exercised.
- [x] P6-10 Review and add the smallest useful public input enum/constant set, prioritizing key modifiers, mouse buttons, and only then scancodes if they materially improve the event API.

### Next

No open Phase 6 tasks.

### Later

No later Phase 6 tasks.

### Exit Criteria

- A basic app loop can `present`, wait or poll SDL3 events, convert mouse coordinates through the context, and exit on quit/input conditions.

## Phase 7: Colors, Chars, and Text Utilities

Status: completed. The first text-print, wrapped-height, simple rect/frame,
color utility, native smoke, and convenience-review coverage are in place.

### Completed

- [x] P7-02 Decide the smallest text-print API that maps cleanly to `libtcod`.
- [x] P7-03 Add selected raw/native helpers for text and rect operations.
- [x] P7-04 Expand `TcodColor` only where required by the native usage already exposed.
- [x] P7-05 Add representative unit tests for argument validation and wrapper routing.
- [x] P7-06 Add integration tests for representative text and color operations.

### Next

No open Phase 7 tasks.

### Later

No later Phase 7 tasks.

### Exit Criteria

- Common single-console drawing workflows no longer require raw concepts.

## Phase 8: RNG

Status: completed.

### Completed

- [x] P8-02 Identify the minimal RNG symbol subset.
- [x] P8-03 Add a managed RNG wrapper with explicit disposal.
- [x] P8-04 Add typed sampling methods.
- [x] P8-05 Add unit tests for disposal and parameter validation.
- [x] P8-06 Add determinism tests for fixed seeds where upstream behavior guarantees it.

### Next

### Later

### Exit Criteria

- Consumers can use RNG safely without touching raw pointers.

## Phase 9: Map / FOV

Status: completed. The minimal raw map/FOV symbol inventory, managed map
wrapper, focused mutation/query methods, guarded deterministic native FOV
coverage, map copy and cell-state helper support, public coordinate
conventions, and tutorial example coverage are in place.

### Completed

- [x] P9-02 Identify the minimal map allocation and FOV symbol subset.
- [x] P9-03 Add a managed map wrapper with explicit bounds checks.
- [x] P9-04 Add focused cell mutation and visibility query methods.
- [x] P9-05 Add deterministic grid-based tests for FOV behavior.
- [x] P9-06 Add example coverage for a small map and visibility scenario.
- [x] P9-07 Review coordinate conventions in public docs before expanding map helpers.
- [x] P9-08 Add map copy support through `TcodMap.copyFrom`.
- [x] P9-09 Add direct FOV/transparency/walkability cell helpers.

### Next

No open Phase 9 tasks.

### Later

No later Phase 9 tasks.

### Exit Criteria

- A sample map and FOV scenario is covered by tests and example code.

## Phase 10: Pathfinding

Status: completed. The minimal raw path allocation and traversal symbol
inventory, managed map-backed path wrapper, guarded deterministic native path
coverage, and callback API review are now defined.

The first `TcodPathfinder` slice is 2D grid-only and intentionally hides raw
`TCOD_pf_set_*_pointer` APIs behind Dart-owned cost, distance, and traversal
buffers.

### Completed

- [x] P10-02 Identify the minimal path allocation and traversal symbol subset.
- [x] P10-03 Add a managed path wrapper with explicit lifecycle rules.
- [x] P10-04 Add deterministic path tests on known grids.
- [x] P10-05 Add error-case coverage for invalid coordinates and disposed paths.
- [x] P10-06 Reassess callback-based APIs only after simple synchronous
  traversal is stable. No-go for the public API in this phase; prefer
  map-backed `TcodPath` and Dart-owned `TcodPathfinder` grids.

### Next

### Later

### Exit Criteria

- Core pathfinding workflows are available without exposing callback-heavy raw APIs.

## Phase 11: Image

Status: completed.

### Completed

- [x] P11-02 Pick one subsystem at a time instead of opening this whole phase at once: `Image` is the selected subsystem.
- [x] P11-03 Define the first candidate subsystem based on user demand and raw-surface stability.
- [x] P11-04 Add `TcodImage` with owned native lifecycle and dispose safety.
- [x] P11-05 Add image native-call tests for create/load/save/delete, size, pixels, key color, transparency, refresh, and blit.
- [x] P11-06 Add image symbol inventory coverage for the selected image subset.
- [x] P11-07 Add image fixture/smoke coverage for load, save, pixel mutation, and transforms.
- [x] P11-08 Add `TcodImage.blit2x(...)` for native semigraphic image blitting.

### Next

No open Image tasks.

### Later

No later Image tasks.

### Exit Criteria

- `TcodImage` is released only after it has its own tests, docs, fixture/smoke coverage, and wrapper conventions.
- `TCOD_image_blit_2x` is covered by `TcodImage.blit2x(...)` after the initial image slice.

## Phase 12: BSP

Status: completed. `TcodBsp` has owned lifecycle coverage, native smoke
coverage, and tutorial example coverage.

### Completed

- [x] P12-01 Identify the BSP raw symbol subset.
- [x] P12-02 Add `TcodBsp` with owned native lifecycle and disposal safety.
- [x] P12-03 Add BSP unit tests for construction, splitting, traversal, and disposal.
- [x] P12-04 Add guarded native smoke coverage for representative BSP workflows.
- [x] P12-05 Add docs/example coverage for a basic BSP partitioning flow.

### Exit Criteria

- `TcodBsp` is available without exposing raw pointers.
- BSP behavior has focused wrapper tests and guarded native coverage.

## Phase 13: Noise

Status: completed. The scalar and 2D vectorized noise raw subset, owned
`TcodNoise` wrapper, focused unit/native-call tests, guarded deterministic
native smoke coverage, and tutorial cave-generation example coverage are in
place.

### Completed

- [x] P13-01 Identify the noise raw symbol subset.
- [x] P13-02 Add `TcodNoise` with owned native lifecycle and disposal safety.
- [x] P13-03 Add noise unit tests for construction, sampling, and disposal.
- [x] P13-04 Add guarded deterministic native smoke coverage for representative noise workflows.
- [x] P13-05 Add docs/example coverage for a basic procedural noise flow.
- [x] Add `TcodNoise.sampleGrid2D(...)` for native vectorized 2D grid sampling.

### Next

No open Phase 13 tasks.

### Later

No later Phase 13 tasks.

### Exit Criteria

- `TcodNoise` is available without exposing raw pointers.
- Noise behavior has focused wrapper tests and guarded native coverage.
- 2D grid sampling is available without exposing raw coordinate/output pointers.

## Phase 14: Heightmap

Status: completed. The raw heightmap subset, public owned wrapper, focused unit
coverage, guarded native smoke coverage, and example documentation are in
place.

### Completed

- [x] P14-01 Identify the heightmap raw symbol subset.
- [x] P14-02 Add `TcodHeightmap` with owned native lifecycle and disposal safety.
- [x] P14-03 Add heightmap unit tests for construction, cell access, transforms, and disposal.
- [x] P14-04 Add guarded native smoke coverage for representative heightmap workflows.
- [x] P14-05 Add docs/example coverage for a basic heightmap generation flow.

### Next

No open Phase 14 tasks.

### Later

No later Phase 14 tasks.

### Exit Criteria

- `TcodHeightmap` is available without exposing raw pointers.
- Heightmap behavior has focused wrapper tests and guarded native coverage.

## Phase 15: Examples, CI, Packaging, and Release Management

Status: completed. CI analysis, unit-test, guarded native smoke coverage,
desktop runtime installation docs, bundled runtime package validation, release
checklist docs, and publishing guidance are in place.

### Completed

- [x] P15-02 Add CI analysis coverage for the package.
- [x] P15-03 Add CI unit-test coverage for the package.
- [x] P15-04 Add guarded native-enabled CI jobs for Linux, macOS, and Windows once the first rendering slice exists.
- [x] P15-06 Document installation and runtime expectations for supported desktop targets.
- [x] P15-07 Validate bundled-binary production and loading in CI for each desktop target.
- [x] P15-08 Add release notes/checklist for runtime package refresh, submodule state, and compatibility notes.
- [x] P15-09 Tighten package publishing guidance once the public wrapper API is real.

### Next

No open Phase 15 tasks.

### Later

No later Phase 15 tasks.

### Exit Criteria

- Desktop CI is reliable.
- Packaging strategy is implemented rather than merely documented.
