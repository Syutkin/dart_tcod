# Extracted `libtcod` Runtime Packages

`tcod/` stores extracted upstream runtime packages used for bundled desktop
runtime binaries. These packages include `libtcod`, SDL3, and the other runtime
dependencies used by the supported desktop package layout.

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

Use `doc/release_checklist.md` as the higher-level release gate for submodule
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

The `<version>` value is not configured in `pubspec.yaml`. It comes from the
pinned upstream checkout at `libtcod/src/libtcod/version.h`
(`TCOD_STRVERSION`), is copied into generated bindings as
`bindings.TCOD_STRVERSION`, and is used by the runtime package layout via
`vendoredLibtcodVersion`.

The Linux and macOS layouts also include the expected `libtcod` alias symlinks
and bundled runtime dependencies, including SDL3. The Windows layout includes
vcpkg-built runtime DLLs copied next to `libtcod.dll`.

Each extracted package also includes a `licenses/` directory with third-party
license and copyright notices for the bundled runtime components. The top-level
`THIRD_PARTY_NOTICES.md` summarizes the expected notice files.

Validate a refreshed package with:

```sh
dart run tool/validate_runtime_package.dart --target <target>
dart run tool/run_tests_with_coverage.dart
dart run tool/run_smoke_tests.dart
```

Native smoke tests load the packaged `libtcod` and SDL3 binaries from `tcod/`.
On Windows, CI adds the packaged `tcod/.../bin` directory to `PATH` before
running tests and native smoke coverage.
