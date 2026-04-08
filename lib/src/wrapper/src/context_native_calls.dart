import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';
import 'native_error.dart';
import 'native_pointer_guard.dart';

/// Internal low-level marshalling layer for context create/delete calls.
final class TcodContextNativeCalls {
  TcodContextNativeCalls(this._bindingsLibrary);

  factory TcodContextNativeCalls.forDefaultRuntime() {
    return TcodContextNativeCalls(tcodDefaultBindings());
  }

  factory TcodContextNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodContextNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  ffi.Pointer<bindings.TCOD_Context> createContext({
    required int columns,
    required int rows,
    required bindings.TCOD_renderer_t rendererType,
    required bool vsync,
    required int sdlWindowFlags,
    required String windowTitle,
    List<String> argv = const <String>[],
    int windowX = 0,
    int windowY = 0,
    bool windowXyDefined = false,
    int pixelWidth = 0,
    int pixelHeight = 0,
    ffi.Pointer<bindings.TCOD_Console>? console,
    ffi.Pointer<bindings.TCOD_Tileset>? tileset,
  }) {
    return withNativeAllocationScope((scope) {
      final params = scope.allocate<bindings.TCOD_ContextParams>();
      final out = scope.allocateOutPointer<bindings.TCOD_Context>();
      final titlePointer = scope.allocateUtf8(windowTitle);
      final argvPointer = _marshalArgv(argv, scope);
      final consolePointer = console ?? ffi.nullptr;
      final tilesetPointer = tileset ?? ffi.nullptr;

      params.ref
        ..tcod_version = 0
        ..window_x = windowX
        ..window_y = windowY
        ..pixel_width = pixelWidth
        ..pixel_height = pixelHeight
        ..columns = columns
        ..rows = rows
        ..renderer_type = rendererType.value
        ..tileset = tilesetPointer
        ..vsync = vsync ? 1 : 0
        ..sdl_window_flags = sdlWindowFlags
        ..window_title = titlePointer
        ..argc = argv.length
        ..argv = argvPointer
        ..cli_output = ffi.nullptr
        ..cli_userdata = ffi.nullptr
        ..window_xy_defined = windowXyDefined ? 1 : 0
        ..console = consolePointer;

      callAndRequireSuccess(
        _bindingsLibrary,
        () => _bindingsLibrary.TCOD_context_new(params, out),
        operation: 'create context',
        nativeSymbol: 'TCOD_context_new',
      );

      return requirePointer(
        _bindingsLibrary,
        out.value,
        operation: 'create context',
        nativeSymbol: 'TCOD_context_new',
        fallbackMessage: 'Context creation returned a NULL context pointer.',
      );
    });
  }

  void deleteContext(ffi.Pointer<bindings.TCOD_Context> context) {
    requireNonNullPointer(
      context,
      operation: 'delete context',
      nativeSymbol: 'TCOD_context_delete',
    );
    _bindingsLibrary.TCOD_context_delete(context);
  }

  void present({
    required ffi.Pointer<bindings.TCOD_Context> context,
    required ffi.Pointer<bindings.TCOD_Console> console,
  }) {
    requireNonNullPointer(
      context,
      operation: 'present context',
      nativeSymbol: 'TCOD_context_present',
    );
    requireNonNullPointer(
      console,
      operation: 'present context',
      nativeSymbol: 'TCOD_context_present',
    );
    callAndRequireSuccess(
      _bindingsLibrary,
      () =>
          _bindingsLibrary.TCOD_context_present(context, console, ffi.nullptr),
      operation: 'present context',
      nativeSymbol: 'TCOD_context_present',
    );
  }

  ffi.Pointer<ffi.Pointer<ffi.Char>> _marshalArgv(
    List<String> argv,
    NativeAllocationScope scope,
  ) {
    if (argv.isEmpty) {
      return ffi.nullptr;
    }

    final nativeArgv = scope.allocateArray<ffi.Pointer<ffi.Char>>(argv.length);
    for (var index = 0; index < argv.length; index++) {
      nativeArgv[index] = scope.allocateUtf8(argv[index]);
    }
    return nativeArgv;
  }
}
