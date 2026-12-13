import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _font = '''STARTFONT 2.1
FONT smoke-test
SIZE 2 75 75
FONTBOUNDINGBOX 2 2 0 0
CHARS 1
STARTCHAR A
ENCODING 65
SWIDTH 1000 0
DWIDTH 2 0
BBX 2 2 0 0
BITMAP
80
C0
ENDCHAR
ENDFONT
''';

void main() {
  group(
    'BDF tileset native smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('loads the same glyph from a file and from memory', () {
        final directory = Directory.systemTemp.createTempSync('dart-tcod-bdf-');
        addTearDown(() => directory.deleteSync(recursive: true));
        final file = File.fromUri(directory.uri.resolve('font.bdf'));
        final bytes = Uint8List.fromList(ascii.encode(_font));
        file.writeAsBytesSync(bytes);

        final fromFile = TcodTileset.loadBdf(path: file.path);
        addTearDown(fromFile.dispose);
        final fromMemory = TcodTileset.loadBdfFromMemory(bytes: bytes);
        addTearDown(fromMemory.dispose);
        // Glyphs are independent of the source file and buffer after loading.
        file.deleteSync();
        bytes.fillRange(0, bytes.length, 0);

        expect(fromFile.path, file.path);
        expect(fromMemory.path, isNull);
        for (final tileset in [fromFile, fromMemory]) {
          expect((tileset.tileWidth, tileset.tileHeight), (2, 2));
          expect(tileset.columns, isNull);
          expect(tileset.rows, isNull);
          expect(tileset.charmap, isNull);
          expect(tileset.getTile(65)?.map((pixel) => pixel.a), [
            255,
            0,
            255,
            255,
          ]);
        }
      });

      test(
        'reports native errors with invalid data and I/O errors for files',
        () {
          final directory = Directory.systemTemp.createTempSync(
            'dart-tcod-bdf-',
          );
          addTearDown(() => directory.deleteSync(recursive: true));
          final file = File.fromUri(directory.uri.resolve('invalid.bdf'));
          final bytes = Uint8List.fromList(ascii.encode('not a BDF font'));
          final invalidBdf = throwsA(
            isA<TcodNativeException>()
                .having(
                  (error) => error.nativeSymbol,
                  'symbol',
                  'TCOD_load_bdf_memory',
                )
                .having((error) => error.nativeMessage, 'message', isNotEmpty),
          );

          expect(
            () => TcodTileset.loadBdf(path: file.path),
            throwsA(isA<FileSystemException>()),
          );
          file.writeAsBytesSync(bytes);
          expect(() => TcodTileset.loadBdf(path: file.path), invalidBdf);
          expect(() => TcodTileset.loadBdfFromMemory(bytes: bytes), invalidBdf);
          final truncated = Uint8List.fromList(
            ascii.encode('STARTFONT 2.1\nFONTBOUNDINGBOX 2 2 0 0'),
          );
          expect(
            () => TcodTileset.loadBdfFromMemory(bytes: truncated),
            invalidBdf,
          );
        },
      );
    },
  );
}
