# Semigraphics

Semigraphics pack a 2x2 block of image pixels into one console tile. This lets
you draw simple pixel art, minimaps, portraits, meters, and preview widgets at
twice the horizontal and vertical resolution of the console grid.

Use the public package entrypoint:

```dart
import 'package:dart_tcod/dart_tcod.dart';
```

## Native Image Semigraphics

`TcodImage.blit2x(...)` is the direct native-backed API. It reads image pixels
and writes semigraphic tiles to a destination console.

```dart
final image = TcodImage.create(width: 16, height: 16);

try {
  for (var x = 0; x < 16; x += 1) {
    for (var y = 0; y < 16; y += 1) {
      image.putPixel(
        x,
        y,
        TcodColor(r: x * 16, g: y * 16, b: 120),
      );
    }
  }

  image.blit2x(console, x: 4, y: 3);
} finally {
  image.dispose();
}
```

The output size is half the image size, rounded up. A `16x16` image occupies an
`8x8` area on the console.

Use `sourceX`, `sourceY`, `width`, and `height` to blit a source rectangle:

```dart
image.blit2x(
  console,
  x: 10,
  y: 5,
  sourceX: 4,
  sourceY: 4,
  width: 16,
  height: 16,
);
```

## Dart Pixel Grids

For Dart-side pixel grids, `TcodConsole.drawSemigraphics(...)` is usually more
convenient. The grid is column-major, so read and write it as `pixels[x][y]`.

```dart
final pixels = List.generate(
  8,
  (x) => List.generate(
    8,
    (y) => TcodColor(r: 32 + x * 24, g: 48 + y * 20, b: 180),
  ),
);

console.drawSemigraphics(2, 2, pixels);
```

`drawSemigraphics(...)` creates a temporary `TcodImage`, writes the pixels into
it, calls `blit2x(...)`, and disposes the image.

Use `TcodImage.blit2x(...)` directly when you already have an image or want to
reuse one across frames. Use `TcodConsole.drawSemigraphics(...)` when you have a
Dart `List<List<TcodColor>>` and want a compact convenience call.

## Common Uses

Semigraphics are useful when a full custom renderer would be too much, but one
console tile per sprite is too coarse:

- actor portraits or status icons;
- minimaps;
- compact bar charts and meters;
- small animated effects;
- preview thumbnails generated from image or procedural data.

Related guides:

- Image loading and blitting: [`images.md`](images.md)
- Rendering walkthrough: [`rendering.md`](rendering.md)
