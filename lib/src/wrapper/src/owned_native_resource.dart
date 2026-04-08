import '../../runtime/src/tcod_exception.dart';

/// Internal lifecycle base for wrappers that own native resources.
abstract base class OwnedNativeResource {
  bool _isDisposed = false;

  /// Releases the owned native resource exactly once.
  ///
  /// Subclasses should override [disposeResource] and must not override this
  /// method, so all wrappers share the same idempotent disposal behavior.
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    disposeResource();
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
}
