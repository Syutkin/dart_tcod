import 'dart:ffi';
import 'dart:io';

import 'bundled_asset_layout.dart';
import 'runtime_platform.dart';
import 'tcod_exception.dart';

typedef DynamicLibraryOpener = DynamicLibrary Function(String path);
typedef EnvironmentReader = String? Function(String name);
typedef PlatformResolver = DesktopPlatform? Function();
typedef ArchitectureResolver = DesktopArchitecture? Function();
typedef CurrentDirectoryResolver = String Function();
typedef ExecutablePathResolver = String Function();
typedef BundledLibraryResolver =
    String? Function(
      DesktopPlatform platform,
      DesktopArchitecture? architecture,
    );

const String environmentLibraryPath = 'DART_TCOD_LIB_PATH';

const Map<DesktopPlatform, List<String>> _defaultLibraryNames =
    <DesktopPlatform, List<String>>{
      DesktopPlatform.linux: <String>[
        'libtcod.so',
        'libtcod.so.1',
        'libtcod.so.2',
        vendoredUnixLibraryName,
      ],
      DesktopPlatform.macos: <String>[
        'libtcod.dylib',
        'libtcod.1.dylib',
        'libtcod.2.dylib',
        vendoredMacosLibraryName,
      ],
      DesktopPlatform.windows: <String>['libtcod.dll', 'tcod.dll'],
    };

