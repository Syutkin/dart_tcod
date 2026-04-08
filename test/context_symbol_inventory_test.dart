import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ContextNewNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_ContextParams>,
      ffi.Pointer<ffi.Pointer<bindings.TCOD_Context>>,
    );
typedef _ContextDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Context>);
typedef _ContextPresentNative =
    ffi.Int Function(
      ffi.Pointer<bindings.TCOD_Context>,
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Pointer<bindings.TCOD_ViewportOptions>,
    );

void main() {
  group('P5-02 context symbol inventory', () {
    test(
      'only the minimal context symbols are needed for create/present/dispose',
      () {
        final lookedUpSymbols = <String>[];
        final bindingsLibrary = bindings.TcodBindings.fromLookup(
          <T extends ffi.NativeType>(String symbolName) {
            lookedUpSymbols.add(symbolName);

            return switch (symbolName) {
              'TCOD_context_new' => ffi.Pointer.fromFunction<_ContextNewNative>(
                _fakeContextNew,
                -1,
              ).cast<T>(),
              'TCOD_context_delete' =>
                ffi.Pointer.fromFunction<_ContextDeleteNative>(
                  _fakeContextDelete,
                ).cast<T>(),
              'TCOD_context_present' =>
                ffi.Pointer.fromFunction<_ContextPresentNative>(
                  _fakeContextPresent,
                  -1,
                ).cast<T>(),
              _ => throw UnsupportedError(
                'Unexpected symbol lookup: $symbolName',
              ),
            };
          },
        );

        final params = pkg_ffi.calloc<bindings.TCOD_ContextParams>();
        final out = pkg_ffi.calloc<ffi.Pointer<bindings.TCOD_Context>>();
        final context = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x101);
        final console = ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x202);

        addTearDown(() {
          pkg_ffi.calloc.free(out);
          pkg_ffi.calloc.free(params);
        });

        final createResult = bindingsLibrary.TCOD_context_new(params, out);
        final presentResult = bindingsLibrary.TCOD_context_present(
          context,
          console,
          ffi.nullptr,
        );
        bindingsLibrary.TCOD_context_delete(context);

        expect(createResult, bindings.TCOD_Error.TCOD_E_OK);
        expect(out.value.address, context.address);
        expect(presentResult, bindings.TCOD_Error.TCOD_E_OK);
        expect(
          lookedUpSymbols,
          equals(<String>[
            'TCOD_context_new',
            'TCOD_context_present',
            'TCOD_context_delete',
          ]),
        );
        expect(
          lookedUpSymbols,
          isNot(
            containsAll(<String>[
              'TCOD_context_new_',
              'TCOD_context_change_tileset',
              'TCOD_context_recommended_console_size',
              'TCOD_context_screen_pixel_to_tile_d',
              'TCOD_context_screen_pixel_to_tile_i',
              'TCOD_context_convert_event_coordinates',
              'TCOD_context_get_sdl_window',
              'TCOD_context_get_sdl_renderer',
              'TCOD_context_save_screenshot',
              'TCOD_viewport_new',
              'TCOD_viewport_delete',
            ]),
          ),
        );
      },
    );
  });
}

int _fakeContextNew(
  ffi.Pointer<bindings.TCOD_ContextParams> params,
  ffi.Pointer<ffi.Pointer<bindings.TCOD_Context>> out,
) {
  out.value = ffi.Pointer<bindings.TCOD_Context>.fromAddress(0x101);
  return bindings.TCOD_Error.TCOD_E_OK.value;
}

void _fakeContextDelete(ffi.Pointer<bindings.TCOD_Context> context) {}

int _fakeContextPresent(
  ffi.Pointer<bindings.TCOD_Context> context,
  ffi.Pointer<bindings.TCOD_Console> console,
  ffi.Pointer<bindings.TCOD_ViewportOptions> viewport,
) {
  return bindings.TCOD_Error.TCOD_E_OK.value;
}
