import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:test/test.dart';

void main() {
  group('P3 raw binding surface', () {
    test('excludes unavailable functions and no-ops', () {
      final source = File('lib/src/bindings/tcod.g.dart').readAsStringSync();
      for (final name in const [
        'TCOD_color_alpha_blend',
        'TCOD_console_resize_',
        'TCOD_context_new_',
        'TCOD_tileset_notify_tile_changed',
        'TCOD_tileset_observer_delete',
        'TCOD_tileset_observer_new',
        'TCOD_tileset_reserve',
        'TCOD_sys_startup',
        'TCOD_console_disable_keyboard_repeat',
        'TCOD_console_set_keyboard_repeat',
        'TCOD_console_set_dirty',
        'TCOD_heightmap_islandify',
        'TCOD_mouse_includes_touch',
      ]) {
        expect(source, isNot(contains("'$name'")), reason: name);
      }
    });

    test('excludes deprecated libtcod language binding helpers', () {
      final generatedBindings = File(
        'lib/src/bindings/tcod.g.dart',
      ).readAsStringSync();

      const excludedSymbols = <String>[
        '_wrapper',
        'colornum_t',
        'TCOD_console_fill_background',
        'TCOD_console_fill_foreground',
        'TCOD_console_fill_char',
        'TCOD_console_double_hline',
        'TCOD_console_double_vline',
        'TCOD_console_print_double_frame',
        'TCOD_console_print_return_string',
        'TCOD_sys_get_current_resolution_x',
        'TCOD_sys_get_current_resolution_y',
      ];

      for (final symbol in excludedSymbols) {
        expect(generatedBindings, isNot(contains(symbol)), reason: symbol);
      }
    });

    test('excludes the retired libtcod pathfinder API', () {
      final source = File('lib/src/bindings/tcod.g.dart').readAsStringSync();
      expect(source, isNot(contains('TCOD_pf_')));
      expect(source, isNot(contains('TCOD_Pathfinder')));
    });

    test('keeps RGB drawing and excludes deprecated drawing helpers', () {
      final source = File('lib/src/bindings/tcod.g.dart').readAsStringSync();
      expect(source, contains("'TCOD_console_draw_rect_rgb'"));
      for (final symbol in const [
        'TCOD_console_rect',
        'TCOD_console_hline',
        'TCOD_console_vline',
      ]) {
        expect(source, isNot(contains("'$symbol'")), reason: symbol);
      }
    });

    test('keeps representative owned libtcod and SDL event symbols', () {
      final generatedBindings = File(
        'lib/src/bindings/tcod.g.dart',
      ).readAsStringSync();

      const requiredSymbols = <String>[
        'TCOD_color_HSV',
        'TCOD_console_new',
        'TCOD_context_convert_event_coordinates',
        'TCOD_image_new',
        'TCOD_map_new',
        'TCOD_path_new_using_map',
        'TCOD_random_new',
        'SDL_PollEvent',
        'final class SDL_Event extends ffi.Union',
      ];

      for (final symbol in requiredSymbols) {
        expect(generatedBindings, contains(symbol), reason: symbol);
      }
    });

    test('pins reviewed raw function signatures', () {
      final generatedBindings = File(
        'lib/src/bindings/tcod.g.dart',
      ).readAsStringSync();

      const requiredSignatures = <String>[
        'TCOD_Error TCOD_context_new(',
        'ffi.Pointer<TCOD_Console> TCOD_console_new(',
        'ffi.Pointer<TCOD_Tileset> TCOD_tileset_load(',
        'ffi.Pointer<TCOD_Map> TCOD_map_new(',
        'TCOD_path_t TCOD_path_new_using_map(',
        'bool SDL_PollEvent(ffi.Pointer<SDL_Event> event)',
      ];

      for (final signature in requiredSignatures) {
        expect(generatedBindings, contains(signature), reason: signature);
      }
    });

    test('pins reviewed raw type mappings', () {
      final generatedBindings = File(
        'lib/src/bindings/tcod.g.dart',
      ).readAsStringSync();

      expect(
        generatedBindings,
        contains('typedef TCOD_color_t = TCOD_ColorRGB;'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_Event extends ffi.Union'),
      );
      expect(
        generatedBindings,
        contains('typedef SDL_WindowFlags = ffi.Uint64;'),
      );
      expect(ffi.sizeOf<bindings.TCOD_ColorRGB>(), 3);
      expect(ffi.sizeOf<bindings.TCOD_ColorRGBA>(), 4);
      expect(bindings.TCOD_Error.TCOD_E_OK.value, 0);
      expect(bindings.TCOD_Error.TCOD_E_INVALID_ARGUMENT.value, -2);
      expect(bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET.value, 1);
      expect(bindings.SDL_WINDOW_FULLSCREEN, 1);
      expect(bindings.SDL_WINDOW_RESIZABLE, 32);
    });
  });
}
