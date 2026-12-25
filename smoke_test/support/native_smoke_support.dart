import 'dart:ffi';
import 'dart:io';

import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';

typedef SmokeHost = ({
  DesktopPlatform platform,
  DesktopArchitecture architecture,
  VendoredPackage vendoredPackage,
  Uri packagedLibraryUri,
  String packagedLibraryPath,
});

typedef SmokeEnvironment = ({
  SmokeHost host,
  Uri tilesetUri,
  String tilesetPath,
});

const nativeSmokeFlag = 'DART_TCOD_NATIVE_SMOKE';
const smokeTilesetRelativePath = 'libtcod/data/fonts/terminal8x8_gs_ro.png';

bool get nativeSmokeEnabled => Platform.environment[nativeSmokeFlag] == '1';

String get nativeSmokeSkipMessage =>
    'Set $nativeSmokeFlag=1 to enable bundled runtime smoke tests.';

SmokeEnvironment resolveSmokeEnvironment() {
  _requireEnvironmentLibraryPathUnset();
  final host = resolveHostVendoredLibrary();
  final tilesetUri = Directory.current.uri.resolve(smokeTilesetRelativePath);
  final tilesetPath = tilesetUri.toFilePath(
    windows: host.platform == DesktopPlatform.windows,
  );
  final tilesetFile = File.fromUri(tilesetUri);
  if (!tilesetFile.existsSync()) {
    throw StateError(
      '$nativeSmokeFlag=1 expected repo-local tileset at $tilesetPath, but the file is missing.',
    );
  }

  return (host: host, tilesetUri: tilesetUri, tilesetPath: tilesetPath);
}

SmokeHost resolveHostVendoredLibrary() {
  final platform = detectHostPlatform();
  if (platform == null) {
    throw StateError(
      '$nativeSmokeFlag=1 requires Linux, macOS, or Windows, but the current host is unsupported.',
    );
  }

  final architecture = detectHostArchitecture();
  if (architecture == null) {
    throw StateError(
      '$nativeSmokeFlag=1 could not map ABI ${Abi.current()} to a supported desktop architecture.',
    );
  }

  final vendoredPackage = vendoredPackageForTarget(
    platform,
    architecture: architecture,
  );
  if (vendoredPackage == null) {
    throw StateError(
      '$nativeSmokeFlag=1 has no vendored runtime for ${platform.displayName} ${architecture.displayName}.',
    );
  }

  final packagedLibraryUri = Directory.current.uri.resolve(
    vendoredPackage.bundledLibraryPath,
  );
  final packagedLibraryPath = packagedLibraryUri.toFilePath(
    windows: platform == DesktopPlatform.windows,
  );
  final packagedLibraryFile = File.fromUri(packagedLibraryUri);
  if (!packagedLibraryFile.existsSync()) {
    throw StateError(
      '$nativeSmokeFlag=1 expected vendored runtime at $packagedLibraryPath, but the file is missing.',
    );
  }

  return (
    platform: platform,
    architecture: architecture,
    vendoredPackage: vendoredPackage,
    packagedLibraryUri: packagedLibraryUri,
    packagedLibraryPath: packagedLibraryPath,
  );
}

DesktopPlatform? detectHostPlatform() {
  if (Platform.isLinux) {
    return DesktopPlatform.linux;
  }
  if (Platform.isMacOS) {
    return DesktopPlatform.macos;
  }
  if (Platform.isWindows) {
    return DesktopPlatform.windows;
  }
  return null;
}

DesktopArchitecture? detectHostArchitecture() {
  return switch (Abi.current()) {
    Abi.linuxX64 || Abi.macosX64 || Abi.windowsX64 => DesktopArchitecture.x64,
    Abi.macosArm64 ||
    Abi.windowsArm64 ||
    Abi.linuxArm64 => DesktopArchitecture.arm64,
    _ => null,
  };
}

void _requireEnvironmentLibraryPathUnset() {
  final environmentOverride = Platform.environment[environmentLibraryPath];
  if (environmentOverride != null && environmentOverride.trim().isNotEmpty) {
    throw StateError(
      'Unset $environmentLibraryPath before running $nativeSmokeFlag=1 smoke tests.',
    );
  }
}

String packagedSdlLibraryPath(SmokeHost host) {
  final fileName = switch (host.platform.name) {
    'linux' => 'libSDL3.so.0',
    'macos' => 'libSDL3.dylib',
    'windows' => 'SDL3.dll',
    final platform => throw UnsupportedError(
      'Unsupported smoke platform: $platform',
    ),
  };
  return host.packagedLibraryUri
      .resolve(fileName)
      .toFilePath(windows: host.platform.name == 'windows');
}
