import 'dart:io';
import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

void main() {
  const clear = TcodRgbaColor(r: 0, g: 0, b: 0, a: 0);
  const half = TcodRgbaColor(r: 12, g: 34, b: 56, a: 128);
  const opaque = TcodRgbaColor(r: 65, g: 65, b: 65);

  test('copies an offset rectangle in row-major order', () {
    final image = TcodRgbaImage.create(width: 4, height: 3)
      ..setPixel(1, 1, half)
      ..setPixel(2, 1, opaque)
      ..setPixel(3, 2, half);
    final region = image.getRegion(x: 1, y: 1, width: 3, height: 2);
    image.setPixel(1, 1, clear);
    expect(region, [half, opaque, clear, clear, clear, half]);
    expect(image.getPixel(1, 1), clear);
  });

  test('round trips PNG pixels with full, partial and zero opacity', () {
    final directory = Directory.systemTemp.createTempSync('tcod-rgba-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/sprites.png';
    const hidden = TcodRgbaColor(r: 100, g: 40, b: 22, a: 0);
    TcodRgbaImage.create(width: 3, height: 1)
      ..setPixel(0, 0, hidden)
      ..setPixel(1, 0, half)
      ..setPixel(2, 0, opaque)
      ..save(path);
    final image = TcodRgbaImage.load(path);
    expect((image.width, image.height), (3, 1));
    expect(image.getRegion(x: 0, y: 0, width: 3, height: 1), [
      hidden,
      half,
      opaque,
    ]);
  });

  test('decodes an RGB PNG as opaque', () {
    final rgb = img.Image(width: 1, height: 1)..setPixelRgb(0, 0, 65, 65, 65);
    expect(TcodRgbaImage.fromBytes(img.encodePng(rgb)).getPixel(0, 0), opaque);
  });

  test('reports invalid PNG data and includes the path for files', () {
    final bytes = Uint8List.fromList([137, 80, 78]);
    expect(() => TcodRgbaImage.fromBytes(bytes), throwsFormatException);
    final directory = Directory.systemTemp.createTempSync('tcod-invalid-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/bad.png')..writeAsBytesSync(bytes);
    expect(
      () => TcodRgbaImage.load(file.path),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(file.path),
        ),
      ),
    );
  });

  test('rejects invalid dimensions, pixels and regions', () {
    expect(() => TcodRgbaImage.create(width: 0, height: 1), throwsRangeError);
    final image = TcodRgbaImage.create(width: 3, height: 2);
    expect(() => image.getPixel(-1, 0), throwsRangeError);
    expect(() => image.setPixel(0, 2, half), throwsRangeError);
    expect(
      () => image.getRegion(x: 1, y: 1, width: 3, height: 1),
      throwsRangeError,
    );
    expect(
      () => image.getRegion(x: 1, y: 1, width: 1, height: 0),
      throwsRangeError,
    );
  });
}
