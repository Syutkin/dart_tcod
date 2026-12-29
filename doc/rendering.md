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

Both `TcodTileset.loadTilesheet` and `TcodTileset.loadTilesheetFromMemory`
accept `spacing` (pixels between adjacent tiles) and `margin` (pixels on each
outer edge). Both default to zero, which keeps the native PNG loader.
For example, a 2×2 grid of 8×16 tiles with `spacing: 1, margin: 2` requires a
21×37 PNG. With padding, Dart decodes the PNG and skips the separators
when copying pixels to libtcod. Negative offsets throw `RangeError`.
A padded grid with empty or partial tiles throws `FormatException`.

Load BDF bitmap fonts with `TcodTileset.loadBdf(path: 'font.bdf')` or
`TcodTileset.loadBdfFromMemory(bytes: bytes)`. The font supplies its tile
dimensions and glyph code points. File access failures raise
`FileSystemException`, and libtcod reports font decoding failures through
`TcodNativeException`.

The returned `TcodTileset` owns a native resource. Keep it alive for any context
that was created with it, and call `dispose()` when finished.

Tileset pixels, RGBA images and console tiles use `TcodColor`.
Alpha defaults to 255
(opaque). Use `TcodColor.transparent` for transparent black or
`color.withAlpha(128)` for a translucent copy.

`hexValue` and `fromHex` use `0xRRGGBB`. Use `hexRgbaValue` and
`fromHexRgba` to round-trip all four channels as `0xRRGGBBAA`.
RGB arithmetic and HSV adjustments keep the original alpha. Both `lerp`
and `generateMap` interpolate alpha along with RGB.

### Reading tile pixels

Use `tileset.getTileBytes(codePoint)` to copy a tile as a packed RGBA
`Uint8List` with four bytes per pixel in row-major order. The copy remains
valid after disposal. Like `getTile`, it returns `null` when libtcod reports
a missing tile. Some tilesets map unassigned characters to a blank tile.

```dart
final bytes = source.getTileBytes(codePoint);
if (bytes != null) destination.setTileBytes(codePoint, bytes);
```

Use matching tile dimensions for both tilesets.

### Writing tile pixels

Use `tileset.setTile(codePoint, colors)` for a row-major list of
`TcodColor` values. If you already have a `Uint8List`, use
`tileset.setTileBytes(codePoint, bytes)`. The buffer length determines
the format for a tile with `tileWidth * tileHeight` pixels.

| Bytes per pixel | Format |
| --- | --- |
| 1 | Alpha mask with white RGB channels. Zero is transparent and 255 is opaque. |
| 4 | Packed RGBA in red, green, blue, alpha order. |

Both formats start at the top left and have no row padding. Other lengths
throw `ArgumentError`. The tileset copies the input before returning, so you
can reuse the same buffer for the next glyph.

### Fallback fonts

The factory constructor `TcodTileset.loadFallbackFont` tries an explicit file,
a named family, then the platform monospace font. It skips omitted options,
missing files and fonts that libtcod cannot load. It returns the first
loaded tileset or an empty tileset with the requested tile dimensions.
An empty tileset has a null `path` and can be populated with `setTile`.

```dart
final font = TcodTileset.loadFallbackFont(
  tileWidth: 16,
  tileHeight: 16,
  path: 'data/fonts/Mono.ttf',
  family: 'DejaVu Sans Mono',
);
try {
  print(font.path);
} finally {
  font.dispose();
}
```

- Relative paths start at the process working directory. Use
  `TcodTileset.loadTrueType` to require one specific file.
- Linux checks the family names returned by Fontconfig's `fc-match`.
  Windows checks user and system font registrations. macOS uses Core Text.
- Omit both selectors or use `family: 'monospace'` to request the default.
  Linux uses `fc-match monospace`, Windows uses `%SystemRoot%\Fonts\LUCON.TTF`,
  and macOS uses `/System/Library/Fonts/SFNSMono.ttf`.
- Blank selectors and embedded NUL characters throw `ArgumentError`.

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

For SDL interoperability, `context.sdlRenderer` returns a borrowed
`TcodSdlRenderer` when the context has an SDL renderer and `null` otherwise.
Use its `address` only while the context is alive. The context releases the
renderer when disposed. Reading the address after disposal throws
`TcodDisposedException`.

Create a drawable console with `TcodConsole.create(width: ..., height: ...)`.
Console APIs use zero-based `(x, y)` tile coordinates. `x` is the horizontal
column and `y` is the vertical row.

Both `TcodContext` and `TcodConsole` own native resources. Call `dispose()` for
deterministic cleanup.

## Rendering consoles to SDL textures

Use one `TcodSdlAtlas` per renderer and tileset. Each `TcodSdlTexture` binds
one console to its own RGBA render target. Create these objects once and call
`render()` after updating the console. The call restores the previous SDL
render target and leaves composition and presentation to the application.

The following function takes two existing consoles. The application supplies
`update` to advance a frame and `present` to draw both textures in order
and present once using the same SDL renderer.

