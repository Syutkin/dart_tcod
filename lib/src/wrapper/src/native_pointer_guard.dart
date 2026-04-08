import 'dart:ffi' as ffi;

void requireNonNullPointer<T extends ffi.NativeType>(
  ffi.Pointer<T> pointer, {
  required String operation,
  required String nativeSymbol,
}) {
  if (pointer == ffi.nullptr) {
    throw ArgumentError.value(
      pointer,
      'pointer',
      '$operation requires a non-null pointer for $nativeSymbol.',
    );
  }
}
