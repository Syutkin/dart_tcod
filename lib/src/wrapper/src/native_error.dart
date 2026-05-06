import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_exception.dart';
import 'package:ffi/ffi.dart' as pkg_ffi;

void clearNativeError(bindings.TcodBindings bindingsLibrary) {
  bindingsLibrary.TCOD_clear_error();
}

String? readNativeErrorMessage(bindings.TcodBindings bindingsLibrary) {
  final errorPointer = bindingsLibrary.TCOD_get_error();
  if (errorPointer == ffi.nullptr) {
    return null;
  }

  final message = errorPointer.cast<pkg_ffi.Utf8>().toDartString().trim();
  if (message.isEmpty) {
    return null;
  }
  return message;
}

bindings.TCOD_Error requireSuccess(
  bindings.TcodBindings bindingsLibrary,
  bindings.TCOD_Error error, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  if (error == bindings.TCOD_Error.TCOD_E_OK ||
      error == bindings.TCOD_Error.TCOD_E_WARN) {
    return error;
  }

  throw TcodNativeException(
    operation: operation,
    nativeSymbol: nativeSymbol,
    errorCode: error.value,
    nativeMessage: readNativeErrorMessage(bindingsLibrary),
    fallbackMessage:
        fallbackMessage ?? 'Native libtcod call returned ${error.name}.',
  );
}

ffi.Pointer<T> requirePointer<T extends ffi.NativeType>(
  bindings.TcodBindings bindingsLibrary,
  ffi.Pointer<T> pointer, {
  required String operation,
  required String nativeSymbol,
  int? errorCode,
  String? fallbackMessage,
}) {
  if (pointer != ffi.nullptr) {
    return pointer;
  }

  throw TcodNativeException(
    operation: operation,
    nativeSymbol: nativeSymbol,
    errorCode: errorCode,
    nativeMessage: readNativeErrorMessage(bindingsLibrary),
    fallbackMessage: fallbackMessage ?? 'Native libtcod call returned NULL.',
  );
}

bindings.TCOD_Error callAndRequireSuccess(
  bindings.TcodBindings bindingsLibrary,
  bindings.TCOD_Error Function() nativeCall, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  clearNativeError(bindingsLibrary);
  return requireSuccess(
    bindingsLibrary,
    nativeCall(),
    operation: operation,
    nativeSymbol: nativeSymbol,
    fallbackMessage: fallbackMessage,
  );
}

int requireNonNegativeResult(
  bindings.TcodBindings bindingsLibrary,
  int result, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  if (result >= 0) {
    return result;
  }

  throw TcodNativeException(
    operation: operation,
    nativeSymbol: nativeSymbol,
    errorCode: result,
    nativeMessage: readNativeErrorMessage(bindingsLibrary),
    fallbackMessage:
        fallbackMessage ??
        'Native libtcod call returned a negative error code.',
  );
}

int callAndRequireNonNegativeResult(
  bindings.TcodBindings bindingsLibrary,
  int Function() nativeCall, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  clearNativeError(bindingsLibrary);
  return requireNonNegativeResult(
    bindingsLibrary,
    nativeCall(),
    operation: operation,
    nativeSymbol: nativeSymbol,
    fallbackMessage: fallbackMessage,
  );
}

void requireTrueResult(
  bindings.TcodBindings bindingsLibrary,
  int result, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  if (result != 0) {
    return;
  }

  throw TcodNativeException(
    operation: operation,
    nativeSymbol: nativeSymbol,
    nativeMessage: readNativeErrorMessage(bindingsLibrary),
    fallbackMessage: fallbackMessage ?? 'Native SDL call returned false.',
  );
}

void callAndRequireTrueResult(
  bindings.TcodBindings bindingsLibrary,
  int Function() nativeCall, {
  required String operation,
  required String nativeSymbol,
  String? fallbackMessage,
}) {
  clearNativeError(bindingsLibrary);
  requireTrueResult(
    bindingsLibrary,
    nativeCall(),
    operation: operation,
    nativeSymbol: nativeSymbol,
    fallbackMessage: fallbackMessage,
  );
}

ffi.Pointer<T> callAndRequirePointer<T extends ffi.NativeType>(
  bindings.TcodBindings bindingsLibrary,
  ffi.Pointer<T> Function() nativeCall, {
  required String operation,
  required String nativeSymbol,
  int? errorCode,
  String? fallbackMessage,
}) {
  clearNativeError(bindingsLibrary);
  return requirePointer(
    bindingsLibrary,
    nativeCall(),
    operation: operation,
    nativeSymbol: nativeSymbol,
    errorCode: errorCode,
    fallbackMessage: fallbackMessage,
  );
}
