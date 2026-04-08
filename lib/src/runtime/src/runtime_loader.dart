import 'dart:ffi';
import 'dart:io';

import 'tcod_exception.dart';

typedef DynamicLibraryOpener = DynamicLibrary Function(String path);
typedef EnvironmentReader = String? Function(String name);
typedef PlatformChecker = bool Function();

const String _environmentLibraryPath = 'DART_TCOD_LIB_PATH';
const List<String> _defaultLinuxLibraryNames = <String>[
  'libtcod.so',
  'libtcod.so.1',
  'libtcod.so.2',
];

final class RuntimeLoader {
  RuntimeLoader({
    required DynamicLibraryOpener openDynamicLibrary,
    required EnvironmentReader readEnvironment,
    required PlatformChecker isLinux,
  })  : _openDynamicLibrary = openDynamicLibrary,
        _readEnvironment = readEnvironment,
        _isLinux = isLinux;

  factory RuntimeLoader.system() {
    return RuntimeLoader(
      openDynamicLibrary: DynamicLibrary.open,
      readEnvironment: (name) => Platform.environment[name],
      isLinux: () => Platform.isLinux,
    );
  }

  final DynamicLibraryOpener _openDynamicLibrary;
  final EnvironmentReader _readEnvironment;
  final PlatformChecker _isLinux;

  DynamicLibrary load({String? libraryPath}) {
    if (!_isLinux()) {
      throw const TcodLoadException(
        'dart_tcod currently supports loading libtcod on Linux only.',
      );
    }

    final explicitPath = _normalizePath(libraryPath);
    if (explicitPath != null) {
      return _openSingle(explicitPath, attemptedSources: <String>[explicitPath]);
    }

    final environmentPath = _normalizePath(
      _readEnvironment(_environmentLibraryPath),
    );
    if (environmentPath != null) {
      return _openSingle(
        environmentPath,
        attemptedSources: <String>['$_environmentLibraryPath=$environmentPath'],
      );
    }

    return _openFirstAvailable(_defaultLinuxLibraryNames);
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

  DynamicLibrary _openFirstAvailable(List<String> candidates) {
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
      'Failed to load libtcod from default Linux library names.',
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