```dart
void drawLayers(
  TcodContext context,
  TcodTileset tileset,
  TcodConsole terrain,
  TcodConsole actors,
  bool Function() update,
  void Function(int terrainAddress, int actorsAddress) present,
) {
  final renderer = context.sdlRenderer;
  if (renderer == null) throw StateError('An SDL renderer is required.');
  final atlas = TcodSdlAtlas.create(renderer: renderer, tileset: tileset);
  try {
    final floor = TcodSdlTexture.create(atlas: atlas, console: terrain);
    final sprites = TcodSdlTexture.create(atlas: atlas, console: actors);
    while (update()) {
      floor.render();
      sprites.render();
      present(floor.address, sprites.address);
    }
  } finally {
    atlas.dispose(); // Releases both textures and their caches.
  }
}
```

- `width` and `height` are pixel dimensions. An 80×50 console with 16×16
  tiles produces a 1280×800 texture. Render once before sampling it.
- Set every background on a transparent layer to `TcodColor.transparent`
  through `tilesRgb`, including empty cells. A glyph drawn over transparent
  black produces premultiplied RGBA. Use `SDL_BLENDMODE_BLEND_PREMULTIPLIED`
  when compositing that texture to avoid darkening translucent edges twice.
- By default each texture has its own cache. Pass `cached: false` for full
  redraws. After `SDL_EVENT_RENDER_TARGETS_RESET` or external changes to the
  texture, call `invalidateCache()` before the next `render()`.
- Use the [same SDL runtime](runtime_installation.md#sdl3-interop) and render
  thread throughout. The texture address is borrowed. Never destroy it via
  SDL or retain it after disposal. The atlas retains the native tileset.
  Keep the source console alive for every render.
- Call `texture.dispose()` to release one layer early. Disposing an atlas
  releases all its textures. Disposing the context releases all remaining
  atlases before destroying the renderer. These calls are idempotent.
  Console and tileset wrappers remain the caller's responsibility.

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
  `tiles[x][y]`. It preserves both foreground and background alpha.
  Native RGB calls such as `putCharEx` ignore the supplied alpha.

Codepoints are integer Unicode scalar values;
for ASCII literals, `'#'.codeUnitAt(0)` is usually enough.

For image blitting and semigraphic pixel-grid examples, read
[`images.md`](images.md) and [`semigraphics.md`](semigraphics.md).

### Migrating legacy rectangle and line calls

Use `drawRect()` for the former `rect()`, `hLine()`, and `vLine()` calls.
Pass the colors the old calls drew with. The examples use libtcod's initial
console colors, white and black.

```dart
const foreground = TcodColor(r: 255, g: 255, b: 255);
const background = TcodColor(r: 0, g: 0, b: 0);

// rect(x, y, width, height) clears characters and paints the background.
console.drawRect(x, y, width, height, codePoint: 0x20, background: background);

// rect(x, y, width, height, clear: false) paints only the background.
console.drawRect(x, y, width, height, background: background);

// hLine(x, y, length) draws ─ across a one-cell-high rectangle.
console.drawRect(
  x, y, length, 1,
  codePoint: 0x2500, foreground: foreground, background: background,
);

// vLine(x, y, length) draws │ down a one-cell-wide rectangle.
console.drawRect(
  x, y, 1, length,
  codePoint: 0x2502, foreground: foreground, background: background,
);
```

Pass the same `backgroundFlag` if the original call used a custom blend mode.
Omitting a color preserves that channel. Omitting `codePoint` preserves
characters. The origin must be inside the console. The right and bottom edges
are clipped to the console bounds. Validate the full area before calling if
your code relied on the old exception for an area extending beyond the console.

## Field of view from a transparency grid

`computeFov()` takes a rectangular grid indexed as `transparency[x][y]`.
Each inner list is a column. Use `true` for cells that let light through.
The result is a separate visibility mask indexed as `visible[x][y]`.

```dart
const transparency = [
  [true, true],
  [true, false],
  [true, true],
];
final visible = computeFov(
  transparency,
  (x: 0, y: 1),
  maxRadius: 8,
  algorithm: TcodFovAlgorithm.symmetricShadowcast,
);
final canSeeWall = visible[1][1];
```

Replace `map.computeVisibleFov(x, y)` with
`computeFov(transparency, (x: x, y: y))` when you only need a visibility mask.
When you already have a `TcodMap`, call `map.computeFov(x, y)` and read each
cell with `map.isInFov(x, y)`. This updates the map in place and lets you
reuse it for several viewpoints.

## Rendering to RGBA without a window

Call `tileset.renderToRgba(console)` to render a console in software.
The result contains `width` and `height` in pixels and a Dart-owned
`Uint8List pixels`. Each pixel takes four bytes in RGBA order. Rows are packed
from top to bottom, with no padding between rows.

```dart
final (:width, :height, :pixels) = tileset.renderToRgba(console);
final firstPixel = pixels.sublist(0, 4);
```

The buffer remains usable after disposing the tileset and console.

## Presenting

Call `context.present(console)` to render a console to the context window. Pass
`TcodViewportOptions` when you need integer scaling, aspect preservation,
letterbox color, or alignment controls.

The context borrows the console for the present call. The caller keeps ownership
of both wrappers and is responsible for disposing them.
