import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:hooks/hooks.dart';

Future<void> main(List<String> args) async {
  await build(args, runBuildHook);
}

Future<void> runBuildHook(BuildInput input, BuildOutputBuilder output) async {
  if (!input.config.buildCodeAssets) {
    return;
  }

  final platform = switch (input.config.code.targetOS) {
    OS.linux => DesktopPlatform.linux,
    OS.macOS => DesktopPlatform.macos,
    OS.windows => DesktopPlatform.windows,
    _ => null,
  };
  if (platform == null) {
    return;
  }

  final architecture = switch (input.config.code.targetArchitecture) {
    Architecture.x64 => DesktopArchitecture.x64,
    Architecture.arm64 => DesktopArchitecture.arm64,
    _ => null,
  };
  final vendoredPackage = vendoredPackageForTarget(
    platform,
    architecture: architecture,
  );
  if (vendoredPackage == null) {
    return;
  }

  final bundledLibraryUri = input.packageRoot.resolve(
    vendoredPackage.bundledLibraryPath,
  );
  if (!File.fromUri(bundledLibraryUri).existsSync()) {
    return;
  }

  output.assets.code.add(
    CodeAsset(
      package: input.packageName,
      name: bundledAssetName,
      linkMode: DynamicLoadingBundled(),
      file: bundledLibraryUri,
    ),
  );
}
