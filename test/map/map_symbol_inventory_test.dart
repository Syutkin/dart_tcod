import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:test/test.dart';

typedef _MapNewNative =
    ffi.Pointer<bindings.TCOD_Map> Function(ffi.Int, ffi.Int);
typedef _MapClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Bool, ffi.Bool);
typedef _MapSetPropertiesNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
      ffi.Bool,
    );
typedef _MapComputeFovNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Map>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      ffi.Bool,
      ffi.Int,
    );
typedef _MapIsInFovNative =
    ffi.Bool Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Int, ffi.Int);
typedef _MapDeleteNative = ffi.Void Function(ffi.Pointer<bindings.TCOD_Map>);

void main() {
  group('P9-02 map/FOV symbol inventory', () {
    test('only the minimal map and FOV symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_map_copy',
        'TCOD_map_set_in_fov',
        'TCOD_map_is_transparent',
        'TCOD_map_is_walkable',
        'TCOD_map_get_width',
        'TCOD_map_get_height',
        'TCOD_map_get_nb_cells',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbolName) {
          lookedUpSymbols.add(symbolName);

          return switch (symbolName) {
            'TCOD_map_new' => ffi.Pointer.fromFunction<_MapNewNative>(
              _fakeMapNew,
            ).cast<T>(),
            'TCOD_map_clear' => ffi.Pointer.fromFunction<_MapClearNative>(
              _fakeMapClear,
            ).cast<T>(),
            'TCOD_map_set_properties' =>
              ffi.Pointer.fromFunction<_MapSetPropertiesNative>(
                _fakeMapSetProperties,
              ).cast<T>(),
            'TCOD_map_compute_fov' =>
              ffi.Pointer.fromFunction<_MapComputeFovNative>(
                _fakeMapComputeFov,
                -1,
              ).cast<T>(),
            'TCOD_map_is_in_fov' => ffi.Pointer.fromFunction<_MapIsInFovNative>(
              _fakeMapIsInFov,
              false,
            ).cast<T>(),
            'TCOD_map_delete' => ffi.Pointer.fromFunction<_MapDeleteNative>(
              _fakeMapDelete,
            ).cast<T>(),
            _ => throw UnsupportedError(
              'Unexpected symbol lookup: $symbolName',
            ),
          };
        },
      );

      final map = bindingsLibrary.TCOD_map_new(10, 8);
      bindingsLibrary.TCOD_map_clear(map, true, false);
      bindingsLibrary.TCOD_map_set_properties(map, 4, 3, true, true);
      final computeResult = bindingsLibrary.TCOD_map_compute_fov(
        map,
        4,
        3,
        6,
        true,
        bindings.TCOD_fov_algorithm_t.FOV_SYMMETRIC_SHADOWCAST,
      );
      final visible = bindingsLibrary.TCOD_map_is_in_fov(map, 4, 3);
      bindingsLibrary.TCOD_map_delete(map);

      expect(map.address, 0xB01);
      expect(computeResult, bindings.TCOD_Error.TCOD_E_OK);
      expect(visible, isTrue);
      expect(
        lookedUpSymbols,
        equals(<String>[
          'TCOD_map_new',
          'TCOD_map_clear',
          'TCOD_map_set_properties',
          'TCOD_map_compute_fov',
          'TCOD_map_is_in_fov',
          'TCOD_map_delete',
        ]),
      );
      expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
    });
  });
}

ffi.Pointer<bindings.TCOD_Map> _fakeMapNew(int width, int height) {
  return ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xB01);
}

void _fakeMapClear(
  ffi.Pointer<bindings.TCOD_Map> map,
  bool transparent,
  bool walkable,
) {}

void _fakeMapSetProperties(
  ffi.Pointer<bindings.TCOD_Map> map,
  int x,
  int y,
  bool isTransparent,
  bool isWalkable,
) {}

int _fakeMapComputeFov(
  ffi.Pointer<bindings.TCOD_Map> map,
  int povX,
  int povY,
  int maxRadius,
  bool lightWalls,
  int algorithm,
) {
  return bindings.TCOD_Error.TCOD_E_OK.value;
}

bool _fakeMapIsInFov(ffi.Pointer<bindings.TCOD_Map> map, int x, int y) {
  return true;
}

void _fakeMapDelete(ffi.Pointer<bindings.TCOD_Map> map) {}
