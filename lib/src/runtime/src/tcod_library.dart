import 'dart:ffi';
import 'dart:io';

import '../../bindings/tcod.g.dart' as bindings;
import 'runtime_loader.dart';
import 'tcod_exception.dart';

typedef TcodLibraryPathLoader =
    TcodLibrary Function({String? libraryPath, String? sdlLibraryPath});
typedef TcodExecutablePathResolver = String Function();

/// Represents a successfully loaded `libtcod` dynamic library.
final class TcodLibrary {
  TcodLibrary._(
    this._library, {
    List<DynamicLibrary> symbolFallbackLibraries = const <DynamicLibrary>[],
    required String source,
    required String sourceDescription,
  }) : _symbolFallbackLibraries = symbolFallbackLibraries,
       _source = source,
       _sourceDescription = sourceDescription;

  final DynamicLibrary _library;
  final List<DynamicLibrary> _symbolFallbackLibraries;
  final String _source;
  final String _sourceDescription;
  late final bindings.TcodBindings _bindings = bindings.TcodBindings.fromLookup(
    _lookupSymbol,
  );

  /// Loads the native `libtcod` library on Linux, macOS, or Windows.
  static TcodLibrary load({String? libraryPath, String? sdlLibraryPath}) {
    final loader = RuntimeLoader.system();
    final configuredSdlLibrary = _loadConfiguredSdlLibrary(sdlLibraryPath);
    final result = loader.loadWithDiagnostics(libraryPath: libraryPath);
    return TcodLibrary._(
      result.library,
      symbolFallbackLibraries: _sdlSymbolFallbackLibraries(
        result.source,
        configuredSdlLibrary: configuredSdlLibrary,
      ),
      source: result.source,
      sourceDescription: result.sourceDescription,
    );
  }

  Pointer<T> _lookupSymbol<T extends NativeType>(String symbolName) {
    Object? lastError;
    try {
      return _library.lookup<T>(symbolName);
    } on Object catch (error) {
      lastError = error;
    }

    for (final library in _symbolFallbackLibraries) {
      try {
        return library.lookup<T>(symbolName);
      } on Object catch (error) {
        lastError = error;
      }
    }

    throw TcodLoadException(
      'Failed to resolve native libtcod symbol "$symbolName" from $_sourceDescription.',
      attemptedSources: <String>[_source],
      attemptedSourceDescriptions: <String>[_sourceDescription],
      cause: lastError,
    );
  }

  @override
  String toString() =>
      'TcodLibrary(loaded: ${_library.hashCode}, source: $_sourceDescription)';
}

/// Process-wide runtime configuration for `dart_tcod` wrappers.
final class TcodRuntime {
  const TcodRuntime._();

  /// Configure the default native `libtcod` runtime before wrappers load it.
  ///
  /// This must be called before any public wrapper API which can touch native
  /// code, such as `TcodConsole.create`, `TcodContext.create`, or
  /// `TcodTileset.loadTilesheet`. When `libtcod` depends on a dynamic SDL3
  /// runtime, [sdlLibraryPath] can be used to resolve raw SDL event symbols
  /// from the same SDL3 library used by the application.
  static void configure({
    String? libraryPath,
    String? sdlLibraryPath,
    bool resolveRelativeToExecutable = false,
  }) {
    configureDefaultTcodRuntime(
      libraryPath: libraryPath,
      sdlLibraryPath: sdlLibraryPath,
      resolveRelativeToExecutable: resolveRelativeToExecutable,
    );
  }
}

/// Internal-only bridge from a loaded library to cached raw bindings.
bindings.TcodBindings tcodBindingsForLibrary(TcodLibrary library) {
  return library._bindings;
}

String debugTcodLibrarySourceDescriptionForTest(TcodLibrary library) {
  return library._sourceDescription;
}

void debugLookupMissingTcodSymbolForTest(TcodLibrary library) {
  library._lookupSymbol<NativeFunction<Void Function()>>(
    'dart_tcod_missing_symbol_for_test',
  );
}

TcodLibrary? _defaultLibrary;
bindings.TcodBindings? _defaultBindings;
TcodLibrary Function() _defaultLibraryLoader = _loadSystemDefaultLibrary;
TcodLibraryPathLoader _pathLibraryLoader = TcodLibrary.load;
TcodExecutablePathResolver _executablePathResolver = () =>
    Platform.resolvedExecutable;

/// Internal-only shared runtime loader for the default process-wide libtcod.
TcodLibrary loadDefaultTcodLibrary() {
  return _defaultLibrary ??= _defaultLibraryLoader();
}

/// Internal-only bridge to cached bindings for the default process-wide libtcod.
bindings.TcodBindings tcodDefaultBindings() {
  return _defaultBindings ??= tcodBindingsForLibrary(loadDefaultTcodLibrary());
}

