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

## Coordinate Conventions

Tile and grid APIs use zero-based `(x, y)` coordinates. `x` is the
horizontal column and must satisfy `0 <= x < width`; `y` is the vertical row
and must satisfy `0 <= y < height`.

For grid-backed wrappers, `width` means the number of columns, `height` means
the number of rows, and `cellCount == width * height`.

Nested Dart tile buffers are column-major: access them as `tiles[x][y]`.
This includes console tile views and tutorial map buffers.

## Local Upstream Layout

Bundled runtime binaries and upstream source inputs are split on purpose:

- `tcod/` contains extracted upstream runtime packages used for bundled desktop binaries.
- `libtcod/` is a pinned git submodule pointing at the upstream `libtcod` repository and is used as the source of headers and local docs for future FFI generation work.

The runtime loader and build hook resolve bundled runtime binaries directly
from platform-specific package directories under `tcod/`.

Public wrappers load `libtcod` implicitly on first use. Runtime resolution
checks `DART_TCOD_LIB_PATH`, then matching library filenames in the current
working directory, then bundled assets under `tcod/`, and finally the default
system library names for the active desktop platform.

Applications can also set the default native runtime path in code before the
first wrapper call. For packaged applications, relative paths can be resolved
from the directory containing the executable:

```dart
TcodRuntime.configure(
  libraryPath: 'native/libtcod.so',
  sdlLibraryPath: 'native/libSDL3.so.0',
  resolveRelativeToExecutable: true,
);
```

See `docs/runtime_installation.md` for supported desktop targets, platform
library names, transitive dependency expectations, and SDL3 interop notes.

## SDL3 Interop

`dart_tcod` does not wrap the broad `tcod.sdl.*` API directly. If an
application needs low-level SDL3 access, use
[`package:sdl3`](https://pub.dev/packages/sdl3) alongside `dart_tcod`.

When sharing SDL-level state or native handles, configure both packages to use
the same SDL3 dynamic library. For example, with native libraries packaged next
to the application executable:

```dart
import 'package:dart_tcod/dart_tcod.dart';
import 'package:sdl3/sdl3.dart';

void main() {
  TcodRuntime.configure(
    libraryPath: 'native/libtcod.so',
    sdlLibraryPath: 'native/libSDL3.so.0',
    resolveRelativeToExecutable: true,
  );

  SdlDynamicLibraryService().set('sdl', '/absolute/path/to/native/libSDL3.so.0');

  // Create contexts, consoles, tilesets, or call package:sdl3 APIs after both
  // native runtime paths are configured.
}
```

On Windows, pass the matching `SDL3.dll`; on macOS, pass the matching
`libSDL3.dylib`. `dart_tcod` runtime builds copy SDL3 next to `libtcod` for
validation and app packaging. Whether those SDL3 files are included in a
pub.dev release package is a release-policy decision. Avoid loading `libtcod`
from one SDL3 runtime and `package:sdl3` from another SDL3 runtime in the same
process.

For supported vendored targets in the current package matrix, those packaged
binaries are required inputs for build and release validation. Missing
packaged binaries under `tcod/` are treated as packaging errors, while targets
outside the supported vendored matrix simply do not emit bundled assets.

The local upstream source checkout is expected at:

- `libtcod/src/libtcod/` for headers
- `libtcod/docs/` for upstream documentation sources

Future `ffigen` setup should read headers from `libtcod/`, not from system
include paths and not from the extracted runtime packages under `tcod/`.

When cloning this repository, initialize the submodule as well:

```bash
git clone --recurse-submodules <repo>
```

or after an existing clone:

```bash
git submodule update --init --recursive
```

## File and Namespace Conventions

- `lib/dart_tcod.dart` is the public package entrypoint and should export only
  safe Dart APIs.
- `lib/src/<domain>/<domain>.dart` files are internal domain barrels used to
  group safe wrapper APIs before they are selectively re-exported publicly.
- `lib/src/<domain>/src/` contains implementation files for that domain.
- `lib/src/wrapper/` contains shared internal wrapper infrastructure and
  native-call helper layers.
- `lib/src/bindings/tcod.g.dart` is generated raw FFI and must stay internal.
- Tests should mirror the package structure with focused directories under
  `test/`, such as `test/context/`, `test/console/`, and `test/wrapper/`.

## Roadmap and TODO Updates

When an implementation slice changes scope, phase ordering, public behavior, or
completion status, update the tracking docs in the same change set:

- Update `docs/libtcod_roadmap.md` first when phase scope, architecture,
  dependencies, or done criteria change.
- Update `docs/libtcod_todo.md` for task checkoffs, next/later ordering, and
  phase status text.
- Keep phase headings and numbers identical between the roadmap and TODO.
- Do not check off a TODO item until its code, docs, and relevant tests or
  manual verification are complete.

## Project Docs

- Roadmap: `docs/libtcod_roadmap.md`
- Execution TODO: `docs/libtcod_todo.md`
- Runtime installation: `docs/runtime_installation.md`
- Release checklist: `docs/release_checklist.md`
- Publishing guidance: `docs/publishing.md`
- First rendering slice: `docs/rendering.md`
- Wrapper ownership rules: `docs/wrapper_ownership.md`
