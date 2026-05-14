# `python-tcod` Follow-Up Candidates

This note triages already-started or partially-covered public surfaces from
`docs/python_tcod_public_api.md`. It is not a complete roadmap for every
unimplemented Python API. The focus is on work that would reasonably extend
subsystems already present in `dart_tcod`, rather than opening unrelated large
SDL/audio/controller/rendering areas.

## Recommended Next Work

### Pathfinding

This is the clearest follow-up. Phase 10 is still in progress, and the package
already exposes `TcodPath`, `TcodPathfinder`, and
`TcodPathfinder.create2d(...)`.

Checklist:

- [ ] Add docs/example coverage for a basic pathfinding flow (`P10-07`).
- [ ] Add `TcodPathfinder.computeStep(...)` mapped to `TCOD_pf_compute_step`.
- [ ] Reassess callback-based APIs (`P10-06`) only after the synchronous
  pathfinding flow is exercised.
- [ ] Consider `TcodDijkstra` later as a neighboring pathfinding API, not as
  part of the immediate `TcodPathfinder` follow-up.

### Context Helpers

`TcodContext` is already public, so small context helpers are natural extension
points.

Checklist:

- [x] `TcodContext.rendererType`
- [x] `TcodContext.screenPixelToTileDouble(...)`
- [x] `TcodContext.screenPixelToTileInt(...)`
- [x] `TcodContext.saveScreenshot(...)`
- [x] `TcodContext.changeTileset(...)`
- [ ] Public `TcodContext.convertEventCoordinates(...)`; deferred because Dart
  events are immutable value objects, and queued events already convert mouse
  coordinates internally.

These should remain high-level context methods. Raw SDL window/renderer handles
should stay deferred unless a separate platform/raw ownership model is planned.

### Event Metadata

The event API is implemented for common keyboard, mouse, wheel, window, and quit
events, but the Python inventory still marks several metadata fields as partial.

Checklist:

- [x] Add nanosecond timestamp fields where SDL payloads already provide them.
- [x] Add `windowId`/`which` metadata where available and useful.
- [x] Add integer mouse position/motion convenience getters.
- [x] Consider `TextInput` as the next event type if text entry becomes a real
  example or app workflow.

Do not expose raw `sdl_event` pointers as public API.

### Console Query And Small Drawing Helpers

`TcodConsole` already covers creation, direct tile access, printing, rects,
frames, and blitting. A small query/helper slice could be useful, but it should
respect `docs/libtcod_phase7_convenience_review.md`.

Checklist:

- [ ] `TcodConsole.getChar(...)`
- [ ] `TcodConsole.getForeground(...)`
- [ ] `TcodConsole.getBackground(...)`
- [ ] Possibly `TcodConsole.hLine(...)`, `TcodConsole.vLine(...)`, and
  `TcodConsole.rect(...)` if a real workflow needs them.

Avoid adding convenience aliases only because upstream has multiple equivalent
C/Python names.

### Tileset Small Gaps

`TcodTileset` is mostly covered and has a few compact remaining raw mappings.

Checklist:

- [ ] `TcodTileset.notifyTileChanged(...)`
- [ ] `TcodTileset.reserve(...)`

SDL render/platform tileset APIs should remain separate from this small wrapper
follow-up.

### Image Minor Gaps

`TcodImage` is mostly covered. The only obvious follow-up from the Python
inventory is array-based construction if a Dart-side pixel-buffer workflow
appears.

Checklist:

- [ ] A Dart factory equivalent to `Image.from_array`, if there is a concrete
  caller that wants to create images from in-memory pixels.

`Image.blit_2x` should stay excluded because it is deprecated upstream.

## Keep Deferred For Now

- [ ] `TcodRandom.instance`: libtcod global mutable RNG; needs an explicit
  borrowed/non-owned lifecycle model.
- [ ] Raw BSP callback traversal and empty BSP construction: `TcodBsp` is
  already complete for the selected safe wrapper model.
- [ ] SDL audio, joystick, render, video, and mouse subsystem wrappers: these
  are large new subsystem tracks, not follow-ups to the current wrappers.
- [ ] Public raw array views for map `fov`, `transparent`, and `walkable`:
  current explicit cell helpers are safer and fit the existing API style.
