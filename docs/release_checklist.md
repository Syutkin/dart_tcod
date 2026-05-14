# Release Checklist

Use this checklist before publishing or cutting a release artifact. It records
runtime package refresh steps, submodule state, and compatibility notes that
must stay visible in release notes.

For the final pub.dev publishing gate, also follow `docs/publishing.md`.

## Pre-Release Checks

- Start from a clean working tree, except for the intended release changes:
  `git status --short`.
- Initialize recursive submodules:
  `git submodule update --init --recursive`.
- Record the pinned upstream state for release notes:
  `git submodule status --recursive` and `git -C libtcod rev-parse HEAD`.
- Resolve Dart dependencies with `dart pub get`.
- Confirm the public version, Dart SDK constraint, and dependency updates are
  intentional before tagging or packaging.

## Runtime Package Refresh

Refresh bundled runtimes only from a checkout with the `libtcod/` submodule and
its nested `vcpkg/` checkout initialized. Build each supported target on a
matching host:

```sh
dart tool/build_libtcod.dart --target linux-x64
dart tool/build_libtcod.dart --target macos-x64
dart tool/build_libtcod.dart --target macos-arm64
dart tool/build_libtcod.dart --target windows-x64
```

Use direct `dart tool/...` invocation for runtime bootstrap builds. `dart run`
can invoke package build hooks first, which is not suitable when the runtime
package being refreshed is temporarily missing.

After each build, validate the produced package layout and host-compatible
runtime loading:

```sh
dart run tool/validate_runtime_package.dart --target linux-x64
dart run tool/validate_runtime_package.dart --target macos-x64
dart run tool/validate_runtime_package.dart --target macos-arm64
dart run tool/validate_runtime_package.dart --target windows-x64
```

The validation tool checks the canonical `tcod/libtcod-<version>-<target>/`
layout, Unix alias symlinks, bundled runtime dependencies including SDL3,
dynamic SDL3 linkage from `libtcod`, relocatable runtime paths, and
explicit-path loading when the target matches the current host.

## CI Release Gates

The `Runtime layout` workflow is the authoritative cross-platform validation
for bundled runtime production and loading. Before release, verify that the
workflow passes for:

- Linux x64
- macOS x64
- macOS arm64
- Windows x64

The fast package checks should also pass for static analysis and root package
unit tests. Native smoke coverage stays in the runtime-layout workflow.

Before publishing to pub.dev, run:

```sh
dart pub publish --dry-run
```

Treat dry-run warnings as release blockers unless they are intentional and
documented in the release notes.

## Compatibility Notes

Every release note should state:

- supported Dart SDK range;
- supported desktop runtime targets;
- bundled `libtcod` version;
- pinned `libtcod/` submodule commit;
- SDL3 and other bundled vcpkg runtime dependency expectations;
- known unsupported targets, including web and mobile;
- any runtime loading, packaging, or `TcodRuntime.configure(...)` changes.

## Release Notes Checklist

- Summarize public wrapper API additions, removals, and behavior changes.
- Call out native runtime package refreshes and target matrix changes.
- Mention migration steps for renamed APIs or changed validation rules.
- Include compatibility notes for `package:sdl3` interop when SDL3 packaging
  changes.
- Link to `docs/runtime_installation.md` for installation/runtime details and
  `tcod/README.md` for low-level runtime package mechanics.
