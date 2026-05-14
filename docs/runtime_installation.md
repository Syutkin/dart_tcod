# Runtime Installation

This package targets Dart Native desktop applications. The supported runtime
matrix is:

- Linux x64
- macOS x64
- macOS arm64
- Windows x64

Web, mobile, and other native targets are outside the current support matrix.

## Loading Order

Public wrappers load `libtcod` lazily on first use. Configure the runtime before
creating any context, console, tileset, random generator, map, image, path, or
other wrapper object.

Runtime resolution uses this order:

1. `TcodRuntime.configure(libraryPath: ..., sdlLibraryPath: ...)`
2. `DART_TCOD_LIB_PATH`
3. matching native library files in the current working directory
4. bundled package runtime files under `tcod/`
5. platform default system library names

For packaged applications, prefer an explicit path resolved from the executable
directory:

```dart
import 'package:dart_tcod/dart_tcod.dart';

void main() {
  TcodRuntime.configure(
    libraryPath: 'native/libtcod.so',
    sdlLibraryPath: 'native/libSDL3.so.0',
    resolveRelativeToExecutable: true,
  );

  // Create dart_tcod wrappers after runtime configuration.
}
```

Use the platform library name for the target package:

- Linux: `libtcod.so`
- macOS: `libtcod.dylib`
- Windows: `libtcod.dll`

The exact packaged `libtcod` file can include a version suffix or live behind a
symlink in development layouts. Runtime builds copy `libtcod`, SDL3, and the
other runtime dependencies used by the supported desktop package layout.
Whether SDL3 is included in a pub.dev release package is a separate release
policy decision.

## Platform Expectations

On Linux, package `libtcod`, `libSDL3.so.0`, and required runtime dependencies
together in the application runtime directory.

On macOS, package `libtcod.dylib`, `libSDL3.dylib`, and required runtime
dependencies together in the application runtime directory.

On Windows, place `libtcod.dll`, `SDL3.dll`, and the other runtime DLLs in the
same application runtime directory or another directory already on `PATH`.

## SDL3 Interop

`dart_tcod` does not expose the broad Python `tcod.sdl.*` API. If an
application uses `package:sdl3` directly, configure `package:sdl3` to load the
same SDL3 dynamic library passed to `TcodRuntime.configure(sdlLibraryPath: ...)`
or otherwise made visible to the platform dynamic loader.

Do not load `libtcod` against one SDL3 runtime while `package:sdl3` loads
another SDL3 runtime in the same process. Use the matching platform file:

- Linux: `libSDL3.so.0`
- macOS: `libSDL3.dylib`
- Windows: `SDL3.dll`

## Local Development

Clone with recursive submodules:

```sh
git clone --recurse-submodules <repo>
```

or initialize submodules after cloning:

```sh
git submodule update --init --recursive
```

The repository keeps two native inputs separate:

- `tcod/` contains extracted runtime packages used for bundled desktop binaries.
- `libtcod/` is the pinned upstream source checkout used for headers, docs, and
  runtime rebuilds.

Use `dart tool/build_libtcod.dart --target <target>` only when refreshing or
validating runtime packages. Normal package development should rely on the
existing vendored runtime packages under `tcod/`, explicit
`TcodRuntime.configure(...)`, or `DART_TCOD_LIB_PATH`.

Before cutting a release or refreshing bundled runtime artifacts, follow
`docs/release_checklist.md`.
