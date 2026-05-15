# First Rendering Slice

This guide shows the first public rendering workflow supported by `dart_tcod`:
load a tileset, create a rendering context, draw into a console, present that
console, and dispose owned native resources.

```dart
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';

const screenWidth = 80;
const screenHeight = 50;
const tilesetColumns = 32;
const tilesetRows = 8;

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
      columns: tilesetColumns,
      rows: tilesetRows,
      charmap: TcodTilesetCharmap.tcod,
    );

    context = TcodContext.create(
      options: TcodContextOptions(
        columns: screenWidth,
        rows: screenHeight,
        windowTitle: 'dart_tcod rendering',
        resizable: true,
      ),
      tileset: tileset,
    );

    console = TcodConsole.create(width: screenWidth, height: screenHeight);
    console.clear();
    console.drawFrame(
      1,
      1,
      24,
      5,
      title: 'First frame',
      foreground: const TcodColor(r: 180, g: 220, b: 255),
    );
    console.putCharEx(
      2,
      2,
      '@'.codeUnitAt(0),
      const TcodColor(r: 255, g: 255, b: 255),
      const TcodColor(r: 0, g: 0, b: 0),
    );
    console.print(
      4,
      2,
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
    stderr.writeln(
      'Set DART_TCOD_LIB_PATH, place the native library in the current '
      'working directory, or use extracted vendored packages under tcod/.',
    );
  } finally {
    console?.dispose();
    context?.dispose();
    tileset?.dispose();
  }
}
```

## Setup

Use the package entrypoint for public rendering APIs:

```dart
import 'package:dart_tcod/dart_tcod.dart';
```

Public wrappers load `libtcod` implicitly on first use. Runtime resolution
checks `DART_TCOD_LIB_PATH`, then native library files in the current working
directory, then bundled assets under `tcod/`, and finally system library names
for the active desktop platform.

## Tilesets

Use `TcodTileset.loadTilesheet(...)` to load a PNG tilesheet from a filesystem
path. Pass the number of tile columns and rows in the image, plus a charmap
that maps Unicode codepoints to tiles. The built-in libtcod tilesheet mapping is
available as `TcodTilesetCharmap.tcod`.

The returned `TcodTileset` owns a native resource. Keep it alive for any context
that was created with it, and call `dispose()` when finished.

Tileset pixel APIs use `TcodRgbaColor`, because native tiles are row-major
`TCOD_ColorRGBA` buffers and alpha controls glyph transparency. `TcodColor`
remains the RGB value type for console and image colors.

## Contexts And Consoles

Create a rendering context with `TcodContext.create(...)` and
`TcodContextOptions`. `columns` and `rows` define the default console grid size,
while options such as `windowTitle`, `vsync`, `resizable`, `fullscreen`,
`borderless`, `hidden`, `highPixelDensity`, `windowPosition`, `pixelSize`, and
`renderer` control the native window.
After creation, `TcodContext` exposes matching read-only state getters such as
`isBorderless`, `isHidden`, `isHighPixelDensity`, `isMaximized`, and
`isMinimized`. Mutable window state uses explicit methods: `setBorderless(...)`,
`setInputGrabbed(...)`, `show()`, `hide()`, `maximize()`, `minimize()`, and
`restore()`.

Create a drawable console with `TcodConsole.create(width: ..., height: ...)`.
Console APIs use zero-based `(x, y)` tile coordinates. `x` is the horizontal
column and `y` is the vertical row.

Both `TcodContext` and `TcodConsole` own native resources. Call `dispose()` for
deterministic cleanup.

## Drawing

The first rendering surface supports direct tile and color writes:

- `clear()` resets the console.
- `setChar(...)`, `setForeground(...)`, and `setBackground(...)` update one
  part of a tile.
- `putCharEx(...)` writes a codepoint, foreground color, and background color
  together.
- `print(...)`, `printRect(...)`, and `getHeightRect(...)` handle text layout.
- `drawRect(...)` and `drawFrame(...)` draw simple console shapes.
- `drawSemigraphics(...)` draws a column-major RGB pixel grid as 2x2 Unicode
  semigraphic tiles.
- `tilesRgb` exposes a mutable column-major native tile buffer view as
  `tiles[x][y]`.

Use `TcodColor` for RGB colors. Codepoints are integer Unicode scalar values;
for ASCII literals, `'#'.codeUnitAt(0)` is usually enough.

For image blitting and semigraphic pixel-grid examples, read
[`images.md`](images.md) and [`semigraphics.md`](semigraphics.md).

## Presenting

Call `context.present(console)` to render a console to the context window. Pass
`TcodViewportOptions` when you need integer scaling, aspect preservation,
letterbox color, or alignment controls.

The context borrows the console for the present call. The caller keeps ownership
of both wrappers and is responsible for disposing them.
