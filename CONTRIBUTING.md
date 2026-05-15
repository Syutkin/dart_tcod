# Contributing

Thanks for working on `dart_tcod`. This project wraps `libtcod` for Dart Native
desktop applications while keeping raw FFI details behind a safe public Dart API.

## Repository Setup

Clone the repository with submodules:

```sh
git clone --recurse-submodules <repo>
```

If you already cloned it, initialize submodules afterwards:

```sh
git submodule update --init --recursive
```

The repository uses two native inputs for different jobs:

- `tcod/` contains extracted runtime packages used for bundled desktop
  libraries.
- `libtcod/` is the pinned upstream source checkout used for headers,
  documentation, and runtime refresh work.

Normal package development should not need to rebuild `libtcod`. Use the
existing vendored runtime files, `TcodRuntime.configure(...)`, or
`DART_TCOD_LIB_PATH` when testing native behavior locally.

## API Direction

The public package entrypoint is `lib/dart_tcod.dart`.

Generated raw bindings live under `lib/src/bindings/` and must stay internal.
Do not export generated FFI symbols publicly. Public APIs should be small Dart
wrappers with explicit ownership, validation, and disposal behavior.

Owned native wrappers should follow the rules in
[`docs/wrapper_ownership.md`](docs/wrapper_ownership.md). In short: make
ownership explicit, call the matching native destructor from `dispose()`, guard
use-after-dispose paths, and avoid exposing raw native handles.

## Validation

Run these checks before submitting changes:

```sh
dart analyze
dart test
dart run tool/run_smoke_tests.dart
```

`dart test` covers unit and wrapper behavior. Smoke tests exercise guarded
native workflows against real runtime libraries.

For runtime package changes, also validate the supported desktop package layout
and follow [`docs/release_checklist.md`](docs/release_checklist.md).

## Planning Documents

Project planning lives under `.agents/docs/`:

- Roadmap: [`.agents/docs/libtcod_roadmap.md`](.agents/docs/libtcod_roadmap.md)
- Execution TODO: [`.agents/docs/libtcod_todo.md`](.agents/docs/libtcod_todo.md)
- Public API tracker: [`.agents/docs/libtcod_public_api.md`](.agents/docs/libtcod_public_api.md)

When implementation scope changes, keep the roadmap and TODO aligned in the
same change set.

## Release And Publishing Docs

- Runtime installation: [`docs/runtime_installation.md`](docs/runtime_installation.md)
- Release checklist: [`docs/release_checklist.md`](docs/release_checklist.md)
- Publishing guidance: [`docs/publishing.md`](docs/publishing.md)
