import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/tileset/src/fallback_font.dart';
import 'package:dart_tcod/src/tileset/src/platform/fallback_font_linux.dart'
    as linux;
import 'package:dart_tcod/src/tileset/src/platform/fallback_font_macos.dart'
    as macos;
import 'package:dart_tcod/src/tileset/src/platform/fallback_font_windows.dart'
    as windows;
import 'package:test/test.dart';

void main() {
  test(
    'loadTrueType rejects directories and empty files before native loading',
    () {
      final directory = Directory.systemTemp.createTempSync('dart-tcod-font-');
      addTearDown(() => directory.deleteSync(recursive: true));
      final empty = File('${directory.path}/empty.ttf')..createSync();
      for (final path in [directory.path, empty.path]) {
        expect(
          () => TcodTileset.loadTrueType(
            path: path,
            tileWidth: 12,
            tileHeight: 18,
          ),
          throwsA(
            isA<FileSystemException>().having((e) => e.path, 'path', path),
          ),
        );
      }
    },
  );

  test('explicit paths bypass font matching', () {
    for (final path in [
      'data/My Font.ttf',
      '/fonts/Mono.ttf',
      r'C:\Fonts\Mono.ttf',
    ]) {
      expect(
        fallbackFontPaths(
          path: path,
          family: "Mono",
          lookup: (_) => fail('Unexpected font lookup'),
        ).first,
        path,
      );
    }
  });

  test('normalizes family names before platform lookup', () {
    String resolve(String? family) => fallbackFontPaths(
      family: family,
      lookup: (name) => name ?? 'default',
    ).first;
    expect(resolve(null), 'default');
    expect(resolve(' Monospace '), 'default');
    expect(resolve('  My Family '), 'My Family');
  });

  test('tries file, family and default once each in order', () {
    final paths = fallbackFontPaths(
      path: 'a.ttf',
      family: 'Mono',
      lookup: (name) => name == null ? 'c.ttf' : 'b.ttf',
    );
    expect(paths, ['a.ttf', 'b.ttf', 'c.ttf']);
    expect(
      fallbackFontPaths(path: 'a.ttf', family: 'Mono', lookup: (_) => 'a.ttf'),
      ['a.ttf'],
    );
  });

  test('missing family falls through to default or no font', () {
    expect(
      fallbackFontPaths(
        family: 'Missing',
        lookup: (name) => name == null ? 'default.ttf' : null,
      ),
      ['default.ttf'],
    );
    expect(fallbackFontPaths(family: 'Missing', lookup: (_) => null), isEmpty);
    expect(
      fallbackFontPaths(
        family: 'Missing',
        lookup: (name) {
          if (name != null) throw const TcodException('Lookup failed');
          return 'default.ttf';
        },
      ),
      ['default.ttf'],
    );
  });

  test('Linux ignores unrelated substitutions for missing families', () {
    expect(
      linux.resolve(
        'Unknown',
        run: (_, _) => ProcessResult(1, 0, 'Unrelated\n/font.ttf', ''),
      ),
      isNull,
    );
  });

  test('Linux asks Fontconfig for the default monospace font', () {
    final path = linux.resolve(
      null,
      run: (executable, args) {
        expect(executable, 'fc-match');
        expect(args, [r'--format=%{family}\n%{file}', '--', 'monospace']);
        return ProcessResult(1, 0, 'Mono\n/fonts/My Font.ttf\n', '');
      },
    );
    expect(path, '/fonts/My Font.ttf');
  });

  test('macOS uses Core Text only for named families', () {
    const fallback = '/System/Library/Fonts/SFNSMono.ttf';
    final names = <String>[];
    String? resolve(String? family) => macos.resolve(
      family,
      lookupFamily: (name) {
        names.add(name);
        return name == 'My Family' ? 'custom/font.ttf' : null;
      },
    );
    expect(resolve(null), fallback);
    expect(resolve('My Family'), 'custom/font.ttf');
    expect(resolve('Unknown'), isNull);
    expect(names, ['My Family', 'Unknown']);
  });

  test('Windows skips the registry for the default font', () {
    expect(
      windows.resolve(
        null,
        systemRoot: r'D:\Windows',
        readValue: (_, _) => fail('Unexpected registry lookup'),
      ),
      r'D:\Windows\Fonts\LUCON.TTF',
    );
  });

  test(
    'Windows checks user fonts before system fonts and keeps Unicode paths',
    () {
      const user = -2147483647;
      const system = -2147483646;
      final values = <(int, String), String>{
        (user, 'Sample Regular (TrueType)'): r'D:\Мои шрифты\Sample.ttf',
        (system, 'Sample (TrueType)'): 'sample.ttf',
      };
      String? lookup() => windows.resolve(
        'Sample',
        systemRoot: r'D:\Windows',
        localAppData: r'C:\Local',
        readValue: (key, name) => values[(key, name)],
      );
      expect(lookup(), r'D:\Мои шрифты\Sample.ttf');
      values[(user, 'Sample Regular (TrueType)')] = 'local.ttf';
      expect(lookup(), r'C:\Local\Microsoft\Windows\Fonts\local.ttf');
      values.remove((user, 'Sample Regular (TrueType)'));
      expect(lookup(), r'D:\Windows\Fonts\sample.ttf');
      values.clear();
      expect(lookup(), isNull);
    },
  );

  test('passes a family as a single literal Fontconfig name', () {
    final path = linux.resolve(
      'My-Font:Bold One',
      run: (executable, args) {
        expect(executable, 'fc-match');
        expect(args, [
          r'--format=%{family}\n%{file}',
          '--',
          r'My\-Font\:Bold One',
        ]);
        return ProcessResult(1, 0, 'Other,My-Font:Bold One\n/tmp/font.ttf', '');
      },
    );
    expect(path, '/tmp/font.ttf');
  });

  test('rejects invalid requests before consulting the system', () {
    for (final value in ['', '   ', 'a\x00b']) {
      expect(
        () => TcodTileset.loadFallbackFont(
          tileWidth: 8,
          tileHeight: 16,
          family: value,
        ),
        throwsArgumentError,
      );
      expect(
        () => TcodTileset.loadFallbackFont(
          tileWidth: 8,
          tileHeight: 16,
          path: value,
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => TcodTileset.loadFallbackFont(tileWidth: 0, tileHeight: 16),
      throwsRangeError,
    );
    expect(
      () => TcodTileset.loadFallbackFont(tileWidth: 8, tileHeight: -1),
      throwsRangeError,
    );
  });

  test(
    'returns null for missing fc-match, failed lookups, and empty results',
    () {
      for (final result in [
        null,
        ProcessResult(1, 1, 'partial output', 'font lookup failed'),
        ProcessResult(1, 0, '\n', ''),
      ]) {
        expect(
          linux.resolve(
            null,
            run: (_, _) =>
                result ?? (throw const ProcessException('fc-match', [])),
          ),
          isNull,
        );
      }
    },
  );
}
