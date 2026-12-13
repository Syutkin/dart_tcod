import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/src/pathfinder_native_calls.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  test('reports a frontier push that succeeds without inserting a node', () {
    final frontier = TcodNativeFrontier(
      bindings.TcodBindings.fromLookup(
        <T extends ffi.NativeType>(String symbol) => switch (symbol) {
          'TCOD_clear_error' => ffi.Pointer.fromFunction<ffi.Void Function()>(
            _clearError,
          ).cast<T>(),
          'TCOD_get_error' =>
            ffi.Pointer.fromFunction<ffi.Pointer<ffi.Char> Function()>(
              _getError,
            ).cast<T>(),
          'TCOD_frontier_new' =>
            ffi.Pointer.fromFunction<
                  ffi.Pointer<bindings.TCOD_Frontier> Function(ffi.Int)
                >(_createFrontier)
                .cast<T>(),
          'TCOD_frontier_delete' =>
            ffi.Pointer.fromFunction<
                  ffi.Void Function(ffi.Pointer<bindings.TCOD_Frontier>)
                >(_deleteFrontier)
                .cast<T>(),
          'TCOD_frontier_push' =>
            ffi.Pointer.fromFunction<
                  ffi.Int Function(
                    ffi.Pointer<bindings.TCOD_Frontier>,
                    ffi.Pointer<ffi.Int>,
                    ffi.Int,
                    ffi.Int,
                  )
                >(_ignorePush, -1)
                .cast<T>(),
          _ => throw StateError('Unexpected symbol: $symbol'),
        },
      ),
    );
    addTearDown(frontier.dispose);

    expect(
      () => frontier.push((x: 0, y: 0), 0),
      throwsA(
        isA<TcodNativeException>().having(
          (error) => error.nativeSymbol,
          'nativeSymbol',
          'TCOD_frontier_push',
        ),
      ),
    );
    expect(frontier.pop(), isNull);
  });
}

void _clearError() {}
ffi.Pointer<ffi.Char> _getError() => ffi.nullptr;
ffi.Pointer<bindings.TCOD_Frontier> _createFrontier(int _) =>
    pkg_ffi.calloc<bindings.TCOD_Frontier>();
void _deleteFrontier(ffi.Pointer<bindings.TCOD_Frontier> pointer) =>
    pkg_ffi.calloc.free(pointer);
int _ignorePush(
  ffi.Pointer<bindings.TCOD_Frontier> _,
  ffi.Pointer<ffi.Int> _,
  int _,
  int _,
) => 0;
