import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

void main() {
  test('fallback and explicit font paths produce the same glyph', () {
    final font = TcodTileset.loadFallbackFont(tileWidth: 12, tileHeight: 18);
    addTearDown(font.dispose);
    if (font.path == null) {
      expect((font.tileWidth, font.tileHeight), (12, 18));
      expect(font.getTile(65), isNull);
      final pixels = List.filled(12 * 18, const TcodColor(r: 255, g: 0, b: 0));
      font.setTile(65, pixels);
      expect(font.getTile(65), pixels);
      return;
    }
    final glyph = font.getTile(65)!;
    expect(glyph.any((pixel) => pixel.a > 0), isTrue);
    expect((font.tileWidth, font.tileHeight), (12, 18));
    final directory = Directory.systemTemp.createTempSync('dart-tcod-font-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final copy = File(font.path!).copySync('${directory.path}/My Font.ttf');
    final fromPath = TcodTileset.loadFallbackFont(
      path: copy.path,
      family: 'Unknown',
      tileWidth: 12,
      tileHeight: 18,
    );
    addTearDown(fromPath.dispose);
    expect(fromPath.path, copy.path);
    expect(fromPath.getTile(65), glyph);

    final empty = File('${directory.path}/empty.ttf')..createSync();
    for (final path in [directory.path, empty.path]) {
      final fromDefault = TcodTileset.loadFallbackFont(
        path: path,
        family: 'Missing-Family-For-Dart-Tcod-Test',
        tileWidth: 12,
        tileHeight: 18,
      );
      addTearDown(fromDefault.dispose);
      expect(fromDefault.path, font.path);
    }
  }, skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage);

  test('loads a named family with the platform font service', () {
    final family = switch (Platform.operatingSystem) {
      'windows' => 'Consolas',
      'macos' => 'Monaco',
      'linux' => 'DejaVu Sans Mono',
      _ => throw UnsupportedError(Platform.operatingSystem),
    };
    final font = TcodTileset.loadFallbackFont(
      path: 'missing-font-for-test.ttf',
      family: family,
      tileWidth: 12,
      tileHeight: 18,
    );
    addTearDown(font.dispose);
    final file = File(font.path!);
    expect(file.existsSync(), isTrue);
    if (Platform.isLinux) {
      final expected = Process.runSync('fc-match', [
        '--format=%{file}',
        family,
      ]);
      expect(expected.exitCode, 0);
      expect(file.path, expected.stdout);
    } else {
      final filename = file.uri.pathSegments.last.toLowerCase();
      expect(filename, Platform.isWindows ? 'consola.ttf' : 'monaco.ttf');
    }
    expect(font.getTile(65)!.any((pixel) => pixel.a > 0), isTrue);
  }, skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage);
}
