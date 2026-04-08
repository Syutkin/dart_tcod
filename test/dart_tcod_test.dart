import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'dart:ffi';

import 'package:test/test.dart';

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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => '/bundled/libtcod.so',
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => r'C:\bundle\libtcod.dll',
      );

      loader.load();

      expect(openedPaths, equals(<String>[r'C:\bundle\libtcod.dll']));
    });

    test('throws a load exception on unsupported platforms', () {
      final loader = RuntimeLoader(
        openDynamicLibrary: (_) => DynamicLibrary.process(),
        readEnvironment: (_) => null,
        detectPlatform: () => null,
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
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
        detectArchitecture: () => DesktopArchitecture.x64,
        resolveBundledLibrary: (_, _) => null,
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
    test('resolves a vendored bundled asset from the current directory first', () {
      final vendoredPackage = VendoredPackage.linuxX64;
      final expectedPath = '/workspace/${vendoredPackage.bundledLibraryPath}';
      final existingPaths = <String>{
        expectedPath,
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(
          DesktopPlatform.linux,
          architecture: DesktopArchitecture.x64,
        ),
        expectedPath,
      );
    });

    test('falls back to the executable directory when needed', () {
      final vendoredPackage = VendoredPackage.macosX64;
      final expectedPath = '/sdk/bin/${vendoredPackage.bundledLibraryPath}';
      final existingPaths = <String>{
        expectedPath,
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(
          DesktopPlatform.macos,
          architecture: DesktopArchitecture.x64,
        ),
        expectedPath,
      );
    });

    test('uses the canonical Windows vendored asset path', () {
      final vendoredPackage = VendoredPackage.windowsX64;
      final windowsRelativePath = vendoredPackage.bundledLibraryPath.replaceAll(
        '/',
        r'\',
      );
      final checkedPaths = <String>[];
      final resolver = BundledAssetResolver(
        currentDirectoryPath: r'C:\workspace',
        executableDirectoryPath: r'C:\dart-sdk\bin',
        fileExists: (path) {
          checkedPaths.add(path);
          return false;
        },
      );

      expect(
        resolver.resolve(
          DesktopPlatform.windows,
          architecture: DesktopArchitecture.x64,
        ),
        isNull,
      );
      expect(
        checkedPaths,
        equals(<String>[
          'C:\\workspace\\$windowsRelativePath',
          'C:\\dart-sdk\\bin\\$windowsRelativePath',
        ]),
      );
    });

    test('selects the x64 macOS package on Intel', () {
      final vendoredPackage = VendoredPackage.macosX64;
      final expectedPath = '/workspace/${vendoredPackage.bundledLibraryPath}';
      final existingPaths = <String>{
        expectedPath,
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(
          DesktopPlatform.macos,
          architecture: DesktopArchitecture.x64,
        ),
        expectedPath,
      );
    });

    test('selects the arm64 macOS package on Apple Silicon', () {
      final vendoredPackage = VendoredPackage.macosArm64;
      final expectedPath = '/workspace/${vendoredPackage.bundledLibraryPath}';
      final existingPaths = <String>{
        expectedPath,
      };
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: existingPaths.contains,
      );

      expect(
        resolver.resolve(
          DesktopPlatform.macos,
          architecture: DesktopArchitecture.arm64,
        ),
        expectedPath,
      );
    });

    test('does not vend a Linux binary for unsupported desktop architectures', () {
      final resolver = BundledAssetResolver(
        currentDirectoryPath: '/workspace',
        executableDirectoryPath: '/sdk/bin',
        fileExists: (_) => true,
      );

      expect(
        resolver.resolve(
          DesktopPlatform.linux,
          architecture: DesktopArchitecture.arm64,
        ),
        isNull,
      );
    });
  });
}
