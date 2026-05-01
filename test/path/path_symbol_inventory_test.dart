import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _PathNewUsingMapNative =
    bindings.TCOD_path_t Function(ffi.Pointer<bindings.TCOD_Map>, ffi.Float);
typedef _PathComputeNative =
    ffi.Bool Function(bindings.TCOD_path_t, ffi.Int, ffi.Int, ffi.Int, ffi.Int);
typedef _PathWalkNative =
    ffi.Bool Function(
      bindings.TCOD_path_t,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
      ffi.Bool,
    );
typedef _PathIsEmptyNative = ffi.Bool Function(bindings.TCOD_path_t);
typedef _PathSizeNative = ffi.Int Function(bindings.TCOD_path_t);
typedef _PathGetNative =
    ffi.Void Function(
      bindings.TCOD_path_t,
      ffi.Int,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _PathGetEndpointNative =
    ffi.Void Function(
      bindings.TCOD_path_t,
      ffi.Pointer<ffi.Int>,
      ffi.Pointer<ffi.Int>,
    );
typedef _PathReverseNative = ffi.Void Function(bindings.TCOD_path_t);
typedef _PathDeleteNative = ffi.Void Function(bindings.TCOD_path_t);

void main() {
  group('P10-02 path symbol inventory', () {
    test('only the minimal map-backed path symbols are needed', () {
      final lookedUpSymbols = <String>[];
      final excludedSymbols = <String>[
        'TCOD_path_new_using_function',
        'TCOD_dijkstra_new',
        'TCOD_dijkstra_new_using_function',
        'TCOD_dijkstra_compute',
        'TCOD_dijkstra_get_distance',
        'TCOD_dijkstra_path_set',
        'TCOD_dijkstra_is_empty',
        'TCOD_dijkstra_size',
        'TCOD_dijkstra_reverse',
        'TCOD_dijkstra_get',
        'TCOD_dijkstra_path_walk',
        'TCOD_dijkstra_delete',
        'TCOD_pf_new',
        'TCOD_pf_delete',
        'TCOD_pf_compute',
      ];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);

        return switch (symbolName) {
          'TCOD_path_new_using_map' =>
            ffi.Pointer.fromFunction<_PathNewUsingMapNative>(
              _fakePathNewUsingMap,
            ).cast<T>(),
          'TCOD_path_compute' => ffi.Pointer.fromFunction<_PathComputeNative>(
            _fakePathCompute,
            false,
          ).cast<T>(),
          'TCOD_path_walk' => ffi.Pointer.fromFunction<_PathWalkNative>(
            _fakePathWalk,
            false,
          ).cast<T>(),
          'TCOD_path_is_empty' => ffi.Pointer.fromFunction<_PathIsEmptyNative>(
            _fakePathIsEmpty,
            false,
          ).cast<T>(),
          'TCOD_path_size' => ffi.Pointer.fromFunction<_PathSizeNative>(
            _fakePathSize,
            0,
          ).cast<T>(),
          'TCOD_path_get' => ffi.Pointer.fromFunction<_PathGetNative>(
            _fakePathGet,
          ).cast<T>(),
          'TCOD_path_get_origin' =>
            ffi.Pointer.fromFunction<_PathGetEndpointNative>(
              _fakePathGetOrigin,
            ).cast<T>(),
          'TCOD_path_get_destination' =>
            ffi.Pointer.fromFunction<_PathGetEndpointNative>(
              _fakePathGetDestination,
            ).cast<T>(),
          'TCOD_path_reverse' => ffi.Pointer.fromFunction<_PathReverseNative>(
            _fakePathReverse,
          ).cast<T>(),
          'TCOD_path_delete' => ffi.Pointer.fromFunction<_PathDeleteNative>(
            _fakePathDelete,
          ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });
      final map = ffi.Pointer<bindings.TCOD_Map>.fromAddress(0xA01);
      final x = pkg_ffi.calloc<ffi.Int>();
      final y = pkg_ffi.calloc<ffi.Int>();

      try {
        final path = bindingsLibrary.TCOD_path_new_using_map(map, 1.41);
        final computed = bindingsLibrary.TCOD_path_compute(path, 0, 0, 4, 3);
        final size = bindingsLibrary.TCOD_path_size(path);
        final pathIsEmpty = bindingsLibrary.TCOD_path_is_empty(path);
        bindingsLibrary.TCOD_path_get(path, 0, x, y);
        final firstStep = (x: x.value, y: y.value);
        bindingsLibrary.TCOD_path_get_origin(path, x, y);
        final origin = (x: x.value, y: y.value);
        bindingsLibrary.TCOD_path_get_destination(path, x, y);
        final destination = (x: x.value, y: y.value);
        final walked = bindingsLibrary.TCOD_path_walk(path, x, y, true);
        final walkedTo = (x: x.value, y: y.value);
        bindingsLibrary.TCOD_path_reverse(path);
        bindingsLibrary.TCOD_path_delete(path);

        expect(path.address, 0xC0D);
        expect(computed, isTrue);
        expect(size, 3);
        expect(pathIsEmpty, isFalse);
        expect(firstStep, (x: 1, y: 0));
        expect(origin, (x: 0, y: 0));
        expect(destination, (x: 4, y: 3));
        expect(walked, isTrue);
        expect(walkedTo, (x: 1, y: 0));
        expect(
          lookedUpSymbols,
          equals(<String>[
            'TCOD_path_new_using_map',
            'TCOD_path_compute',
            'TCOD_path_size',
            'TCOD_path_is_empty',
            'TCOD_path_get',
            'TCOD_path_get_origin',
            'TCOD_path_get_destination',
            'TCOD_path_walk',
            'TCOD_path_reverse',
            'TCOD_path_delete',
          ]),
        );
        expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
      } finally {
        pkg_ffi.calloc.free(x);
        pkg_ffi.calloc.free(y);
      }
    });
  });
}

bindings.TCOD_path_t _fakePathNewUsingMap(
  ffi.Pointer<bindings.TCOD_Map> map,
  double diagonalCost,
) {
  return bindings.TCOD_path_t.fromAddress(0xC0D);
}

bool _fakePathCompute(
  bindings.TCOD_path_t path,
  int ox,
  int oy,
  int dx,
  int dy,
) {
  return true;
}

bool _fakePathWalk(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
  bool recalculateWhenNeeded,
) {
  x.value = 1;
  y.value = 0;
  return true;
}

bool _fakePathIsEmpty(bindings.TCOD_path_t path) {
  return false;
}

int _fakePathSize(bindings.TCOD_path_t path) {
  return 3;
}

void _fakePathGet(
  bindings.TCOD_path_t path,
  int index,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  x.value = 1;
  y.value = 0;
}

void _fakePathGetOrigin(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  x.value = 0;
  y.value = 0;
}

void _fakePathGetDestination(
  bindings.TCOD_path_t path,
  ffi.Pointer<ffi.Int> x,
  ffi.Pointer<ffi.Int> y,
) {
  x.value = 4;
  y.value = 3;
}

void _fakePathReverse(bindings.TCOD_path_t path) {}

void _fakePathDelete(bindings.TCOD_path_t path) {}
