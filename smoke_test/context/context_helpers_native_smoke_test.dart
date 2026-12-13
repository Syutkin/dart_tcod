import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/context/src/tcod_context.dart'
    as internal_context;
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _tilesetColumns = 16;
const _tilesetRows = 16;
const _consoleColumns = 4;
const _consoleRows = 4;
const _windowTitle = 'dart_tcod context helpers smoke';

void main() {
  group(
    'native context helpers smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

      test('queries renderer helpers and saves a screenshot', () {
        final environment = resolveSmokeEnvironment();
        _configureNativeRuntime(environment);

        TcodTileset? tileset;
        TcodConsole? console;
        TcodContext? context;
        Directory? tempDirectory;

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

          console.print(
            0,
            0,
            'ctx',
            foreground: const TcodColor(r: 255, g: 255, b: 255),
          );
          context.present(console);

          expect(context.rendererType, TcodRendererType.sdl);
          final renderer = context.sdlRenderer!;
          final nativeContext = internal_context.nativeContextHandleForContext(
            context,
            operation: 'check smoke SDL renderer',
          );
          final nativeRenderer = internal_runtime
              .tcodDefaultBindings()
              .TCOD_context_get_sdl_renderer(nativeContext);
          expect(nativeRenderer, isNot(ffi.nullptr));
          expect(renderer.address, nativeRenderer.address);
          final fractionalTile = context.screenPixelToTileDouble(16, 24);
          expect(fractionalTile.x, closeTo(2, 0.0001));
          expect(fractionalTile.y, closeTo(3, 0.0001));
          expect(context.screenPixelToTileInt(16, 24), (x: 2, y: 3));

          context.changeTileset(tileset);
          context.present(console);

          tempDirectory = Directory.systemTemp.createTempSync(
            'dart_tcod_context_helpers_',
          );
          final screenshotFile = File.fromUri(
            tempDirectory.uri.resolve('context_helpers.png'),
          );
          context.saveScreenshot(screenshotFile.path);

          expect(screenshotFile.existsSync(), isTrue);
          expect(screenshotFile.lengthSync(), greaterThan(0));
          context.dispose();
          expect(() => renderer.address, throwsA(isA<TcodDisposedException>()));
        } finally {
          tempDirectory?.deleteSync(recursive: true);
          context?.dispose();
          console?.dispose();
          tileset?.dispose();
        }
      });
    },
  );
}

void _configureNativeRuntime(SmokeEnvironment environment) {
  ffi.DynamicLibrary.open(environment.host.packagedLibraryPath);
  internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
    () => internal_runtime.TcodLibrary.load(
      libraryPath: environment.host.packagedLibraryPath,
    ),
  );
}
