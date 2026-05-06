import 'dart:ffi' as ffi;

import '../../runtime/src/tcod_exception.dart';

typedef NativeResourceReleaseCallback<T extends ffi.NativeType> =
    void Function(ffi.Pointer<T> pointer);

/// Finalizer attachment token for an owned native pointer.
final class NativeResourceFinalizerToken<T extends ffi.NativeType> {
  NativeResourceFinalizerToken(this.pointer, this._release);

  final ffi.Pointer<T> pointer;
  final NativeResourceReleaseCallback<T> _release;
  bool _isReleased = false;

  /// Release the native pointer exactly once.
  void release() {
    if (_isReleased) {
      return;
    }

    _isReleased = true;
    _release(pointer);
  }
}

abstract interface class NativeResourceFinalizerRegistry {
  void attach(
    OwnedNativeResource resource,
    NativeResourceFinalizerToken<ffi.NativeType> token,
  );

  void detach(NativeResourceFinalizerToken<ffi.NativeType> token);
}

final class _DefaultNativeResourceFinalizerRegistry
    implements NativeResourceFinalizerRegistry {
  _DefaultNativeResourceFinalizerRegistry();

  static final Finalizer<NativeResourceFinalizerToken<ffi.NativeType>>
  _finalizer = Finalizer<NativeResourceFinalizerToken<ffi.NativeType>>(
    (token) => token.release(),
  );

  @override
  void attach(
    OwnedNativeResource resource,
    NativeResourceFinalizerToken<ffi.NativeType> token,
  ) {
    _finalizer.attach(resource, token, detach: token);
  }

  @override
  void detach(NativeResourceFinalizerToken<ffi.NativeType> token) {
    _finalizer.detach(token);
  }
}

NativeResourceFinalizerRegistry _nativeResourceFinalizerRegistry =
    _DefaultNativeResourceFinalizerRegistry();

/// Override native-resource finalizer registration for tests.
void debugSetNativeResourceFinalizerRegistryForTest(
  NativeResourceFinalizerRegistry registry,
) {
  _nativeResourceFinalizerRegistry = registry;
}

/// Restore production native-resource finalizer registration.
void debugResetNativeResourceFinalizerRegistryForTest() {
  _nativeResourceFinalizerRegistry = _DefaultNativeResourceFinalizerRegistry();
}

/// Internal lifecycle base for wrappers that own native resources.
abstract base class OwnedNativeResource {
  bool _isDisposed = false;
  NativeResourceFinalizerToken<ffi.NativeType>? _finalizerToken;

  /// Releases the owned native resource exactly once.
  ///
  /// Subclasses should override [disposeResource] and must not override this
  /// method, so all wrappers share the same idempotent disposal behavior.
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    _detachNativeFinalizer();
    disposeResource();
  }

  /// Register a native finalizer fallback for this resource.
  void registerNativeFinalizer<T extends ffi.NativeType>(
    ffi.Pointer<T> pointer,
    NativeResourceReleaseCallback<T> release,
  ) {
    _detachNativeFinalizer();
    final token = NativeResourceFinalizerToken<ffi.NativeType>(
      pointer.cast<ffi.NativeType>(),
      (nativePointer) => release(nativePointer.cast<T>()),
    );
    _finalizerToken = token;
    _nativeResourceFinalizerRegistry.attach(this, token);
  }

  /// Throws when a wrapper method is used after [dispose] was called.
  void ensureNotDisposed(String operation) {
    if (_isDisposed) {
      throw TcodDisposedException(resourceType, operation: operation);
    }
  }

  /// Debug-facing resource type name used in lifecycle exception messages.
  String get resourceType => runtimeType.toString();

  /// Releases the underlying native resource for the first dispose call.
  void disposeResource();

  void _detachNativeFinalizer() {
    final token = _finalizerToken;
    if (token == null) {
      return;
    }

    _finalizerToken = null;
    _nativeResourceFinalizerRegistry.detach(token);
  }
}
