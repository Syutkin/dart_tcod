import 'dart:io';

import 'package:test/test.dart';

void main() {
  group('P3 raw binding surface', () {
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
  });
}
