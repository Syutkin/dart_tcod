import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;

/// Internal scoped allocator for temporary FFI memory used by wrappers.
final class NativeAllocationScope {
  NativeAllocationScope({ffi.Allocator allocator = pkg_ffi.calloc})
    : _allocator = allocator;

  final ffi.Allocator _allocator;
  final List<ffi.Pointer<ffi.Void>> _allocations = <ffi.Pointer<ffi.Void>>[];
  bool _isClosed = false;

  /// Allocates zero-initialized memory for a single native value or struct.
  ffi.Pointer<S> allocate<S extends ffi.NativeType>() {
    _ensureOpen('allocate');

    final pointer = _allocateBytes<S>(_sizeInBytesFor<S>());
    _allocations.add(pointer.cast<ffi.Void>());
    return pointer;
  }

  /// Allocates zero-initialized memory for a contiguous array of native values.
  ffi.Pointer<S> allocateArray<S extends ffi.NativeType>(int count) {
    _ensureOpen('allocateArray');

    if (count < 0) {
      throw RangeError.range(count, 0, null, 'count');
    }
    if (count == 0) {
      return ffi.nullptr.cast<S>();
    }

    final pointer = _allocateBytes<S>(_sizeInBytesFor<S>() * count);
    _allocations.add(pointer.cast<ffi.Void>());
    return pointer;
  }

  /// Allocates a zero-initialized out-pointer for native APIs.
  ffi.Pointer<ffi.Pointer<S>> allocateOutPointer<S extends ffi.NativeType>() {
    _ensureOpen('allocateOutPointer');

    final pointer = _allocateBytes<ffi.Pointer<S>>(
      ffi.sizeOf<ffi.Pointer<ffi.Void>>(),
    );
    _allocations.add(pointer.cast<ffi.Void>());
    return pointer;
  }

  /// Allocates a temporary UTF-8 string matching the current raw bindings.
  ffi.Pointer<ffi.Char> allocateUtf8(String value) {
    _ensureOpen('allocateUtf8');

    final pointer = value.toNativeUtf8(allocator: _allocator).cast<ffi.Char>();
    _allocations.add(pointer.cast<ffi.Void>());
    return pointer;
  }

  /// Releases all tracked allocations in reverse order.
  void close() {
    if (_isClosed) {
      return;
    }

    _isClosed = true;
    final allocations = _allocations.reversed.toList(growable: false);
    _allocations.clear();

    for (final pointer in allocations) {
      _allocator.free(pointer);
    }
  }

  void _ensureOpen(String operation) {
    if (_isClosed) {
      throw StateError(
        'NativeAllocationScope is closed and cannot perform $operation.',
      );
    }
  }

  ffi.Pointer<T> _allocateBytes<T extends ffi.NativeType>(int byteCount) {
    return _allocator.allocate<ffi.Uint8>(byteCount).cast<T>();
  }

  int _sizeInBytesFor<T extends ffi.NativeType>() {
    if (T == ffi.Int) {
      return ffi.sizeOf<ffi.Int>();
    }
    if (T == ffi.Size) {
      return ffi.sizeOf<ffi.Size>();
    }
    if (T == ffi.Double) {
      return ffi.sizeOf<ffi.Double>();
    }
    if (T == ffi.Float) {
      return ffi.sizeOf<ffi.Float>();
    }
    if (T == ffi.Uint8) {
      return ffi.sizeOf<ffi.Uint8>();
    }
    if (T == ffi.Pointer<ffi.Char>) {
      return ffi.sizeOf<ffi.Pointer<ffi.Void>>();
    }
    if (T == bindings.TCOD_ColorRGB) {
      return ffi.sizeOf<bindings.TCOD_ColorRGB>();
    }
    if (T == bindings.TCOD_ColorRGBA) {
      return ffi.sizeOf<bindings.TCOD_ColorRGBA>();
    }
    if (T == bindings.TCOD_ViewportOptions) {
      return ffi.sizeOf<bindings.TCOD_ViewportOptions>();
    }
    if (T == bindings.TCOD_ContextParams) {
      return ffi.sizeOf<bindings.TCOD_ContextParams>();
    }
    if (T == bindings.TCOD_dice_t) {
      return ffi.sizeOf<bindings.TCOD_dice_t>();
    }
    if (T == bindings.SDL_Event) {
      return ffi.sizeOf<bindings.SDL_Event>();
    }

    throw UnsupportedError(
      'NativeAllocationScope.allocate<$T>() is not registered.',
    );
  }
}

T withNativeAllocationScope<T>(
  T Function(NativeAllocationScope scope) action, {
  ffi.Allocator allocator = pkg_ffi.calloc,
}) {
  final scope = NativeAllocationScope(allocator: allocator);
  try {
    return action(scope);
  } finally {
    scope.close();
  }
}
