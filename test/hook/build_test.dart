import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:hooks/hooks.dart';
import 'package:test/test.dart';

import '../../hook/build.dart' as hook;

void main() {
  group('build hook', () {
    test('emits the host vendored package as a bundled code asset', () async {
      final target = _hostTarget();
      if (target == null) {
        markTestSkipped('No vendored libtcod runtime for this host.');
        return;
      }
      final packageRoot = Directory.current;
      final input = await _buildInput(
        packageRoot: packageRoot,
        targetArchitecture: target.architecture,
        targetOS: target.os,
      );
      final output = BuildOutputBuilder();

      await hook.runBuildHook(input, output);

      final assets = output.build().assets.code;
      expect(assets, hasLength(1));

      final asset = assets.single;
      final file = asset.file;
      final normalizedFilePath = file!
          .toFilePath(windows: target.os == OS.windows)
          .replaceAll(r'\', '/');

      expect(asset.id, 'package:dart_tcod/libtcod');
      expect(asset.linkMode, isA<DynamicLoadingBundled>());
      expect(file, isNotNull);
      expect(file.isAbsolute, isTrue);

      final expectedFile = packageRoot.uri.resolve(
        target.vendoredPackage.bundledLibraryPath,
      );
      expect(file, expectedFile);
      expect(
        normalizedFilePath,
        endsWith(target.vendoredPackage.bundledLibraryPath),
      );
      expect(
        file.toString(),
        startsWith(
          packageRoot.uri
              .resolve(target.vendoredPackage.packageRootRelativePath)
              .toString(),
        ),
      );
    });

    test(
      'does not emit a bundled code asset for unsupported targets',
      () async {
        final packageRoot = await Directory.systemTemp.createTemp(
          'dart_tcod_unsupported_vendored_',
        );
        addTearDown(() => packageRoot.delete(recursive: true));
        final input = await _buildInput(
          packageRoot: packageRoot,
          targetArchitecture: Architecture.arm64,
          targetOS: OS.linux,
        );
        final output = BuildOutputBuilder();

        await hook.runBuildHook(input, output);

        expect(output.build().assets.code, isEmpty);
      },
    );

    test(
      'fails for a supported target when the vendored binary is missing',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'dart_tcod_missing_vendored_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        final input = await _buildInput(
          packageRoot: tempDir,
          targetArchitecture: Architecture.x64,
          targetOS: OS.linux,
        );
        final output = BuildOutputBuilder();

        expect(
          () => hook.runBuildHook(input, output),
          throwsA(
            isA<BuildError>()
                .having(
                  (error) => error.message,
                  'message',
                  contains('Linux x64'),
                )
                .having(
                  (error) => error.message,
                  'message',
                  contains(VendoredPackage.linuxX64.bundledLibraryPath),
                )
                .having(
                  (error) => error.message,
                  'message',
                  contains('release-blocking packaging error'),
                ),
          ),
        );
      },
    );
  });
}

Future<BuildInput> _buildInput({
  required Directory packageRoot,
  required Architecture targetArchitecture,
  required OS targetOS,
}) async {
  final outputDirectory = await Directory.systemTemp.createTemp(
    'dart_tcod_hook_output_',
  );
  addTearDown(() => outputDirectory.delete(recursive: true));
  final outputDirectoryShared = outputDirectory.uri.resolve('output_shared/');
  await Directory.fromUri(outputDirectoryShared).create(recursive: true);
  final outputFile = outputDirectory.uri.resolve('output.json');

  final inputBuilder = BuildInputBuilder()
    ..setupShared(
      packageRoot: packageRoot.uri,
      packageName: 'dart_tcod',
      outputDirectoryShared: outputDirectoryShared,
      outputFile: outputFile,
    )
    ..setupBuildInput()
    ..config.setupBuild(linkingEnabled: false)
    ..addExtension(
      CodeAssetExtension(
        targetArchitecture: targetArchitecture,
        targetOS: targetOS,
        linkModePreference: LinkModePreference.dynamic,
      ),
    );

  return inputBuilder.build();
}

({VendoredPackage vendoredPackage, Architecture architecture, OS os})?
_hostTarget() {
  return switch (Abi.current()) {
    Abi.linuxX64 => (
      vendoredPackage: VendoredPackage.linuxX64,
      architecture: Architecture.x64,
      os: OS.linux,
    ),
    Abi.macosX64 => (
      vendoredPackage: VendoredPackage.macosX64,
      architecture: Architecture.x64,
      os: OS.macOS,
    ),
    Abi.macosArm64 => (
      vendoredPackage: VendoredPackage.macosArm64,
      architecture: Architecture.arm64,
      os: OS.macOS,
    ),
    Abi.windowsX64 => (
      vendoredPackage: VendoredPackage.windowsX64,
      architecture: Architecture.x64,
      os: OS.windows,
    ),
    _ => null,
  };
}
