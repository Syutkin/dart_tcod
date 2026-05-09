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
    return loadWithDiagnostics(libraryPath: libraryPath).library;
  }

  RuntimeLoadResult loadWithDiagnostics({String? libraryPath}) {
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
        _LoadCandidate(
          openPath: explicitPath,
          source: explicitPath,
          description: 'explicit path: $explicitPath',
        ),
      );
    }

    final environmentPath = _normalizePath(
      _readEnvironment(environmentLibraryPath),
    );
    if (environmentPath != null) {
      return _openSingle(
        _LoadCandidate(
          openPath: environmentPath,
          source: '$environmentLibraryPath=$environmentPath',
          description:
              'environment override $environmentLibraryPath: $environmentPath',
        ),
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
    final candidates = _deduplicateCandidates(<_LoadCandidate>[
      for (final candidate in currentDirectoryCandidates)
        _LoadCandidate(
          openPath: candidate,
          source: candidate,
          description: 'current working directory: $candidate',
        ),
      for (final candidate in executableDirectoryCandidates)
        _LoadCandidate(
          openPath: candidate,
          source: candidate,
          description: 'executable directory: $candidate',
        ),
      for (final candidate in executableSiblingLibCandidates)
        _LoadCandidate(
          openPath: candidate,
          source: candidate,
          description: 'executable sibling lib directory: $candidate',
        ),
      if (bundledLibraryPath case final String bundledPath)
        _LoadCandidate(
          openPath: bundledPath,
          source: bundledPath,
          description: 'bundled asset: $bundledPath',
        ),
      for (final candidate in defaultLibraryNames)
        _LoadCandidate(
          openPath: candidate,
          source: candidate,
          description: 'system fallback: $candidate',
        ),
    ]);
    return _openFirstAvailable(
      candidates,
      failureMessage:
          'Failed to load libtcod from the current working directory, bundled assets, or default ${platform.displayName} library names.',
    );
  }

  RuntimeLoadResult _openSingle(_LoadCandidate candidate) {
    try {
      return RuntimeLoadResult(
        library: _openDynamicLibrary(candidate.openPath),
        source: candidate.source,
        sourceDescription: candidate.description,
      );
    } on Object catch (error) {
      throw TcodLoadException(
        'Failed to load libtcod.',
        attemptedSources: <String>[candidate.source],
        attemptedSourceDescriptions: <String>[candidate.description],
        attemptedFailureDescriptions: <String>[
          _formatAttemptFailure(candidate, error),
        ],
        cause: error,
      );
    }
  }

  RuntimeLoadResult _openFirstAvailable(
    List<_LoadCandidate> candidates, {
    required String failureMessage,
  }) {
    final attemptedSources = <String>[];
    final attemptedSourceDescriptions = <String>[];
    final attemptedFailureDescriptions = <String>[];
    Object? lastError;

    for (final candidate in candidates) {
      attemptedSources.add(candidate.source);
      attemptedSourceDescriptions.add(candidate.description);
      try {
        return RuntimeLoadResult(
          library: _openDynamicLibrary(candidate.openPath),
          source: candidate.source,
          sourceDescription: candidate.description,
        );
      } on Object catch (error) {
        lastError = error;
        attemptedFailureDescriptions.add(
          _formatAttemptFailure(candidate, error),
        );
      }
    }

    throw TcodLoadException(
      failureMessage,
      attemptedSources: attemptedSources,
      attemptedSourceDescriptions: attemptedSourceDescriptions,
      attemptedFailureDescriptions: attemptedFailureDescriptions,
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
      _parentDirectoryPath(
        executablePath,
        windows: platform == DesktopPlatform.windows,
      ),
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

    final executableDirectoryPath = _parentDirectoryPath(
      executablePath,
      windows: platform == DesktopPlatform.windows,
    );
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

  List<_LoadCandidate> _deduplicateCandidates(List<_LoadCandidate> candidates) {
    final seen = <String>{};
    return <_LoadCandidate>[
      for (final candidate in candidates)
        if (seen.add(candidate.openPath)) candidate,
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

final class RuntimeLoadResult {
  const RuntimeLoadResult({
    required this.library,
    required this.source,
    required this.sourceDescription,
  });

  final DynamicLibrary library;
  final String source;
  final String sourceDescription;
}

final class _LoadCandidate {
  const _LoadCandidate({
    required this.openPath,
    required this.source,
    required this.description,
  });

  final String openPath;
  final String source;
  final String description;
}

String _formatAttemptFailure(_LoadCandidate candidate, Object error) {
  return '${candidate.description} -> $error';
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

  return Uri.directory(
    baseDirectoryPath,
    windows: false,
  ).resolve(relativeDirectoryPath).toFilePath(windows: false);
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

  return Uri.directory(
    directoryPath,
    windows: false,
  ).resolve(libraryName).toFilePath(windows: false);
}

String _parentDirectoryPath(String path, {required bool windows}) {
  final separator = windows ? r'\' : '/';
  final normalizedPath = windows ? path.replaceAll('/', r'\') : path;
  final lastSeparator = normalizedPath.lastIndexOf(separator);
  if (lastSeparator <= 0) {
    return '';
  }
  return normalizedPath.substring(0, lastSeparator);
}
