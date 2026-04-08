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
