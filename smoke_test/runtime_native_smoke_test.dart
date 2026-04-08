import 'dart:ffi';
import 'dart:io';

import 'package:dart_tcod/src/runtime/src/bundled_asset_layout.dart';
import 'package:dart_tcod/src/runtime/src/runtime_loader.dart';
import 'package:dart_tcod/src/runtime/src/runtime_platform.dart';
import 'package:dart_tcod/src/runtime/src/tcod_library.dart'
    as internal_runtime;
import 'package:test/test.dart';

typedef _SmokeHost = ({
  DesktopPlatform platform,
  DesktopArchitecture architecture,
  VendoredPackage vendoredPackage,
  Uri packagedLibraryUri,
  String packagedLibraryPath,
});

/// Enables the opt-in smoke suite for opening vendored `libtcod`.
///
/// These tests live under `smoke_test/` on purpose so ordinary `dart test`
/// runs stay focused on deterministic unit coverage. They depend on a
/// host-compatible native binary under `tcod/` and intentionally exercise real
/// dynamic-library loading.
///
/// Run them explicitly with:
/// `DART_TCOD_NATIVE_SMOKE=1 dart test smoke_test/runtime_native_smoke_test.dart`
///
/// Or include the whole smoke suite with:
/// `DART_TCOD_NATIVE_SMOKE=1 dart test smoke_test`
const _nativeSmokeFlag = 'DART_TCOD_NATIVE_SMOKE';

void main() {
  final nativeSmokeEnabled = Platform.environment[_nativeSmokeFlag] == '1';

  group(
    'native bundled runtime smoke',
    skip: nativeSmokeEnabled
        ? false
        : 'Set $_nativeSmokeFlag=1 to enable bundled runtime smoke tests.',
    () {
      test('explicit packaged path opens', () {
        final host = _resolveHostVendoredLibrary();

        final library = internal_runtime.TcodLibrary.load(
          libraryPath: host.packagedLibraryPath,
        );

        expect(library, isA<internal_runtime.TcodLibrary>());
      });

      test('default loader opens vendored packaged path', () {
        final environmentOverride =
            Platform.environment[environmentLibraryPath];
        if (environmentOverride != null &&
            environmentOverride.trim().isNotEmpty) {
          fail(
            'Unset $environmentLibraryPath before running $_nativeSmokeFlag=1 smoke tests.',
          );
        }

        final host = _resolveHostVendoredLibrary();
        internal_runtime.debugResetDefaultTcodRuntimeForTest();
        final library = internal_runtime.loadDefaultTcodLibrary();

        expect(
          library,
          isA<internal_runtime.TcodLibrary>(),
          reason: host.packagedLibraryPath,
        );
      });
    },
  );
}

_SmokeHost _resolveHostVendoredLibrary() {
  final platform = _detectHostPlatform();
  if (platform == null) {
    throw StateError(
      '$_nativeSmokeFlag=1 requires Linux, macOS, or Windows, but the current host is unsupported.',
    );
  }

  final architecture = _detectHostArchitecture();
  if (architecture == null) {
    throw StateError(
      '$_nativeSmokeFlag=1 could not map ABI ${Abi.current()} to a supported desktop architecture.',
    );
  }

  final vendoredPackage = vendoredPackageForTarget(
    platform,
    architecture: architecture,
  );
  if (vendoredPackage == null) {
    throw StateError(
      '$_nativeSmokeFlag=1 has no vendored runtime for ${platform.displayName} ${architecture.displayName}.',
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
      '$_nativeSmokeFlag=1 expected vendored runtime at $packagedLibraryPath, but the file is missing.',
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

DesktopPlatform? _detectHostPlatform() {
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

DesktopArchitecture? _detectHostArchitecture() {
  return switch (Abi.current()) {
    Abi.linuxX64 || Abi.macosX64 || Abi.windowsX64 => DesktopArchitecture.x64,
    Abi.macosArm64 ||
    Abi.windowsArm64 ||
    Abi.linuxArm64 => DesktopArchitecture.arm64,
    _ => null,
  };
}
