# dart_tcod

`dart_tcod` is an early-stage Dart package for building `dart:ffi` bindings and safe Dart wrappers around [`libtcod`](https://github.com/libtcod/libtcod).

The project is currently roadmap-driven and Linux-first. The implementation starts with the native loading/runtime foundation and then expands through small, reviewable milestones toward broader `libtcod` coverage.

## Status

- Early development.
- Initial target: Dart Native on Linux.
- Planned API style: internal raw FFI bindings plus a thin, safe public Dart layer.

## Scope

The long-term goal is to support the main `libtcod` domains, including contexts, consoles, tilesets, events, colors, RNG, FOV, pathfinding, and related roguelike utilities. Features are added incrementally and documented in the project roadmap.

## Project Docs

- Roadmap: `docs/libtcod_roadmap.md`
- Codex implementation guide: `.codex`
