import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  group(
    'padded PNG tilesheets',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      for (final (spacing, margin) in [(1, 0), (0, 2), (1, 2)]) {
        test(
          'loads spacing $spacing and margin $margin from disk and memory',
          () {
            final directory = Directory.systemTemp.createTempSync(
              'tcod-padded-',
            );
            addTearDown(() => directory.deleteSync(recursive: true));
            final file = File.fromUri(directory.uri.resolve('sheet.png'));
            const codes = [65, 66, 67, 68];
            // Four 3x2 tiles. Give every pixel a distinct color and alpha.
            final image = TcodRgbaImage.create(
              width: 6 + spacing + 2 * margin,
              height: 4 + spacing + 2 * margin,
            );
            final expected = <int, List<TcodColor>>{};
            for (final (index, code) in codes.indexed) {
              final left = margin + (index % 2) * (3 + spacing);
              final top = margin + (index ~/ 2) * (2 + spacing);
              final tile = <TcodColor>[];
              for (var i = 0; i < 6; i++) {
                final pixel = TcodColor(r: code, g: i, b: 200, a: 128 + i);
                image.setPixel(left + i % 3, top + i ~/ 3, pixel);
                tile.add(pixel);
              }
              expected[code] = tile;
            }
            image.save(file.path);
            final disk = TcodTileset.loadTilesheet(
              path: file.path,
              columns: 2,
              rows: 2,
              charmap: codes,
              spacing: spacing,
              margin: margin,
            );
            addTearDown(disk.dispose);
            final memory = TcodTileset.loadTilesheetFromMemory(
              bytes: file.readAsBytesSync(),
              columns: 2,
              rows: 2,
              charmap: codes,
              spacing: spacing,
              margin: margin,
            );
            addTearDown(memory.dispose);
            expect(disk.path, file.path);
            expect(memory.path, isNull);
            for (final tileset in [disk, memory]) {
              expect((tileset.tileWidth, tileset.tileHeight), (3, 2));
              for (final code in codes) {
                expect(tileset.getTile(code), expected[code]);
              }
            }
          },
        );
      }
    },
  );
}
