# Extracted `libtcod` Runtime Packages

`tcod/` stores extracted upstream runtime packages used for bundled desktop
runtime binaries.

The project resolves bundled runtime binaries directly from these package
directories:

- Linux x64: `lib/libtcod.so.<pinned-version>`
- macOS x64: `lib/libtcod.<pinned-version>.dylib`
- macOS arm64: `lib/libtcod.<pinned-version>.dylib`
- Windows x64: `bin/libtcod.dll`

These extracted packages are the source of truth for bundled runtime binaries
only.

Headers and upstream docs are now sourced from the separate `libtcod/` git
checkout at the repository root:

- headers: `libtcod/src/libtcod/`
- docs: `libtcod/docs/`

## Refresh Procedure

Start from a checkout with recursive submodules initialized. The root
`libtcod/` submodule contains its own `vcpkg/` checkout, and the runtime build
script requires `libtcod/vcpkg/scripts/buildsystems/vcpkg.cmake`.

Use `docs/release_checklist.md` as the higher-level release gate for submodule
state, compatibility notes, and release-note items. This file only documents
the runtime package mechanics.

```sh
git submodule update --init --recursive
dart pub get
```

Build each supported runtime target on a matching host:

```sh
dart tool/build_libtcod.dart --target linux-x64
dart tool/build_libtcod.dart --target macos-x64
dart tool/build_libtcod.dart --target macos-arm64
dart tool/build_libtcod.dart --target windows-x64
```

Use direct `dart tool/build_libtcod.dart` invocation for this bootstrap step.
`dart run tool/build_libtcod.dart` runs package build hooks first, and the
build hook intentionally fails when the packaged runtime binary is missing.

The build copies the native runtime into the canonical package layout:

- Linux x64: `tcod/libtcod-<version>-x64-linux/lib/libtcod.so.<version>`
- macOS x64: `tcod/libtcod-<version>-x64-osx/lib/libtcod.<version>.dylib`
- macOS arm64: `tcod/libtcod-<version>-arm64-osx/lib/libtcod.<version>.dylib`
- Windows x64: `tcod/libtcod-<version>-x64-windows/bin/libtcod.dll`

The Linux and macOS layouts also include the expected `libtcod` alias symlinks.
The Windows layout includes vcpkg-built runtime DLLs copied next to
`libtcod.dll`.

Validate a refreshed package with:

```sh
dart run tool/run_tests_with_coverage.dart
dart run tool/run_smoke_tests.dart
```

Native smoke tests load the packaged `libtcod` binary from `tcod/`. On Linux
and macOS, transitive vcpkg-built libraries must also be discoverable by the
platform dynamic loader. The CI runtime-layout workflow does this by setting
`LD_LIBRARY_PATH` or `DYLD_LIBRARY_PATH` to
`.dart_tool/libtcod-build/vcpkg_installed/<triplet>/lib` before running smoke
tests. On Windows, CI adds the vcpkg `bin` directory and packaged `tcod/.../bin`
directory to `PATH`.

The extracted `tcod/libtcod-*` directories are currently ignored by
`tcod/.gitignore`. Refreshing them produces local or release-package artifacts
unless the packaging policy changes in a separate task.
