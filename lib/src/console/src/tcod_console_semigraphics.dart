import '../../color/src/tcod_color.dart';
import '../../image/src/tcod_image.dart';
import 'tcod_console.dart';

typedef CreateSemigraphicImageCallback =
    TcodImage Function({required int width, required int height});

CreateSemigraphicImageCallback _createSemigraphicImage = TcodImage.create;

void debugSetSemigraphicImageFactoryForTest(
  CreateSemigraphicImageCallback factory,
) {
  _createSemigraphicImage = factory;
}

void debugResetSemigraphicImageFactoryForTest() {
  _createSemigraphicImage = TcodImage.create;
}

extension TcodConsoleSemigraphics on TcodConsole {
  /// Draw RGB [pixels] as 2x2 semigraphic tiles at tile [x], [y].
  ///
  /// The input is expected to be a column-major `pixels[x][y]` grid.
  void drawSemigraphics(int x, int y, List<List<TcodColor>> pixels) {
    ensureNotDisposed('drawSemigraphics');
    _requireCoordinate(x, maxExclusive: width, name: 'x');
    _requireCoordinate(y, maxExclusive: height, name: 'y');

    final imageSize = _validatePixelGrid(pixels);
    final outputWidth = (imageSize.width + 1) ~/ 2;
    final outputHeight = (imageSize.height + 1) ~/ 2;
    _requireRectFits(
      x: x,
      y: y,
      width: outputWidth,
      height: outputHeight,
      maxWidth: width,
      maxHeight: height,
    );

    final image = _createSemigraphicImage(
      width: imageSize.width,
      height: imageSize.height,
    );
    try {
      for (var pixelX = 0; pixelX < imageSize.width; pixelX++) {
        final column = pixels[pixelX];
        for (var pixelY = 0; pixelY < imageSize.height; pixelY++) {
          image.putPixel(pixelX, pixelY, column[pixelY]);
        }
      }
      image.blit2x(this, x: x, y: y);
    } finally {
      image.dispose();
    }
  }
}

({int width, int height}) _validatePixelGrid(List<List<TcodColor>> pixels) {
  if (pixels.isEmpty) {
    throw ArgumentError.value(
      pixels.length,
      'pixels.length',
      'pixels must contain at least one column.',
    );
  }
  final pixelHeight = pixels.first.length;
  if (pixelHeight == 0) {
    throw ArgumentError.value(
      pixelHeight,
      'pixels[0].length',
      'pixels columns must contain at least one row.',
    );
  }
  for (var pixelX = 0; pixelX < pixels.length; pixelX++) {
    final column = pixels[pixelX];
    if (column.length != pixelHeight) {
      throw ArgumentError.value(
        column.length,
        'pixels[$pixelX].length',
        'pixels columns must all have the same height.',
      );
    }
    for (var pixelY = 0; pixelY < column.length; pixelY++) {
      requireValidTcodColor(column[pixelY], 'pixels[$pixelX][$pixelY]');
    }
  }
  return (width: pixels.length, height: pixelHeight);
}

void _requireCoordinate(
  int value, {
  required int maxExclusive,
  required String name,
}) {
  if (value < 0 || value >= maxExclusive) {
    throw RangeError.range(value, 0, maxExclusive - 1, name);
  }
}

void _requireRectFits({
  required int x,
  required int y,
  required int width,
  required int height,
  required int maxWidth,
  required int maxHeight,
}) {
  if (x + width > maxWidth) {
    throw RangeError.range(x + width - 1, 0, maxWidth - 1, 'x + width - 1');
  }
  if (y + height > maxHeight) {
    throw RangeError.range(y + height - 1, 0, maxHeight - 1, 'y + height - 1');
  }
}
