# `libtcod` Phase 6 Symbol Inventory

This note records the raw SDL3 surface owned by `P6-02` and `P6-03`. It is
intentionally narrow so the first event-loop slice depends on a small,
reviewable set of queue functions, payload structs, and constants.

## SDL3 Header Snapshot

The raw generation pipeline uses the pinned root-level SDL checkout under
`SDL/`.

- Source commit: `f5e5f6588921eed3d7d048ce43d9eb1ff0da0ffc`
- Source release: SDL `3.2.30`
- Purpose: reproducible `ffigen` input only
- Non-goal: native runtime packaging or build-time SDL dependency management

This pin matches the SDL commit already referenced by
[`libtcod/CMakeLists.txt`](/home/fizik/Development/dart-tcod/libtcod/CMakeLists.txt#L18).

## P6-02/P6-03: Minimal SDL3 Event Queue And Input Inventory

### Required Functions

- `SDL_PollEvent`
- `SDL_PumpEvents`
- `SDL_WaitEvent`
- `SDL_WaitEventTimeout`
- `SDL_GetKeyboardState`
- `SDL_GetModState`
- `SDL_GetMouseState`
- `SDL_GetTicksNS`
- `TCOD_context_convert_event_coordinates`

### Required Union And Payload Structs

- `SDL_Event`
- `SDL_CommonEvent`
- `SDL_KeyboardEvent`
- `SDL_MouseMotionEvent`
- `SDL_MouseButtonEvent`
- `SDL_MouseWheelEvent`
- `SDL_QuitEvent`

### Required Supporting Types

- `SDL_EventType`
- `SDL_Keycode`
- `SDL_Keymod`
- `SDL_Scancode`
- `SDL_MouseButtonFlags`
- `SDL_MouseID`
- `SDL_MouseWheelDirection`
- `SDL_KeyboardID`
- `SDL_WindowID`

### Required Event Constants

- `SDL_EVENT_QUIT`
- `SDL_EVENT_KEY_DOWN`
- `SDL_EVENT_KEY_UP`
- `SDL_EVENT_MOUSE_MOTION`
- `SDL_EVENT_MOUSE_BUTTON_DOWN`
- `SDL_EVENT_MOUSE_BUTTON_UP`
- `SDL_EVENT_MOUSE_WHEEL`

### Required Input State Helpers

- `SDL_GetKeyboardState` state is copied into `TcodKeyboardState`.
- `SDL_GetModState` is copied into `TcodModifierState`.
- `SDL_GetMouseState` is converted through the active `TcodContext` into
  `TcodMouseState` tile coordinates.
- `SDL_GetTicksNS` supplies `TcodMouseState.timestampNs`.

### Explicitly Deferred

These are outside the first event-loop slice and must not be treated as part
of the owned raw surface:

- `SDL_EVENT_TEXT_INPUT`
- text editing payloads
- window-event payloads
- controller or gamepad payloads
- drop, clipboard, touch, pen, and sensor payloads
- non-queue SDL helper APIs unrelated to polling, waiting, or input snapshots

`SDL_Event` still keeps the upstream `padding[128]` member so the union
retains the correct ABI size even though most payload variants are deferred.

### Boundaries With Neighbor Tasks

- `P6-02` and `P6-03` own only raw event queue generation and inventory.
- `P6-04` owns the internal native wrappers around polling, waiting,
  coordinate conversion, and input state snapshots.
- `P6-05` will own Dart event value types and mapping logic.
- The generated SDL3 surface remains internal-only and must not leak through
  the public package entrypoint.

### Verification Rule

The matching tests for this slice must prove all of the following:

- `SDL_Event` is no longer generated as an opaque type.
- The expected payload fields are directly addressable in Dart FFI.
- The raw lookup surface for this slice is limited to the queue functions and
  `TCOD_context_convert_event_coordinates`.
- No extra SDL queue-management functions outside the owned Phase 6 set are
  pulled into the generated bindings.

Because this project now points `ffigen` at the real upstream SDL checkout,
some transitive SDL support structs and enum values may still appear in the
generated file even though they are not owned by this milestone. Those passive
types are tolerated as long as the owned lookup surface remains narrow.

If a future event slice needs extra SDL symbols, this note and the Phase 6
TODO breakdown must be updated in the same change set.
