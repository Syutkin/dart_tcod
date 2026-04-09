import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_exception.dart';
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for SDL event queue operations.
final class TcodContextEventNativeCalls {
  TcodContextEventNativeCalls(this._bindingsLibrary);

  factory TcodContextEventNativeCalls.forDefaultRuntime() {
    return TcodContextEventNativeCalls(tcodDefaultBindings());
  }

  factory TcodContextEventNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodContextEventNativeCalls(tcodBindingsForLibrary(library));
  }

  static const int _maxTimeoutMilliseconds = 0x7fffffff;

  final bindings.TcodBindings _bindingsLibrary;

  void pumpEvents() {
    _bindingsLibrary.SDL_PumpEvents();
  }

  ffi.Pointer<bindings.SDL_Event> allocateEvent(NativeAllocationScope scope) {
    return scope.allocate<bindings.SDL_Event>();
  }

  bool pollEvent(ffi.Pointer<bindings.SDL_Event> event) {
    requireNonNullPointer(
      event,
      operation: 'poll SDL event',
      nativeSymbol: 'SDL_PollEvent',
    );
    return _bindingsLibrary.SDL_PollEvent(event) != 0;
  }

  bool waitEvent(ffi.Pointer<bindings.SDL_Event> event) {
    requireNonNullPointer(
      event,
      operation: 'wait for SDL event',
      nativeSymbol: 'SDL_WaitEvent',
    );
    if (_bindingsLibrary.SDL_WaitEvent(event) != 0) {
      return true;
    }

    throw TcodNativeException(
      operation: 'wait for SDL event',
      nativeSymbol: 'SDL_WaitEvent',
      fallbackMessage: 'SDL_WaitEvent returned 0 without producing an event.',
    );
  }

  bool waitEventTimeout(
    ffi.Pointer<bindings.SDL_Event> event, {
    required Duration timeout,
  }) {
    requireNonNullPointer(
      event,
      operation: 'wait for SDL event with timeout',
      nativeSymbol: 'SDL_WaitEventTimeout',
    );
    if (timeout.isNegative) {
      throw ArgumentError.value(timeout, 'timeout', 'must not be negative');
    }

    final milliseconds = timeout.inMilliseconds;
    if (milliseconds > _maxTimeoutMilliseconds) {
      throw RangeError.range(
        milliseconds,
        0,
        _maxTimeoutMilliseconds,
        'timeout',
      );
    }

    return _bindingsLibrary.SDL_WaitEventTimeout(event, milliseconds) != 0;
  }

  void convertEventCoordinates({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required ffi.Pointer<bindings.SDL_Event> event,
  }) {
    requireNonNullPointer(
      context,
      operation: 'convert SDL event coordinates',
      nativeSymbol: 'TCOD_context_convert_event_coordinates',
    );
    requireNonNullPointer(
      event,
      operation: 'convert SDL event coordinates',
      nativeSymbol: 'TCOD_context_convert_event_coordinates',
    );
    callAndRequireSuccess(
      _bindingsLibrary,
      () => _bindingsLibrary.TCOD_context_convert_event_coordinates(
        context,
        event,
      ),
      operation: 'convert SDL event coordinates',
      nativeSymbol: 'TCOD_context_convert_event_coordinates',
    );
  }
}
