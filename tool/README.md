# Tooling

This directory contains maintenance scripts and checked-in generation config for
internal project tooling.

Current tooling:

- `tool/ffigen.yaml`: `ffigen` config for the internal raw `libtcod` bindings.
- `tool/headers/tcod_ffi_shim.h`: shim header for the public C `libtcod`
  surface used by internal raw generation.
- `tool/headers/tcod_event_ffi_shim.h`: Phase 6 generation shim that layers
  the pinned root-level SDL checkout on top of the normal `libtcod` shim.
- `tool/generate_raw_bindings.dart`: reproducible entrypoint for regenerating
  `lib/src/bindings/tcod.g.dart`.
- `tool/generate_tileset_charmaps.dart`: reproducible entrypoint for
  regenerating `lib/src/tileset/src/tcod_tileset_charmap.dart` from the
  upstream `libtcod/src/libtcod/tileset.h` header.
