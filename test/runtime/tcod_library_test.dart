import 'dart:ffi';
import 'dart:io';

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

void main() {
  group('default runtime', () {
    tearDown(internal_runtime.debugResetDefaultTcodRuntimeForTest);

    test('loads the default runtime lazily once per process', () {
      var loadCalls = 0;
      internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(() {
        loadCalls++;
        return internal_runtime.createTcodLibraryForTest(
          DynamicLibrary.process(),
        );
      });

      expect(loadCalls, 0);

      final first = internal_runtime.loadDefaultTcodLibrary();
      final second = internal_runtime.loadDefaultTcodLibrary();

      expect(loadCalls, 1);
      expect(identical(first, second), isTrue);
    });

    test('public configure sets the default runtime path lazily', () {
      String? capturedLibraryPath;
      var loadCalls = 0;
      internal_runtime.debugSetTcodLibraryPathLoaderForTest(({
        String? libraryPath,
        String? sdlLibraryPath,
      }) {
        loadCalls++;
        capturedLibraryPath = libraryPath;
        return internal_runtime.createTcodLibraryForTest(
          DynamicLibrary.process(),
        );
      });

      TcodRuntime.configure(libraryPath: '/configured/libtcod.so');

      expect(loadCalls, 0);

      final first = internal_runtime.loadDefaultTcodLibrary();
      final second = internal_runtime.loadDefaultTcodLibrary();

      expect(loadCalls, 1);
      expect(capturedLibraryPath, '/configured/libtcod.so');
      expect(identical(first, second), isTrue);
    });

    test('public configure sets the default SDL runtime path lazily', () {
      String? capturedSdlLibraryPath;
      internal_runtime.debugSetTcodLibraryPathLoaderForTest(({
        String? libraryPath,
        String? sdlLibraryPath,
      }) {
        capturedSdlLibraryPath = sdlLibraryPath;
        return internal_runtime.createTcodLibraryForTest(
          DynamicLibrary.process(),
        );
      });

      TcodRuntime.configure(sdlLibraryPath: '/configured/libSDL3.so.0');

      internal_runtime.loadDefaultTcodLibrary();

      expect(capturedSdlLibraryPath, '/configured/libSDL3.so.0');
    });

    test(
      'public configure resolves relative paths from executable directory',
      () {
        String? capturedLibraryPath;
        internal_runtime.debugSetTcodExecutablePathResolverForTest(
          _testExecutablePath,
        );
        internal_runtime.debugSetTcodLibraryPathLoaderForTest(({
          String? libraryPath,
          String? sdlLibraryPath,
        }) {
          capturedLibraryPath = libraryPath;
          return internal_runtime.createTcodLibraryForTest(
            DynamicLibrary.process(),
          );
        });

        TcodRuntime.configure(
          libraryPath: 'native/libtcod.so',
          resolveRelativeToExecutable: true,
        );

        internal_runtime.loadDefaultTcodLibrary();

        expect(capturedLibraryPath, _executableRelativePath('libtcod.so'));
      },
    );

    test(
      'public configure resolves relative SDL paths from executable directory',
      () {
        String? capturedSdlLibraryPath;
        internal_runtime.debugSetTcodExecutablePathResolverForTest(
          _testExecutablePath,
        );
        internal_runtime.debugSetTcodLibraryPathLoaderForTest(({
          String? libraryPath,
          String? sdlLibraryPath,
        }) {
          capturedSdlLibraryPath = sdlLibraryPath;
          return internal_runtime.createTcodLibraryForTest(
            DynamicLibrary.process(),
          );
        });

        TcodRuntime.configure(
          sdlLibraryPath: 'native/libSDL3.so.0',
          resolveRelativeToExecutable: true,
        );

        internal_runtime.loadDefaultTcodLibrary();

        expect(capturedSdlLibraryPath, _executableRelativePath('libSDL3.so.0'));
      },
    );

    test(
      'public configure leaves absolute paths unchanged with executable resolution',
      () {
        String? capturedLibraryPath;
        internal_runtime.debugSetTcodExecutablePathResolverForTest(
          _testExecutablePath,
        );
        internal_runtime.debugSetTcodLibraryPathLoaderForTest(({
          String? libraryPath,
          String? sdlLibraryPath,
        }) {
          capturedLibraryPath = libraryPath;
          return internal_runtime.createTcodLibraryForTest(
            DynamicLibrary.process(),
          );
        });

        final absoluteLibraryPath = Platform.isWindows
            ? r'C:\absolute\libtcod.dll'
            : '/absolute/libtcod.so';

        TcodRuntime.configure(
          libraryPath: absoluteLibraryPath,
          resolveRelativeToExecutable: true,
        );

        internal_runtime.loadDefaultTcodLibrary();

        expect(capturedLibraryPath, absoluteLibraryPath);
      },
    );

    test('public configure rejects blank library paths', () {
      expect(
        () => TcodRuntime.configure(libraryPath: '   '),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'libraryPath')
              .having((error) => error.invalidValue, 'value', '   '),
        ),
      );
    });

    test('public configure rejects blank SDL library paths', () {
      expect(
        () => TcodRuntime.configure(sdlLibraryPath: '   '),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'sdlLibraryPath')
              .having((error) => error.invalidValue, 'value', '   '),
        ),
      );
    });

    test('public configure rejects calls after default runtime loading', () {
      internal_runtime.debugSetDefaultTcodLibraryLoaderForTest(
        () =>
            internal_runtime.createTcodLibraryForTest(DynamicLibrary.process()),
      );

      internal_runtime.loadDefaultTcodLibrary();

      expect(
        () => TcodRuntime.configure(libraryPath: '/too-late/libtcod.so'),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('already been loaded'),
          ),
        ),
      );
    });

    test('wraps missing symbol lookup with loaded source diagnostics', () {
      final library = internal_runtime.createTcodLibraryForTestWithSource(
        DynamicLibrary.process(),
        source: '/bundled/libtcod.so',
        sourceDescription: 'bundled asset: /bundled/libtcod.so',
      );

      expect(
        () => internal_runtime.debugLookupMissingTcodSymbolForTest(library),
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.message,
                'message',
                allOf(
                  contains('dart_tcod_missing_symbol_for_test'),
                  contains('bundled asset: /bundled/libtcod.so'),
                ),
              )
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>['/bundled/libtcod.so']),
              )
              .having(
                (error) => error.attemptedSourceDescriptions,
                'attemptedSourceDescriptions',
                equals(<String>['bundled asset: /bundled/libtcod.so']),
              ),
        ),
      );
    });
  });
}

String _testExecutablePath() =>
    Platform.isWindows ? r'C:\app\bin\game.exe' : '/app/bin/game';

String _executableRelativePath(String libraryName) => Platform.isWindows
    ? 'C:\\app\\bin\\native\\$libraryName'
    : '/app/bin/native/$libraryName';
