import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import '../../wrapper/wrapper.dart';

typedef CreateNativeConsoleCallback =
    ffi.Pointer<bindings.TCOD_Console> Function({
      required int width,
      required int height,
    });
typedef DeleteNativeConsoleCallback =
    void Function(ffi.Pointer<bindings.TCOD_Console> nativeConsole);

/// Safe owner for a native libtcod console.
final class TcodConsole extends OwnedNativeResource {
  TcodConsole._(
    this.width,
    this.height,
    this._nativeConsole,
    this._deleteNativeConsole,
  );

  factory TcodConsole.create(
    TcodLibrary library, {
    required int width,
    required int height,
  }) {
    final nativeCalls = TcodConsoleNativeCalls.fromLibrary(library);
    return _createTcodConsole(
      width: width,
      height: height,
      createNativeConsole: ({required int width, required int height}) {
        return nativeCalls.createConsole(width: width, height: height);
      },
      deleteNativeConsole: nativeCalls.deleteConsole,
    );
  }

  final int width;
  final int height;
  ffi.Pointer<bindings.TCOD_Console> _nativeConsole;
  final DeleteNativeConsoleCallback _deleteNativeConsole;

  @override
  void disposeResource() {
    final nativeConsole = _nativeConsole;
    _nativeConsole = ffi.nullptr;
    _deleteNativeConsole(nativeConsole);
  }
}

TcodConsole createTcodConsoleForTest({
  required int width,
  required int height,
  required CreateNativeConsoleCallback createNativeConsole,
  required DeleteNativeConsoleCallback deleteNativeConsole,
}) {
  return _createTcodConsole(
    width: width,
    height: height,
    createNativeConsole: createNativeConsole,
    deleteNativeConsole: deleteNativeConsole,
  );
}

TcodConsole _createTcodConsole({
  required int width,
  required int height,
  required CreateNativeConsoleCallback createNativeConsole,
  required DeleteNativeConsoleCallback deleteNativeConsole,
}) {
  final nativeConsole = createNativeConsole(width: width, height: height);
  return TcodConsole._(width, height, nativeConsole, deleteNativeConsole);
}
