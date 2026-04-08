import 'dart:ffi';

import '../../bindings/tcod.g.dart' as bindings;
import 'runtime_loader.dart';

/// Represents a successfully loaded `libtcod` dynamic library.
final class TcodLibrary {
  TcodLibrary._(this._library);

  final DynamicLibrary _library;
  late final bindings.TcodBindings _bindings = bindings.TcodBindings(_library);

  /// Loads the native `libtcod` library on Linux, macOS, or Windows.
  static TcodLibrary load({String? libraryPath}) {
    final loader = RuntimeLoader.system();
    final library = loader.load(libraryPath: libraryPath);
    return TcodLibrary._(library);
  }

  @override
  String toString() => 'TcodLibrary(loaded: ${_library.hashCode})';
}

/// Internal-only bridge from a loaded library to cached raw bindings.
bindings.TcodBindings tcodBindingsForLibrary(TcodLibrary library) {
  return library._bindings;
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

TcodLibrary createTcodLibraryForTest(DynamicLibrary library) {
  return TcodLibrary._(library);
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
