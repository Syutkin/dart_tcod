import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _tilesetColumns = 16;
const _tilesetRows = 16;
const _consoleColumns = 4;
const _consoleRows = 4;
const _windowTitle = 'dart_tcod smoke';

void main() {
  group(
    'native wrapper smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('setTile allocates and replaces glyphs independently', () {
        internal_runtime.debugResetDefaultTcodRuntimeForTest();
        final tileset = TcodTileset.create(tileWidth: 1, tileHeight: 1);
        addTearDown(tileset.dispose);
        const first = [TcodRgbaColor(r: 1, g: 2, b: 3)];
        const second = [TcodRgbaColor(r: 4, g: 5, b: 6)];
        tileset.setTile(65, first);
        tileset.setTile(66, first);
        expect(tileset.getTile(65), first);
        tileset.setTile(65, second);
        expect(tileset.getTile(65), second);
        expect(tileset.getTile(66), first);
      });

      test('creates and disposes tileset console and context', () {
        final environment = resolveSmokeEnvironment();
        internal_runtime.debugResetDefaultTcodRuntimeForTest();

        TcodTileset? tileset;
        TcodConsole? console;
        TcodContext? context;

        try {
          tileset = TcodTileset.loadTilesheet(
            path: environment.tilesetPath,
            columns: _tilesetColumns,
            rows: _tilesetRows,
            charmap: TcodTilesetCharmap.cp437,
          );
          console = TcodConsole.create(
            width: _consoleColumns,
            height: _consoleRows,
          );
          context = TcodContext.create(
            options: TcodContextOptions(
              columns: _consoleColumns,
              rows: _consoleRows,
              windowTitle: _windowTitle,
              renderer: TcodRendererType.sdl,
            ),
            tileset: tileset,
          );

          expect(tileset, isA<TcodTileset>());
          expect(console, isA<TcodConsole>());
          expect(context, isA<TcodContext>());
        } finally {
          console?.dispose();
          context?.dispose();
          tileset?.dispose();
        }
      });
    },
  );
}
