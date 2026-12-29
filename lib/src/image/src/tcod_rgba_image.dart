import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../color/color.dart';
import 'tcod_image.dart';

/// A mutable 8-bit RGBA image stored in Dart memory. No disposal is needed.
final class TcodRgbaImage {
  TcodRgbaImage._(this._image);

  /// Create a transparent black image.
  factory TcodRgbaImage.create({required int width, required int height}) {
    if (width <= 0) throw RangeError.range(width, 1, null, 'width');
    if (height <= 0) throw RangeError.range(height, 1, null, 'height');
    return TcodRgbaImage._(
      img.Image(width: width, height: height, numChannels: 4),
    );
  }

  /// Read the first frame of a PNG file, preserving transparency.
  factory TcodRgbaImage.load(String path) {
    final bytes = File(path).readAsBytesSync();
    try {
      return TcodRgbaImage.fromBytes(bytes);
    } on FormatException catch (error) {
      throw FormatException('$path: ${error.message}');
    }
  }

  /// Decode the first frame of an encoded PNG. Invalid data throws [FormatException].
  factory TcodRgbaImage.fromBytes(Uint8List bytes) {
    final img.Image? decoded;
    try {
      decoded = img.decodePng(bytes, frame: 0);
    } on img.ImageException catch (error) {
      throw FormatException('Failed to decode PNG: $error');
    }
    if (decoded == null) throw const FormatException('Failed to decode PNG.');
    if (decoded.format == img.Format.uint8 &&
        decoded.numChannels == 4 &&
        !decoded.hasPalette) {
      return TcodRgbaImage._(decoded);
    }
    return TcodRgbaImage._(
      decoded.convert(format: img.Format.uint8, numChannels: 4),
    );
  }

  final img.Image _image;

  int get width => _image.width;
  int get height => _image.height;

  /// Return the pixel at zero-based coordinates from the top left.
  TcodColor getPixel(int x, int y) {
    _checkPixel(x, y);
    final pixel = _image.getPixel(x, y);
    return TcodColor(
      r: pixel.r.toInt(),
      g: pixel.g.toInt(),
      b: pixel.b.toInt(),
      a: pixel.a.toInt(),
    );
  }

  /// Replace all four channels at [x], [y].
  void setPixel(int x, int y, TcodColor color) {
    _checkPixel(x, y);
    requireValidTcodColor(color, 'color');
    _image.setPixelRgba(x, y, color.r, color.g, color.b, color.a);
  }

  void _checkPixel(int x, int y) {
    RangeError.checkValueInInterval(x, 0, width - 1, 'x');
    RangeError.checkValueInInterval(y, 0, height - 1, 'y');
  }

  /// Copy a nonempty rectangle of pixels in row-major order.
  List<TcodColor> getRegion({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    _checkRegion(x, y, width, height);
    return [
      for (var row = y; row < y + height; row++)
        for (var column = x; column < x + width; column++)
          getPixel(column, row),
    ];
  }

  /// Copy a nonempty rectangle into a packed, row-major RGBA buffer.
  ///
  /// The result contains four bytes per pixel, with no row padding.
  Uint8List getRegionBytes({
    required int x,
    required int y,
    required int width,
    required int height,
  }) {
    _checkRegion(x, y, width, height);
    // All constructors store unpaletted 8-bit RGBA pixels.
    final source = _image.toUint8List();
    final stride = _image.rowStride;
    final rowBytes = width * 4;
    final result = Uint8List(rowBytes * height);
    var offset = y * stride + x * 4;
    for (var start = 0; start < result.length; start += rowBytes) {
      result.setRange(start, start + rowBytes, source, offset);
      offset += stride;
    }
    return result;
  }

  void _checkRegion(int x, int y, int width, int height) {
    _checkPixel(x, y);
    RangeError.checkValueInInterval(width, 1, this.width - x, 'width');
    RangeError.checkValueInInterval(height, 1, this.height - y, 'height');
  }

  /// Write this image as a PNG file.
  void save(String path) => File(path).writeAsBytesSync(img.encodePng(_image));

  /// Copy the RGB channels into a native image, discarding alpha.
  /// The caller must dispose the returned image.
  TcodImage toTcodImage() => TcodImage.fromRgbPixels(
    width: width,
    height: height,
    pixels: [
      for (final pixel in _image)
        TcodColor(r: pixel.r.toInt(), g: pixel.g.toInt(), b: pixel.b.toInt()),
    ],
  );
}
