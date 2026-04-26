import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../wrapper/src/map_native_calls.dart';
import '../../wrapper/src/owned_native_resource.dart';
import 'tcod_map_validation.dart';

typedef CreateNativeMapCallback =
    ffi.Pointer<bindings.TCOD_Map> Function({
      required int width,
      required int height,
    });
typedef DeleteNativeMapCallback =
    void Function(ffi.Pointer<bindings.TCOD_Map> nativeMap);

/// Safe owner for a native libtcod map.
final class TcodMap extends OwnedNativeResource {
  TcodMap._(this.width, this.height, this._nativeMap, this._deleteNativeMap);

  /// Create a map with the given tile [width] and [height].
  factory TcodMap.create({required int width, required int height}) {
    final nativeCalls = TcodMapNativeCalls.forDefaultRuntime();
    return _createTcodMap(
      width: width,
      height: height,
      createNativeMap: ({required int width, required int height}) {
        return nativeCalls.createMap(width: width, height: height);
      },
      deleteNativeMap: nativeCalls.deleteMap,
    );
  }

  /// The number of tile columns in this map.
  final int width;

  /// The number of tile rows in this map.
  final int height;

  ffi.Pointer<bindings.TCOD_Map> _nativeMap;
  final DeleteNativeMapCallback _deleteNativeMap;

  /// The total number of cells in this map.
  int get cellCount => width * height;

  @override
  void disposeResource() {
    final nativeMap = _nativeMap;
    _nativeMap = ffi.nullptr;
    _deleteNativeMap(nativeMap);
  }
}

TcodMap createTcodMapForTest({
  required int width,
  required int height,
  required CreateNativeMapCallback createNativeMap,
  required DeleteNativeMapCallback deleteNativeMap,
}) {
  return _createTcodMap(
    width: width,
    height: height,
    createNativeMap: createNativeMap,
    deleteNativeMap: deleteNativeMap,
  );
}

TcodMap _createTcodMap({
  required int width,
  required int height,
  required CreateNativeMapCallback createNativeMap,
  required DeleteNativeMapCallback deleteNativeMap,
}) {
  requirePositiveTcodMapDimension(width, 'width');
  requirePositiveTcodMapDimension(height, 'height');

  final nativeMap = createNativeMap(width: width, height: height);
  return TcodMap._(width, height, nativeMap, deleteNativeMap);
}

ffi.Pointer<bindings.TCOD_Map> nativeMapHandleForOperation(
  TcodMap map, {
  required String operation,
}) {
  map.ensureNotDisposed(operation);
  return map._nativeMap;
}
