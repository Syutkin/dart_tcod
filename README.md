# dart_tcod

`dart_tcod` is a Dart Native desktop package for building roguelikes and
grid-based tools with [`libtcod`](https://github.com/libtcod/libtcod).

It keeps the raw `dart:ffi` bindings internal and exposes a smaller Dart API
for common `libtcod` workflows: windows, consoles, tilesets, colors, input,
field of view, pathfinding, random numbers, images, BSP trees, noise, and line
helpers.

## Status

`dart_tcod` is usable, tested against real native libraries, and still evolving.
Expect the public API to continue improving as more `libtcod` features are
wrapped.

Supported targets:

- Linux x64
- macOS x64
- macOS arm64
- Windows x64

Web, mobile, and other native targets are not supported.

## Features

- Create `libtcod` rendering contexts and present console output.
- Poll or wait for keyboard, mouse, text, window, and quit events.
- Draw console tiles, text, rectangles, frames, semigraphics, and colors.
- Load tilesheets and manage tileset glyph data.
- Use deterministic random number generators and dice helpers.
- Build maps, update transparency/walkability, and compute field of view.
- Find paths with map-backed paths, Dijkstra maps, and grid pathfinders.
- Load, save, mutate, transform, and blit images.
- Split and traverse BSP trees.
- Sample procedural noise.
- Generate and transform terrain heightmaps.
- Generate line coordinates for grid algorithms.

## Quick Start

Use the public package entrypoint:

```dart
import 'package:dart_tcod/dart_tcod.dart';
```

This example opens a window, draws one frame, and exits when the window is
closed:

```dart
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

const screenWidth = 80;
const screenHeight = 50;

void main() {
  TcodTileset? tileset;
  TcodContext? context;
  TcodConsole? console;

  try {
    final tilesetPath = Platform.script
        .resolve('../data/dejavu10x10_gs_tc.png')
        .toFilePath(windows: Platform.isWindows);

    tileset = TcodTileset.loadTilesheet(
      path: tilesetPath,
      columns: 32,
      rows: 8,
      charmap: TcodTilesetCharmap.tcod,
    );

    context = TcodContext.create(
      options: TcodContextOptions(
        columns: screenWidth,
        rows: screenHeight,
        windowTitle: 'dart_tcod',
        resizable: true,
      ),
      tileset: tileset,
    );

    console = TcodConsole.create(width: screenWidth, height: screenHeight)
      ..clear()
      ..drawFrame(
        1,
        1,
        30,
        5,
        title: 'Hello',
        foreground: const TcodColor(r: 180, g: 220, b: 255),
      )
      ..print(
        3,
        3,
        'Hello from libtcod',
        foreground: const TcodColor(r: 255, g: 220, b: 120),
      );

    context.present(
      console,
      viewport: const TcodViewportOptions(integerScaling: true),
    );

    while (true) {
      final event = context.waitForEvent();
      if (event is TcodQuitEvent) {
        break;
      }
    }
  } on TcodLoadException catch (error) {
    stderr.writeln('Failed to load libtcod.');
    stderr.writeln(error);
  } finally {
    console?.dispose();
    context?.dispose();
    tileset?.dispose();
  }
}
```

See [`docs/rendering.md`](docs/rendering.md) for a fuller rendering walkthrough.

## Native Runtime Loading

Public wrappers load `libtcod` lazily on first use. In normal desktop builds the
package can use bundled runtime files, but applications can also configure an
explicit native library path before creating any wrapper object:

```dart
TcodRuntime.configure(
  libraryPath: 'native/libtcod.so',
  sdlLibraryPath: 'native/libSDL3.so.0',
  resolveRelativeToExecutable: true,
);
```

Runtime resolution checks, in order:

1. paths configured with `TcodRuntime.configure(...)`;
2. `DART_TCOD_LIB_PATH`;
3. matching native library files in the current working directory;
4. bundled package runtime files;
5. platform default system library names.

For platform file names, packaging expectations, and SDL3 interop notes, read
[`docs/runtime_installation.md`](docs/runtime_installation.md).

## Coordinate Conventions

Tile and grid APIs use zero-based `(x, y)` coordinates. `x` is the horizontal
column and must satisfy `0 <= x < width`; `y` is the vertical row and must
satisfy `0 <= y < height`.

For grid-backed wrappers, `width` means the number of columns, `height` means
the number of rows, and `cellCount == width * height`.

Nested Dart tile buffers are column-major: access them as `tiles[x][y]`. This
includes console tile views and tutorial map buffers.

## Examples

The [`example/`](example/) directory contains a standalone desktop tutorial app
with tilesheets, image assets, map rendering, input handling, FOV, pathfinding,
procedural generation, and save/load flow. It follows the
[`tcod` v2 roguelike tutorial](https://rogueliketutorials.com/tutorials/tcod/v2/)
with a few package-specific additions.

From the example package directory:

```sh
dart run bin/main.dart
```

## Development Disclosure

This library has been developed with assistance from OpenAI Codex. Project
maintainers remain responsible for review, testing, and release decisions.

## More Documentation

- Rendering guide: [`docs/rendering.md`](docs/rendering.md)
- Images: [`docs/images.md`](docs/images.md)
- Semigraphics: [`docs/semigraphics.md`](docs/semigraphics.md)
- Heightmaps: [`docs/heightmaps.md`](docs/heightmaps.md)
- Procedural generation: [`docs/procedural_generation.md`](docs/procedural_generation.md)
- Runtime installation: [`docs/runtime_installation.md`](docs/runtime_installation.md)
- Native resource ownership: [`docs/wrapper_ownership.md`](docs/wrapper_ownership.md)
- Contributing: [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Release checklist: [`docs/release_checklist.md`](docs/release_checklist.md)
- Publishing guidance: [`docs/publishing.md`](docs/publishing.md)