void configureDefaultTcodRuntime({
  String? libraryPath,
  String? sdlLibraryPath,
  bool resolveRelativeToExecutable = false,
}) {
  if (_defaultLibrary != null || _defaultBindings != null) {
    throw StateError(
      'Cannot configure dart_tcod runtime after the default native library has already been loaded.',
    );
  }
  if (libraryPath != null && libraryPath.trim().isEmpty) {
    throw ArgumentError.value(libraryPath, 'libraryPath', 'must not be empty');
  }
  if (sdlLibraryPath != null && sdlLibraryPath.trim().isEmpty) {
    throw ArgumentError.value(
      sdlLibraryPath,
      'sdlLibraryPath',
      'must not be empty',
    );
  }

  final configuredLibraryPath = _resolveConfiguredLibraryPath(
    libraryPath,
    resolveRelativeToExecutable: resolveRelativeToExecutable,
  );
  final configuredSdlLibraryPath = _resolveConfiguredLibraryPath(
    sdlLibraryPath,
    resolveRelativeToExecutable: resolveRelativeToExecutable,
  );
  _defaultLibraryLoader = () => _pathLibraryLoader(
    libraryPath: configuredLibraryPath,
    sdlLibraryPath: configuredSdlLibraryPath,
  );
}

TcodLibrary createTcodLibraryForTest(
  DynamicLibrary library, {
  List<DynamicLibrary> symbolFallbackLibraries = const <DynamicLibrary>[],
}) {
  return TcodLibrary._(
    library,
    symbolFallbackLibraries: symbolFallbackLibraries,
    source: 'test library',
    sourceDescription: 'test library',
  );
}

TcodLibrary createTcodLibraryForTestWithSource(
  DynamicLibrary library, {
  String? source,
  required String sourceDescription,
}) {
  return TcodLibrary._(
    library,
    source: source ?? sourceDescription,
    sourceDescription: sourceDescription,
  );
}

void debugSetDefaultTcodLibraryLoaderForTest(TcodLibrary Function() loader) {
  _defaultLibrary = null;
  _defaultBindings = null;
  _defaultLibraryLoader = loader;
}

void debugSetTcodLibraryPathLoaderForTest(TcodLibraryPathLoader loader) {
  _defaultLibrary = null;
  _defaultBindings = null;
  _pathLibraryLoader = loader;
}

void debugSetTcodExecutablePathResolverForTest(
  TcodExecutablePathResolver resolver,
) {
  _executablePathResolver = resolver;
}

void debugResetDefaultTcodRuntimeForTest() {
  _defaultLibrary = null;
  _defaultBindings = null;
  _defaultLibraryLoader = _loadSystemDefaultLibrary;
  _pathLibraryLoader = TcodLibrary.load;
  _executablePathResolver = () => Platform.resolvedExecutable;
}

TcodLibrary _loadSystemDefaultLibrary() => TcodLibrary.load();

String? _resolveConfiguredLibraryPath(
  String? libraryPath, {
  required bool resolveRelativeToExecutable,
}) {
  if (libraryPath == null ||
      !resolveRelativeToExecutable ||
      File(libraryPath).isAbsolute) {
    return libraryPath;
  }

  return File(
    _executablePathResolver(),
  ).parent.uri.resolve(libraryPath).toFilePath();
}

List<DynamicLibrary> _sdlSymbolFallbackLibraries(
  String librarySource, {
  required DynamicLibrary? configuredSdlLibrary,
}) {
  if (configuredSdlLibrary case final DynamicLibrary library) {
    return <DynamicLibrary>[library];
  }

  final fallbackLibraries = <DynamicLibrary>[];
  for (final path in _sdlLibraryFallbackCandidates(librarySource)) {
    try {
      fallbackLibraries.add(DynamicLibrary.open(path));
      break;
    } on Object {
      // SDL3 is optional until a raw SDL symbol is resolved.
    }
  }
  return fallbackLibraries;
}

List<String> _sdlLibraryFallbackCandidates(String librarySource) {
  final candidates = <String>[];
  final sourceFile = File(librarySource);
  if (Platform.isWindows) {
    candidates.add(sourceFile.parent.uri.resolve('SDL3.dll').toFilePath());
    candidates.add('SDL3.dll');
  } else if (Platform.isMacOS) {
    candidates.add(sourceFile.parent.uri.resolve('libSDL3.dylib').toFilePath());
    candidates.add('libSDL3.dylib');
  } else if (Platform.isLinux) {
    candidates.add(sourceFile.parent.uri.resolve('libSDL3.so.0').toFilePath());
    candidates.add(sourceFile.parent.uri.resolve('libSDL3.so').toFilePath());
    candidates.add('libSDL3.so.0');
    candidates.add('libSDL3.so');
  }

  return candidates.toSet().toList(growable: false);
}

DynamicLibrary? _loadConfiguredSdlLibrary(String? sdlLibraryPath) {
  if (sdlLibraryPath == null) {
    return null;
  }
  try {
    return DynamicLibrary.open(sdlLibraryPath);
  } on Object catch (error) {
    throw TcodLoadException(
      'Failed to load configured SDL3 runtime.',
      attemptedSources: <String>[sdlLibraryPath],
      attemptedSourceDescriptions: <String>[
        'configured SDL3 path: $sdlLibraryPath',
      ],
      cause: error,
    );
  }
}
