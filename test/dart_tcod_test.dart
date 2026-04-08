import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:test/test.dart';
import 'dart:ffi';

void main() {
  group('dart_tcod package', () {
    test('can be imported', () {
      expect(TcodLibrary, isNotNull);
    });
  });

  group('RuntimeLoader', () {
    test('explicit path wins over environment and defaults', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => '/env/libtcod.so',
        detectPlatform: () => DesktopPlatform.linux,
        resolveBundledLibrary: (_) => '/bundled/libtcod.so',
      );

      loader.load(libraryPath: '/explicit/libtcod.so');

      expect(openedPaths, equals(<String>['/explicit/libtcod.so']));
    });

    test('environment path wins when explicit path is absent', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (name) =>
            name == environmentLibraryPath ? '/env/libtcod.so' : null,
        detectPlatform: () => DesktopPlatform.linux,
        resolveBundledLibrary: (_) => '/bundled/libtcod.so',
      );

      loader.load();

      expect(openedPaths, equals(<String>['/env/libtcod.so']));
    });

    test('bundled native asset wins when explicit path and env are absent', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          return DynamicLibrary.process();
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.windows,
        resolveBundledLibrary: (_) => r'C:\bundle\libtcod.dll',
      );

      loader.load();

      expect(openedPaths, equals(<String>[r'C:\bundle\libtcod.dll']));
    });

    test('throws a load exception on unsupported platforms', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => DynamicLibrary.process(),
        readEnvironment: (_) => null,
        detectPlatform: () => null,
        resolveBundledLibrary: (_) => null,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.message,
            'message',
            contains('Linux, macOS, and Windows only'),
          ),
        ),
      );
    });

    test('throws a load exception for an invalid explicit path', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => throw ArgumentError('missing library'),
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        resolveBundledLibrary: (_) => null,
      );

      expect(
        () => loader.load(libraryPath: '/missing/libtcod.so'),
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>['/missing/libtcod.so']),
              )
              .having(
                (error) => error.toString(),
                'toString',
                contains('/missing/libtcod.so'),
              ),
        ),
      );
    });

    test('includes attempted Linux default names when default resolution fails', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.linux,
        resolveBundledLibrary: (_) => null,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>()
              .having(
                (error) => error.attemptedSources,
                'attemptedSources',
                equals(<String>[
                  'libtcod.so',
                  'libtcod.so.1',
                  'libtcod.so.2',
                ]),
              )
              .having(
                (error) => error.toString(),
                'toString',
                contains('libtcod.so.2'),
              ),
        ),
      );

      expect(
        openedPaths,
        equals(<String>['libtcod.so', 'libtcod.so.1', 'libtcod.so.2']),
      );
    });

    test('includes attempted macOS default names when default resolution fails', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.macos,
        resolveBundledLibrary: (_) => null,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.attemptedSources,
            'attemptedSources',
            equals(<String>[
              'libtcod.dylib',
              'libtcod.1.dylib',
              'libtcod.2.dylib',
            ]),
          ),
        ),
      );

      expect(
        openedPaths,
        equals(<String>[
          'libtcod.dylib',
          'libtcod.1.dylib',
          'libtcod.2.dylib',
        ]),
      );
    });

    test('includes attempted Windows default names when default resolution fails', () {
      final openedPaths = <String>[];
      final loader = RuntimeLoader(
        openDynamicLibrary: (path) {
          openedPaths.add(path);
          throw StateError('cannot open $path');
        },
        readEnvironment: (_) => null,
        detectPlatform: () => DesktopPlatform.windows,
        resolveBundledLibrary: (_) => null,
      );

      expect(
        loader.load,
        throwsA(
          isA<TcodLoadException>().having(
            (error) => error.attemptedSources,
            'attemptedSources',
            equals(<String>['libtcod.dll', 'tcod.dll']),
          ),
        ),
      );

      expect(
        openedPaths,
        equals(<String>['libtcod.dll', 'tcod.dll']),
      );
    });
  });

  group('BundledAssetResolver', () {
    test('resolves a bundled asset from the current directory first', () {
      final existingPaths = <String>{
        '/workspace/native/linux/libtcod.so',
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(DesktopPlatform.linux),
        '/workspace/native/linux/libtcod.so',
      );
    });

    test('falls back to the executable directory when needed', () {
      final existingPaths = <String>{
        '/sdk/bin/native/macos/libtcod.dylib',
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(DesktopPlatform.macos),
        '/sdk/bin/native/macos/libtcod.dylib',
      );
    });

    test('uses the canonical Windows bundled asset path', () {
      final checkedPaths = <String>[];
      final resolver = BundledAssetResolver(
        currentDirectoryPath: r'C:\workspace',
        executableDirectoryPath: r'C:\dart-sdk\bin',
        fileExists: (path) {
          checkedPaths.add(path);
          return false;
        },
      );

      expect(resolver.resolve(DesktopPlatform.windows), isNull);
      expect(
        checkedPaths,
        equals(<String>[
          r'C:\workspace\native\windows\libtcod.dll',
          r'C:\dart-sdk\bin\native\windows\libtcod.dll',
        ]),
      );
    });
  });
}
