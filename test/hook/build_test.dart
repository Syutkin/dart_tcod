import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:hooks/hooks.dart';
import 'package:test/test.dart';

import '../../hook/build.dart' as hook;

void main() {
  group('build hook', () {
    final packageRoot = Directory.current.uri;
    final supportedTargets =
        <({VendoredPackage vendoredPackage, Architecture architecture, OS os})>[
          (
            vendoredPackage: VendoredPackage.linuxX64,
            architecture: Architecture.x64,
            os: OS.linux,
          ),
          (
            vendoredPackage: VendoredPackage.macosX64,
            architecture: Architecture.x64,
            os: OS.macOS,
          ),
          (
            vendoredPackage: VendoredPackage.macosArm64,
            architecture: Architecture.arm64,
            os: OS.macOS,
          ),
          (
            vendoredPackage: VendoredPackage.windowsX64,
            architecture: Architecture.x64,
            os: OS.windows,
          ),
        ];

    for (final target in supportedTargets) {
      test(
        'emits ${target.vendoredPackage.name} as a bundled code asset',
        () async {
          await testCodeBuildHook(
            mainMethod: hook.main,
            targetArchitecture: target.architecture,
            targetOS: target.os,
            check: (_, output) {
              expect(output.assets.code, hasLength(1));

              final asset = output.assets.code.single;
              final file = asset.file;
              final normalizedFilePath = file!
                  .toFilePath(windows: target.os == OS.windows)
                  .replaceAll(r'\', '/');

              expect(asset.id, 'package:dart_tcod/libtcod');
              expect(asset.linkMode, isA<DynamicLoadingBundled>());
              expect(file, isNotNull);
              expect(file.isAbsolute, isTrue);

              final expectedFile = packageRoot.resolve(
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
                  packageRoot
                      .resolve(target.vendoredPackage.packageRootRelativePath)
                      .toString(),
                ),
              );
            },
          );
        },
      );
    }

    test(
      'does not emit a bundled code asset for unsupported targets',
      () async {
        await testCodeBuildHook(
          mainMethod: hook.main,
          targetArchitecture: Architecture.arm64,
          targetOS: OS.linux,
          check: (_, output) {
            expect(output.assets.code, isEmpty);
          },
        );
      },
    );

    test(
      'fails for a supported target when the vendored binary is missing',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'dart_tcod_missing_vendored_',
        );
        addTearDown(() => tempDir.delete(recursive: true));

        final outputDirectoryShared = tempDir.uri.resolve('output_shared/');
        await Directory.fromUri(outputDirectoryShared).create(recursive: true);
        final outputFile = tempDir.uri.resolve('output.json');

        final inputBuilder = BuildInputBuilder()
          ..setupShared(
            packageRoot: tempDir.uri,
            packageName: 'dart_tcod',
            outputDirectoryShared: outputDirectoryShared,
            outputFile: outputFile,
          )
          ..setupBuildInput()
          ..config.setupBuild(linkingEnabled: false)
          ..addExtension(
            CodeAssetExtension(
              targetArchitecture: Architecture.x64,
              targetOS: OS.linux,
              linkModePreference: LinkModePreference.dynamic,
            ),
          );
        final input = inputBuilder.build();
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
