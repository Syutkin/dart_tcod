## Unreleased

- Prevented native crashes when loading directories or empty files as
  TrueType fonts. `loadTrueType` throws `FileSystemException` for these
  paths and `loadFallbackFont` skips them.

- Added [`TcodTileset.getTileBytes`](doc/rendering.md#reading-tile-pixels) and
  [`TcodRgbaImage.getRegionBytes`](doc/images.md#rgba-sprites) for reading
  packed RGBA pixels. Tile reads now reuse the native buffer.

- Added [`TcodTileset.setTileBytes`](doc/rendering.md#writing-tile-pixels) for
  packed RGBA data and alpha masks. Repeated tile writes reuse a native
  buffer, and `setTile` validates and packs colors in a single pass.

- [`TcodTileset.loadFallbackFont`](doc/rendering.md#fallback-fonts)
  tries the optional `path`, then `family`, then the platform default.
  If all fail, the factory creates an empty tileset.
  Family lookup uses Fontconfig on Linux, the Windows font registry, and
  Core Text on macOS. The tileset exposes the selected file through `path`.

- Added optional pixel `spacing` and `margin` to `TcodTileset.loadTilesheet`
  and `TcodTileset.loadTilesheetFromMemory`.

- Added `TcodSdlAtlas` and `TcodSdlTexture` to render consoles into SDL3
  textures with optional per-cell caching and explicit cache invalidation.

- **Breaking** Removed `TcodRgbaColor`. Use `TcodColor` with optional
  `a = 255` and replace `TcodRgbaColor.fromColor(color, a: n)` with
  `color.withAlpha(n)`. Color equality includes alpha and
  `console.tilesRgb` preserves both alpha channels.

- Added `TcodRgbaImage` for PNG decoding, editing, saving and extracting
  RGBA tiles in Dart. Deprecated `TcodImage.getAlpha()` because native
  libtcod 2.3.4 discards PNG transparency.

- **Breaking** `TcodRandomState` is now an immutable Dart object that stores
  the serialized state in a private `Uint8List`. It no longer extends
  `OwnedNativeResource` or holds a native pointer. Remove calls to
  `state.dispose()`. Continue to call `dispose()` on `TcodRandom`.

- Added `TcodRandom.fromState(state)` and portable snapshots with `toBytes()`
  and `TcodRandomState.fromBytes()`. Snapshots expose `seed`, `algorithm` and
  `distribution`. Both restore paths update all three properties.

- Added `TcodContext.sdlRenderer` for borrowed access to an SDL renderer.

- Added `TcodTileset.renderToRgba(console)` to render a console to a packed
  RGBA pixel buffer without opening a window.

- **Breaking** Replaced `TcodMap.computeVisibleFov()` with the top-level
  `computeFov(transparency, origin)` for visibility masks indexed as `[x][y]`.
  Use `TcodMap.computeFov()` and `isInFov()` to update and query an existing map.

- **Breaking** Removed `TcodConsole.rect()`, `hLine()`, and `vLine()`.
  Use `drawRect()` with explicit colors and code points. See the
  [migration examples](doc/rendering.md#migrating-legacy-rectangle-and-line-calls).

- Added `TcodTileset.loadBdf()` and `loadBdfFromMemory()` for BDF bitmap fonts.

- **Breaking** Removed `TcodTileset.reserve()` and `notifyTileChanged()`.
  libtcod 2.3.4 keeps both operations internal. Drop preallocation calls and
  write changes with `setTile(codePoint, pixels)`. It grows storage and
  notifies observers automatically. There is no public notification by tile ID.

- **Breaking** `TcodPathfinder.addRoot`, `pathFrom`, and `pathTo` now accept
  an `(x: ..., y: ...)` record. Create a reusable weighted grid with
  `TcodSimpleGraph` and pass it to `TcodPathfinder(graph)`. The frontier comes
  from libtcod, and `resolve(goal: ...)` can stop after settling a single goal.

## 1.0.0

- Initial release.
