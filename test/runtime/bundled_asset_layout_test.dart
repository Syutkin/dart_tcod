import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:test/test.dart';

void main() {
  group('BundledAssetResolver', () {
    test(
      'resolves a vendored bundled asset from the current directory first',
      () {
        final vendoredPackage = VendoredPackage.linuxX64;
        final expectedPath = '/workspace/${vendoredPackage.bundledLibraryPath}';
        final existingPaths = <String>{expectedPath};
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
      },
    );

    test('falls back to the executable directory when needed', () {
      final vendoredPackage = VendoredPackage.macosX64;
      final expectedPath = '/sdk/bin/${vendoredPackage.bundledLibraryPath}';
      final existingPaths = <String>{expectedPath};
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
      final existingPaths = <String>{expectedPath};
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
      final existingPaths = <String>{expectedPath};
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

    test(
      'does not vend a Linux binary for unsupported desktop architectures',
      () {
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
      },
    );
  });
}
