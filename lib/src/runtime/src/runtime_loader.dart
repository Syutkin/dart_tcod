import 'dart:ffi';
import 'dart:io';

import 'bundled_asset_layout.dart';
import 'runtime_platform.dart';
import 'tcod_exception.dart';

typedef DynamicLibraryOpener = DynamicLibrary Function(String path);
typedef EnvironmentReader = String? Function(String name);
typedef PlatformResolver = DesktopPlatform? Function();
typedef ArchitectureResolver = DesktopArchitecture? Function();
typedef BundledLibraryResolver =
    String? Function(DesktopPlatform platform, DesktopArchitecture? architecture);

const String environmentLibraryPath = 'DART_TCOD_LIB_PATH';

const Map<DesktopPlatform, List<String>> _defaultLibraryNames =
    <DesktopPlatform, List<String>>{
      DesktopPlatform.linux: <String>[
        'libtcod.so',
        'libtcod.so.1',
        'libtcod.so.2',
      ],
      DesktopPlatform.macos: <String>[
        'libtcod.dylib',
        'libtcod.1.dylib',
        'libtcod.2.dylib',
      ],
      DesktopPlatform.windows: <String>[
        'libtcod.dll',
        'tcod.dll',
      ],
    };

final class RuntimeLoader {
  RuntimeLoader({
    required DynamicLibraryOpener openDynamicLibrary,
    required EnvironmentReader readEnvironment,
    required PlatformResolver detectPlatform,
    required ArchitectureResolver detectArchitecture,
    required BundledLibraryResolver resolveBundledLibrary,
  })  : _openDynamicLibrary = openDynamicLibrary,
        _readEnvironment = readEnvironment,
        _detectPlatform = detectPlatform,
        _detectArchitecture = detectArchitecture,
        _resolveBundledLibrary = resolveBundledLibrary;

  factory RuntimeLoader.system() {
    return RuntimeLoader(
      openDynamicLibrary: DynamicLibrary.open,
      readEnvironment: (name) => Platform.environment[name],
      detectPlatform: () {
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
      },
      detectArchitecture: () => switch (Abi.current()) {
        Abi.linuxX64 || Abi.macosX64 || Abi.windowsX64 => DesktopArchitecture.x64,
        Abi.macosArm64 || Abi.windowsArm64 || Abi.linuxArm64 =>
          DesktopArchitecture.arm64,
        _ => null,
      },
      resolveBundledLibrary: (platform, architecture) =>
          BundledAssetResolver.system().resolve(
            platform,
            architecture: architecture,
          ),
    );
  }

  final DynamicLibraryOpener _openDynamicLibrary;
  final EnvironmentReader _readEnvironment;
  final PlatformResolver _detectPlatform;
  final ArchitectureResolver _detectArchitecture;
  final BundledLibraryResolver _resolveBundledLibrary;

  DynamicLibrary load({String? libraryPath}) {
    final platform = _detectPlatform();
    if (platform == null) {
      throw const TcodLoadException(
        'dart_tcod currently supports libtcod loading on Linux, macOS, and Windows only.',
      );
    }
    final architecture = _detectArchitecture();

    final explicitPath = _normalizePath(libraryPath);
    if (explicitPath != null) {
      return _openSingle(explicitPath, attemptedSources: <String>[explicitPath]);
    }

    final environmentPath = _normalizePath(
      _readEnvironment(environmentLibraryPath),
    );
    if (environmentPath != null) {
      return _openSingle(
        environmentPath,
        attemptedSources: <String>[
          '$environmentLibraryPath=$environmentPath',
        ],
      );
    }

    final bundledLibraryPath = _normalizePath(
      _resolveBundledLibrary(platform, architecture),
    );
    if (bundledLibraryPath != null) {
      return _openSingle(
        bundledLibraryPath,
        attemptedSources: <String>['bundled:$bundledLibraryPath'],
      );
    }

    return _openFirstAvailable(
      _defaultLibraryNames[platform]!,
      platform: platform,
    );
  }

  DynamicLibrary _openSingle(
    String candidate, {
    required List<String> attemptedSources,
  }) {
    try {
      return _openDynamicLibrary(candidate);
    } on Object catch (error) {
      throw TcodLoadException(
        'Failed to load libtcod.',
        attemptedSources: attemptedSources,
        cause: error,
      );
    }
  }

  DynamicLibrary _openFirstAvailable(
    List<String> candidates, {
    required DesktopPlatform platform,
  }) {
    final attemptedSources = <String>[];
    Object? lastError;

    for (final candidate in candidates) {
      attemptedSources.add(candidate);
      try {
        return _openDynamicLibrary(candidate);
      } on Object catch (error) {
        lastError = error;
      }
    }

    throw TcodLoadException(
      'Failed to load libtcod from default ${platform.displayName} library names.',
      attemptedSources: attemptedSources,
      cause: lastError,
    );
  }

  String? _normalizePath(String? value) {
    if (value == null) {
      return null;
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
