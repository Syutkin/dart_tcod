# dart_tcod

`dart_tcod` is an early-stage Dart package for building `dart:ffi` bindings and safe Dart wrappers around [`libtcod`](https://github.com/libtcod/libtcod).

The project is now desktop-first and targets Linux, macOS, and Windows equally. The implementation starts with cross-platform loading/runtime foundations, bundled native-asset scaffolding, and then expands through small, reviewable milestones toward broader `libtcod` coverage.

## Status

- Early development.
- Initial target: Dart Native desktop on Linux, macOS, and Windows.
- Planned API style: internal raw FFI bindings plus a thin, safe public Dart layer.
- Native delivery direction: bundled binaries via Dart hooks/native assets, with optional system-installed fallback.

## Scope

The long-term goal is to support the main `libtcod` domains, including contexts, consoles, tilesets, events, colors, RNG, FOV, pathfinding, and related roguelike utilities. Features are added incrementally and documented in the project roadmap.

## Bundled Binary Layout

When testing bundled desktop binaries locally, place them here:

- `native/linux/libtcod.so`
- `native/macos/libtcod.dylib`
- `native/windows/libtcod.dll`

## Project Docs

- Roadmap: `docs/libtcod_roadmap.md`
- Codex implementation guide: `.codex`