final class RuntimeLoader {
  RuntimeLoader({
    required DynamicLibraryOpener openDynamicLibrary,
    required EnvironmentReader readEnvironment,
    required PlatformResolver detectPlatform,
    required ArchitectureResolver detectArchitecture,
    required BundledLibraryResolver resolveBundledLibrary,
    CurrentDirectoryResolver? resolveCurrentDirectory,
    ExecutablePathResolver? resolveExecutablePath,
  }) : _openDynamicLibrary = openDynamicLibrary,
       _readEnvironment = readEnvironment,
       _detectPlatform = detectPlatform,
       _detectArchitecture = detectArchitecture,
       _resolveBundledLibrary = resolveBundledLibrary,
       _resolveCurrentDirectory =
           resolveCurrentDirectory ?? _systemCurrentDirectoryPath,
       _resolveExecutablePath =
           resolveExecutablePath ?? _systemResolvedExecutablePath;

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
        Abi.linuxX64 ||
        Abi.macosX64 ||
        Abi.windowsX64 => DesktopArchitecture.x64,
        Abi.macosArm64 ||
        Abi.windowsArm64 ||
        Abi.linuxArm64 => DesktopArchitecture.arm64,
        _ => null,
      },
      resolveBundledLibrary: (platform, architecture) =>
          BundledAssetResolver.system().resolve(
            platform,
            architecture: architecture,
          ),
      resolveCurrentDirectory: _systemCurrentDirectoryPath,
      resolveExecutablePath: _systemResolvedExecutablePath,
    );
  }

  final DynamicLibraryOpener _openDynamicLibrary;
  final EnvironmentReader _readEnvironment;
  final PlatformResolver _detectPlatform;
  final ArchitectureResolver _detectArchitecture;
  final BundledLibraryResolver _resolveBundledLibrary;
  final CurrentDirectoryResolver _resolveCurrentDirectory;
  final ExecutablePathResolver _resolveExecutablePath;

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
      return _openSingle(
        explicitPath,
        attemptedSources: <String>[explicitPath],
      );
    }

    final environmentPath = _normalizePath(
      _readEnvironment(environmentLibraryPath),
    );
    if (environmentPath != null) {
      return _openSingle(
        environmentPath,
        attemptedSources: <String>['$environmentLibraryPath=$environmentPath'],
      );
    }

    final defaultLibraryNames = _defaultLibraryNames[platform]!;
    final currentDirectoryCandidates = _currentDirectoryCandidates(
      platform,
      defaultLibraryNames,
    );
    final executableDirectoryCandidates = _executableDirectoryCandidates(
      platform,
      defaultLibraryNames,
    );
    final executableSiblingLibCandidates = _executableSiblingLibCandidates(
      platform,
      defaultLibraryNames,
    );
    final bundledLibraryPath = _normalizePath(
      _resolveBundledLibrary(platform, architecture),
    );
    final candidates = _deduplicateCandidates(<String>[
      ...currentDirectoryCandidates,
      ...executableDirectoryCandidates,
      ...executableSiblingLibCandidates,
      if (bundledLibraryPath case final String bundledPath) bundledPath,
      ...defaultLibraryNames,
    ]);
    return _openFirstAvailable(
      candidates,
      failureMessage:
          'Failed to load libtcod from the current working directory, bundled assets, or default ${platform.displayName} library names.',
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
    required String failureMessage,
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
      failureMessage,
      attemptedSources: attemptedSources,
      cause: lastError,
    );
  }

  List<String> _currentDirectoryCandidates(
    DesktopPlatform platform,
    List<String> libraryNames,
  ) {
    final currentDirectoryPath = _normalizePath(_resolveCurrentDirectory());
    if (currentDirectoryPath == null) {
      return const <String>[];
    }

    return _libraryCandidatesInDirectory(
      platform,
      currentDirectoryPath,
      libraryNames,
    );
  }

  List<String> _executableDirectoryCandidates(
    DesktopPlatform platform,
    List<String> libraryNames,
  ) {
    final executablePath = _normalizePath(_resolveExecutablePath());
    if (executablePath == null) {
      return const <String>[];
    }

    return _libraryCandidatesInDirectory(
      platform,
      File(executablePath).parent.path,
      libraryNames,
    );
  }

  List<String> _executableSiblingLibCandidates(
    DesktopPlatform platform,
    List<String> libraryNames,
  ) {
    final executablePath = _normalizePath(_resolveExecutablePath());
    if (executablePath == null) {
      return const <String>[];
    }

    final executableDirectoryPath = File(executablePath).parent.path;
    final siblingLibraryDirectoryPath = _joinDirectoryPath(
      executableDirectoryPath,
      '..${platform == DesktopPlatform.windows ? r'\lib' : '/lib'}',
      windows: platform == DesktopPlatform.windows,
    );

    return _libraryCandidatesInDirectory(
      platform,
      siblingLibraryDirectoryPath,
      libraryNames,
    );
  }

  List<String> _libraryCandidatesInDirectory(
    DesktopPlatform platform,
    String directoryPath,
    List<String> libraryNames,
  ) {
    return List<String>.generate(
      libraryNames.length,
      (index) => _joinLibraryCandidatePath(
        directoryPath,
        libraryNames[index],
        windows: platform == DesktopPlatform.windows,
      ),
      growable: false,
    );
  }

  List<String> _deduplicateCandidates(List<String> candidates) {
    final seen = <String>{};
    return <String>[
      for (final candidate in candidates)
        if (seen.add(candidate)) candidate,
    ];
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

String _systemCurrentDirectoryPath() => Directory.current.path;

String _systemResolvedExecutablePath() => Platform.resolvedExecutable;

String _joinDirectoryPath(
  String baseDirectoryPath,
  String relativeDirectoryPath, {
  required bool windows,
}) {
  if (windows) {
    final normalizedBase = baseDirectoryPath.replaceAll('/', r'\');
    if (normalizedBase.endsWith(r'\')) {
      return '$normalizedBase$relativeDirectoryPath';
    }
    return '$normalizedBase\\$relativeDirectoryPath';
  }

  return Directory(
    baseDirectoryPath,
  ).uri.resolve(relativeDirectoryPath).toFilePath();
}

String _joinLibraryCandidatePath(
  String directoryPath,
  String libraryName, {
  required bool windows,
}) {
  if (windows) {
    final normalizedDirectory = directoryPath.replaceAll('/', r'\');
    if (normalizedDirectory.endsWith(r'\')) {
      return '$normalizedDirectory$libraryName';
    }
    return '$normalizedDirectory\\$libraryName';
  }

  final currentDirectoryUri = Directory(directoryPath).uri;
  return currentDirectoryUri.resolve(libraryName).toFilePath();
}
