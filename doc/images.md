# Images

`TcodImage` owns a native `TCOD_Image*`. Use it when you need image file I/O,
pixel access, native transforms, or image-to-console blitting.

Use the public package entrypoint:

```dart
import 'package:dart_tcod/dart_tcod.dart';
```

Call `dispose()` when a native `TcodImage` is no longer needed.

## RGBA sprites

Use `TcodRgbaImage` for PNG pixels with transparency. It stores 8-bit RGBA
channels in Dart memory and needs no disposal. Read a file with `load` or
pass encoded PNG bytes to `fromBytes`. Both read the first frame.

```dart
final page = TcodRgbaImage.load('assets/goblins.png');
final alpha = page.getPixel(16, 32).a;
final pixels = page.getRegionBytes(x: 16, y: 32, width: 16, height: 16);
tileset.setTileBytes(0xe000, pixels);
```

`getRegionBytes` returns a packed RGBA `Uint8List`. Use `getRegion` for a
list of `TcodColor` values. Both return independent row-major copies and
use zero-based pixel coordinates from the top left. The full region must
fit inside the image. To copy a region to a tile, use the destination
tile width and height.

Use `TcodRgbaImage.create(width: 16, height: 16)` for a transparent image,
`setPixel(x, y, color)` to write a `TcodColor`, and `save(path)` to write PNG.
Calling `toTcodImage()` discards alpha and returns a separate native RGB image
that the caller must dispose.

## Loading And Saving

`TcodImage.load(...)` loads PNG or BMP files from the filesystem.

```dart
final image = TcodImage.load('assets/title.png');

try {
  final size = image.size;
  final corner = image.getPixel(0, 0);

  image.putPixel(
    size.width - 1,
    size.height - 1,
    const TcodColor(r: 255, g: 64, b: 64),
  );

  image.flipHorizontal();
  image.save('build/title-flipped.png');
} finally {
  image.dispose();
}
```

You can also create an image from a console. This is useful for screenshots,
post-processing, or saving a rendered console as an image.

```dart
final snapshot = TcodImage.fromConsole(console);
try {
  snapshot.save('build/console.png');
} finally {
  snapshot.dispose();
}
```

## Pixel Access

Native libtcod 2.3.4 discards PNG alpha. The deprecated
`TcodImage.getAlpha(...)` returns 255 for valid pixels. Use
`TcodImage.isPixelTransparent(...)` to check the native color key.

```dart
final image = TcodImage.create(width: 16, height: 16);

try {
  image.clear(const TcodColor(r: 0, g: 0, b: 0));
  image.putPixel(3, 4, const TcodColor(r: 240, g: 200, b: 120));

  final color = image.getPixel(3, 4);
} finally {
  image.dispose();
}
```

Use `getMipmapPixel(...)` to sample an averaged color from a rectangular image
area.

## Transforms

`TcodImage` exposes native transforms for common image operations:

- `clear(...)`
- `invert()`
- `flipHorizontal()`
- `flipVertical()`
- `rotate90(...)`
- `scale(...)`

```dart
image.rotate90(1);
image.scale(width: 32, height: 32);
```

## Blitting To Consoles

`TcodImage.blit(...)` draws an image onto a console with optional scaling and
rotation. Coordinates are console tile coordinates, not image pixels.

```dart
final image = TcodImage.load('assets/logo.png');
try {
  image.blit(
    console,
    x: 20,
    y: 10,
    scaleX: 0.5,
    scaleY: 0.5,
    backgroundFlag: TcodBackgroundFlag.set,
  );
} finally {
  image.dispose();
}
```

For rectangular console fitting, use `blitRect(...)`:

```dart
image.blitRect(
  console,
  x: 2,
  y: 2,
  width: 24,
  height: 12,
);
```

Use `setKeyColor(...)` when a loaded image has a color that should be treated
as transparent during blitting:

```dart
image.setKeyColor(const TcodColor(r: 255, g: 0, b: 255));
```

For double-resolution image-to-console blitting, read
[`semigraphics.md`](semigraphics.md).

Related guides:

- Rendering walkthrough: [`rendering.md`](rendering.md)
- Native resource ownership: [`wrapper_ownership.md`](wrapper_ownership.md)
