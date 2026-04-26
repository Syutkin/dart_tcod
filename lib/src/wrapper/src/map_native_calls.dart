import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../map/src/tcod_map_validation.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for map create/delete calls.
final class TcodMapNativeCalls {
  TcodMapNativeCalls(this._bindingsLibrary);

  factory TcodMapNativeCalls.forDefaultRuntime() {
    return TcodMapNativeCalls(tcodDefaultBindings());
  }

  factory TcodMapNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodMapNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Map> createMap({
    required int width,
    required int height,
  }) {
    requirePositiveTcodMapDimension(width, 'width');
    requirePositiveTcodMapDimension(height, 'height');

    return callAndRequirePointer(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_map_new(width, height),
      operation: 'create map',
      nativeSymbol: 'TCOD_map_new',
      fallbackMessage: 'Map allocation returned NULL.',
    );
  }

  void deleteMap(ffi.Pointer<bindings.TCOD_Map> map) {
    requireNonNullPointer(
      map,
      operation: 'delete map',
      nativeSymbol: 'TCOD_map_delete',
    );
    _bindingsLibrary.TCOD_map_delete(map);
  }
}
