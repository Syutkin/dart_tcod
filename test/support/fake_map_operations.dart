import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/src/map_native_calls.dart';

class FakeMapOperations implements TcodMapOperations {
  FakeMapOperations({
    required this.address,
    this.onCreate,
    this.onDelete,
    this.onClear,
    this.onCopy,
    this.onSetProperties,
    this.onComputeFov,
    this.onIsInFov,
    this.onSetInFov,
    this.onIsTransparent,
    this.onIsWalkable,
  });

  final int address;
  final void Function(int width, int height)? onCreate;
  final void Function(ffi.Pointer<bindings.TCOD_Map>)? onDelete;
  final void Function({required bool transparent, required bool walkable})?
  onClear;
  final void Function(
    ffi.Pointer<bindings.TCOD_Map> source,
    ffi.Pointer<bindings.TCOD_Map> dest,
  )?
  onCopy;
  final void Function(
    int x,
    int y, {
    required bool transparent,
    required bool walkable,
  })?
  onSetProperties;
  final void Function(
    int x,
    int y, {
    required int maxRadius,
    required bool lightWalls,
    required bindings.TCOD_fov_algorithm_t algorithm,
  })?
  onComputeFov;
  final bool Function(int x, int y)? onIsInFov;
  final void Function(int x, int y, {required bool fov})? onSetInFov;
  final bool Function(int x, int y)? onIsTransparent;
  final bool Function(int x, int y)? onIsWalkable;

  @override
  ffi.Pointer<bindings.TCOD_Map> createMap({
    required int width,
    required int height,
  }) {
    onCreate?.call(width, height);
    return ffi.Pointer.fromAddress(address);
  }

  @override
  void deleteMap(ffi.Pointer<bindings.TCOD_Map> map) => onDelete?.call(map);

  @override
  void clearMap(
    ffi.Pointer<bindings.TCOD_Map> map, {
    required bool transparent,
    required bool walkable,
  }) => onClear?.call(transparent: transparent, walkable: walkable);

  @override
  void copyMap(
    ffi.Pointer<bindings.TCOD_Map> source,
    ffi.Pointer<bindings.TCOD_Map> dest,
  ) => onCopy?.call(source, dest);

  @override
  void setProperties(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    required bool transparent,
    required bool walkable,
  }) =>
      onSetProperties?.call(x, y, transparent: transparent, walkable: walkable);

  @override
  void computeFov(
    ffi.Pointer<bindings.TCOD_Map> map,
    int x,
    int y, {
    int maxRadius = 0,
    bool lightWalls = true,
    bindings.TCOD_fov_algorithm_t algorithm =
        bindings.TCOD_fov_algorithm_t.FOV_BASIC,
  }) => onComputeFov?.call(
    x,
    y,
    maxRadius: maxRadius,
    lightWalls: lightWalls,
    algorithm: algorithm,
  );

  @override
  bool isInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) =>
      onIsInFov?.call(x, y) ?? false;

  @override
  void setInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y, bool fov) =>
      onSetInFov?.call(x, y, fov: fov);

  @override
  bool isTransparent(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) =>
      onIsTransparent?.call(x, y) ?? false;

  @override
  bool isWalkable(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) =>
      onIsWalkable?.call(x, y) ?? false;
}
