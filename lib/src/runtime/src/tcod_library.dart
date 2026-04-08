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
