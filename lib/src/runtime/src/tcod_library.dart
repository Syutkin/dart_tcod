import 'dart:ffi';
import 'dart:io';

import '../../bindings/tcod.g.dart' as bindings;
import 'runtime_loader.dart';
import 'tcod_exception.dart';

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
  static TcodLibrary load({String? libraryPath}) {
    final loader = RuntimeLoader.system();
    final result = loader.loadWithDiagnostics(libraryPath: libraryPath);
    return TcodLibrary._(
      result.library,
      symbolFallbackLibraries: _windowsSymbolFallbackLibraries(result.source),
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

/// Internal-only shared runtime loader for the default process-wide libtcod.
TcodLibrary loadDefaultTcodLibrary() {
  return _defaultLibrary ??= _defaultLibraryLoader();
}

/// Internal-only bridge to cached bindings for the default process-wide libtcod.
bindings.TcodBindings tcodDefaultBindings() {
  return _defaultBindings ??= tcodBindingsForLibrary(loadDefaultTcodLibrary());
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

void debugResetDefaultTcodRuntimeForTest() {
  _defaultLibrary = null;
  _defaultBindings = null;
  _defaultLibraryLoader = _loadSystemDefaultLibrary;
}

TcodLibrary _loadSystemDefaultLibrary() => TcodLibrary.load();

List<DynamicLibrary> _windowsSymbolFallbackLibraries(String librarySource) {
  if (!Platform.isWindows) {
    return const <DynamicLibrary>[];
  }

  final sourceFile = File(librarySource);
  final sdlLibrary = File.fromUri(sourceFile.parent.uri.resolve('SDL3.dll'));
  if (!sdlLibrary.existsSync()) {
    return const <DynamicLibrary>[];
  }

  return <DynamicLibrary>[DynamicLibrary.open(sdlLibrary.path)];
}
