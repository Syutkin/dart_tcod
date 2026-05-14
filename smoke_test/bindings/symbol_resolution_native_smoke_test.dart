import 'dart:ffi' as ffi;

import 'package:test/test.dart';

import '../support/native_smoke_support.dart';

const _implementedNativeSymbols = <String>[
  'TCOD_clear_error',
  'TCOD_get_error',
  'TCOD_color_HSV',
  'TCOD_color_add',
  'TCOD_color_subtract',
  'TCOD_color_multiply',
  'TCOD_color_multiply_scalar',
  'TCOD_color_lerp',
  'TCOD_color_get_HSV',
  'TCOD_color_get_hue',
  'TCOD_color_get_saturation',
  'TCOD_color_get_value',
  'TCOD_color_set_HSV',
  'TCOD_color_set_hue',
  'TCOD_color_set_saturation',
  'TCOD_color_set_value',
  'TCOD_color_shift_hue',
  'TCOD_color_scale_HSV',
  'TCOD_color_gen_map',
  'TCOD_console_new',
  'TCOD_console_delete',
  'TCOD_console_clear',
  'TCOD_console_put_rgb',
  'TCOD_console_printn',
  'TCOD_console_printn_rect',
  'TCOD_console_get_height_rect_n',
  'TCOD_console_draw_rect_rgb',
  'TCOD_console_draw_frame_rgb',
  'TCOD_console_blit',
  'TCOD_console_blit_key_color',
  'TCOD_context_new',
  'TCOD_context_delete',
  'TCOD_context_present',
  'TCOD_context_recommended_console_size',
  'TCOD_context_get_sdl_window',
  'TCOD_context_convert_event_coordinates',
  'TCOD_pf_new',
  'TCOD_pf_delete',
  'TCOD_pf_set_distance_pointer',
  'TCOD_pf_set_graph2d_pointer',
  'TCOD_pf_set_traversal_pointer',
  'TCOD_pf_recompile',
  'TCOD_pf_compute',
  'TCOD_pf_compute_step',
  'TCOD_path_new_using_map',
  'TCOD_path_delete',
  'TCOD_path_compute',
  'TCOD_path_is_empty',
  'TCOD_path_size',
  'TCOD_path_get',
  'TCOD_path_get_origin',
  'TCOD_path_get_destination',
  'TCOD_path_walk',
  'TCOD_path_reverse',
  'TCOD_tileset_new',
  'TCOD_tileset_load',
  'TCOD_tileset_load_mem',
  'TCOD_tileset_load_raw',
  'TCOD_tileset_load_fallback_font_',
  'TCOD_load_truetype_font_',
  'TCOD_tileset_delete',
  'TCOD_tileset_get_tile_width_',
  'TCOD_tileset_get_tile_height_',
  'TCOD_tileset_get_tile_',
  'TCOD_tileset_get_tile',
  'TCOD_tileset_set_tile_',
  'TCOD_tileset_assign_tile',
  'TCOD_get_default_tileset',
  'TCOD_set_default_tileset',
  'TCOD_image_new',
  'TCOD_image_load',
  'TCOD_image_from_console',
  'TCOD_image_refresh_console',
  'TCOD_image_delete',
  'TCOD_image_clear',
  'TCOD_image_invert',
  'TCOD_image_hflip',
  'TCOD_image_rotate90',
  'TCOD_image_vflip',
  'TCOD_image_scale',
  'TCOD_image_save',
  'TCOD_image_get_size',
  'TCOD_image_get_pixel',
  'TCOD_image_get_mipmap_pixel',
  'TCOD_image_get_alpha',
  'TCOD_image_put_pixel',
  'TCOD_image_set_key_color',
  'TCOD_image_is_pixel_transparent',
  'TCOD_image_blit',
  'TCOD_image_blit_rect',
  'TCOD_map_new',
  'TCOD_map_delete',
  'TCOD_map_clear',
  'TCOD_map_copy',
  'TCOD_map_set_properties',
  'TCOD_map_compute_fov',
  'TCOD_map_is_in_fov',
  'TCOD_map_set_in_fov',
  'TCOD_map_is_transparent',
  'TCOD_map_is_walkable',
  'TCOD_random_new',
  'TCOD_random_new_from_seed',
  'TCOD_random_set_distribution',
  'TCOD_random_delete',
  'TCOD_random_get_int',
  'TCOD_random_get_double',
  'SDL_PumpEvents',
  'SDL_PollEvent',
  'SDL_WaitEvent',
  'SDL_WaitEventTimeout',
  'SDL_GetWindowFlags',
  'SDL_SetWindowBordered',
  'SDL_SetWindowFullscreen',
  'SDL_SetWindowResizable',
  'SDL_SetWindowMouseGrab',
  'SDL_ShowWindow',
  'SDL_HideWindow',
  'SDL_MaximizeWindow',
  'SDL_MinimizeWindow',
  'SDL_RestoreWindow',
];

void main() {
  group(
    'native symbol resolution smoke',
    skip: nativeSmokeEnabled ? false : nativeSmokeSkipMessage,
    () {
      test('resolves implemented native symbols', () {
        final environment = resolveSmokeEnvironment();
        final libraries = _openSymbolResolutionLibraries(environment);

        for (final symbolName in _implementedNativeSymbols) {
          final symbol = _lookupSymbol(libraries, symbolName);

          expect(symbol.address, isNonZero, reason: symbolName);
        }
      });
    },
  );
}

List<ffi.DynamicLibrary> _openSymbolResolutionLibraries(
  SmokeEnvironment environment,
) {
  final libraries = <ffi.DynamicLibrary>[
    ffi.DynamicLibrary.open(environment.host.packagedLibraryPath),
  ];

  libraries.add(
    ffi.DynamicLibrary.open(_packagedSdlLibraryPath(environment.host)),
  );

  return libraries;
}

String _packagedSdlLibraryPath(SmokeHost host) {
  final fileName = switch (host.platform.name) {
    'linux' => 'libSDL3.so.0',
    'macos' => 'libSDL3.dylib',
    'windows' => 'SDL3.dll',
    final platform => throw UnsupportedError(
      'Unsupported smoke platform: $platform',
    ),
  };
  return host.packagedLibraryUri
      .resolve(fileName)
      .toFilePath(windows: host.platform.name == 'windows');
}

ffi.Pointer<ffi.NativeFunction<ffi.Void Function()>> _lookupSymbol(
  List<ffi.DynamicLibrary> libraries,
  String symbolName,
) {
  Object? lastError;
  for (final library in libraries) {
    try {
      return library.lookup<ffi.NativeFunction<ffi.Void Function()>>(
        symbolName,
      );
    } on Object catch (error) {
      lastError = error;
    }
  }

  throw StateError('Failed to resolve native symbol "$symbolName": $lastError');
}
