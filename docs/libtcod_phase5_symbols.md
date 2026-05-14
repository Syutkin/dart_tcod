# `libtcod` Phase 5 Symbol Inventory

This note records the raw binding surface owned by the first Phase 5 planning
tasks. It is intentionally narrow and exists to keep the future wrapper work
bound to a minimal, reviewable C API subset.

## P5-02: Minimal Context Inventory

`P5-02` is an inventory-only step for the first context slice:
`create/present/dispose`.

The goal of this note is to fix the exact raw symbols needed before adding
internal wrappers in `P5-05` and public context APIs in `P5-08`/`P5-09`.

### Required Symbols

#### Functions

- `TCOD_context_new`
- `TCOD_context_delete`
- `TCOD_context_present`

#### Types And Structs

- `TCOD_Context`
- `TCOD_ContextParams`

#### Signature Dependencies

- `TCOD_Console`
- `TCOD_Tileset`
- `TCOD_ViewportOptions`

#### Errors And Enums

- `TCOD_Error`
- `TCOD_renderer_t`

### `TCOD_ContextParams` Field Status

#### Actively Needed For The First Slice

- `columns`
- `rows`
- `console`
- `renderer_type`
- `tileset`
- `vsync`
- `sdl_window_flags`
- `window_title`
- `argc`
- `argv`
- `window_x`
- `window_y`
- `window_xy_defined`

#### Default To Zero Or `NULL` For Now

- `tcod_version`
- `cli_output`
- `cli_userdata`
- `pixel_width`
- `pixel_height`

`tcod_version` stays `0` for the first wrapper layer. Upstream
`context_init.c` replaces a zero version with `TCOD_COMPILEDVERSION`, so the
minimal Dart wrapper does not need to depend on that constant yet.

### Explicitly Deferred Symbols

These symbols are not owned by `P5-02` and must not be treated as part of the
minimal context inventory:

- `TCOD_context_new_`
- `TCOD_context_change_tileset`
- `TCOD_context_recommended_console_size`
- `TCOD_context_screen_pixel_to_tile_d`
- `TCOD_context_screen_pixel_to_tile_i`
- `TCOD_context_convert_event_coordinates`
- `TCOD_context_get_sdl_window`
- `TCOD_context_get_sdl_renderer`
- `TCOD_context_save_screenshot`
- `TCOD_viewport_new`
- `TCOD_viewport_delete`

The first `present` call is expected to pass `viewport == NULL`, so viewport
allocation helpers are deferred.

### Boundaries With Neighbor Tasks

- `TCOD_Console` and `TCOD_Tileset` are only included here because
  `TCOD_context_present` and `TCOD_ContextParams` reference them.
- Console creation, mutation, and disposal belong to `P5-03` and `P5-06`.
- Tileset loading and disposal belong to `P5-04` and `P5-07`.
- Future Dart wrappers should call only the top-level C functions above and
  must not depend on `TCOD_Context` vtable fields directly.

### Verification Rule

The matching unit test for `P5-02` should prove that `TcodBindings.fromLookup`
can serve this context slice with only:

- `TCOD_context_new`
- `TCOD_context_delete`
- `TCOD_context_present`

If a future change needs extra lookups for this slice, then this note and the
task breakdown should be updated in the same change set.

## P5-04: Minimal Tileset Loading Inventory

`P5-04` is an inventory-only step for the first tileset slice:
`load/dispose`.

The goal of this note is to fix the exact raw symbols needed before adding
internal wrappers in `P5-07` and the first public tileset API in `P5-11`.

### Required Symbols

#### Functions

- `TCOD_tileset_load`
- `TCOD_tileset_delete`

#### Types

- `TCOD_Tileset`

### Loading Contract

- The first Dart tileset wrapper should support only PNG tilesheet loading from
  an explicit filesystem path through `TCOD_tileset_load`.
- `filename` should be passed as a native C string.
- `columns`, `rows`, `n`, and `charmap` are part of the load-time input
  surface.
- `charmap` ownership is limited to the signature of `TCOD_tileset_load`;
  post-load remapping is outside this step.
- The first Dart tileset wrapper should use only the top-level
  `TCOD_tileset_load` and `TCOD_tileset_delete` functions and must not depend
  on `TCOD_Tileset` fields directly.

### Wrapper Contract

- Tilesets should be created only from an explicit PNG path, not from
  in-memory buffers or raw RGBA pixels.
- Tile grid metadata (`columns`, `rows`) and charmap should be passed as load
  arguments only and should not pull in extra raw helpers.
- Loading without a separate assign step is valid only through the charmap
  passed directly into `TCOD_tileset_load`.
- Tile width and height should not be queried with native getters in the first
  slice. If a future wrapper wants to retain them, that should be Dart-owned
  metadata.

### Explicitly Deferred Symbols

These symbols are not owned by `P5-04` and must not be treated as part of the
minimal tileset inventory:

- `TCOD_tileset_load_mem`
- `TCOD_tileset_load_raw`
- `TCOD_tileset_new`
- `TCOD_tileset_assign_tile`
- `TCOD_tileset_get_tile_width_`
- `TCOD_tileset_get_tile_height_`
- `TCOD_tileset_get_tile`
- `TCOD_tileset_get_tile_`
- `TCOD_tileset_set_tile_`
- `TCOD_tileset_observer_new`
- `TCOD_tileset_observer_delete`
- `TCOD_tileset_notify_tile_changed`
- `TCOD_tileset_reserve`
- `TCOD_tileset_load_fallback_font_`
- `TCOD_load_bdf`
- `TCOD_load_bdf_memory`
- `TCOD_load_truetype_font_`
- `TCOD_tileset_load_truetype_`
- `TCOD_get_default_tileset`
- `TCOD_set_default_tileset`

### Boundaries With Neighbor Tasks

- `P5-04` owns only the tileset loading inventory for the first wrapper slice.
- `P5-02` still owns context-side use of `TCOD_Tileset` through
  `TCOD_ContextParams`.
- `P5-07` will own the concrete internal native wrapper for load and dispose.
- Public charmap abstractions, tileset metadata value types, fallback fonts,
  and runtime tileset mutation remain outside this step.

### Verification Rule

The matching unit test for `P5-04` should prove that `TcodBindings.fromLookup`
can serve this tileset slice with only:

- `TCOD_tileset_load`
- `TCOD_tileset_delete`

If a future change needs extra lookups for this slice, then this note and the
task breakdown should be updated in the same change set.

## Phase 5 Tileset Safe-Core Expansion

The first tileset slice started with file-based PNG load/dispose only. The
safe-core expansion now owns the remaining public-safe tileset symbols while
leaving raw/internal observer and SDL surface rendering APIs deferred.

### Additional Owned Symbols

- `TCOD_tileset_new`
- `TCOD_tileset_get_tile_width_`
- `TCOD_tileset_get_tile_height_`
- `TCOD_tileset_get_tile_`
- `TCOD_tileset_set_tile_`
- `TCOD_tileset_load_mem`
- `TCOD_tileset_load_raw`
- `TCOD_tileset_assign_tile`
- `TCOD_tileset_load_fallback_font_`
- `TCOD_load_truetype_font_`
- `TCOD_get_default_tileset`
- `TCOD_set_default_tileset`

### Safe Dart Surface

- `TcodRgbaColor` represents `TCOD_ColorRGBA` for tileset pixels. `TcodColor`
  remains RGB-only for `TCOD_color_t` and `TCOD_ColorRGB` APIs.
- `TcodTileset.create` creates blank owned tilesets with explicit tile pixel
  dimensions.
- `loadTilesheetFromMemory`, `loadRaw`, `loadFallbackFont`, and `loadTrueType`
  all return owned `TcodTileset` wrappers.
- `getTile`, `getTileInto`, and `setTile` use copied row-major
  `List<TcodRgbaColor>` buffers. Raw tile pointers do not escape.
- `defaultTileset` returns a new owned wrapper for libtcod's retained global
  reference. `setDefaultTileset` borrows the provided wrapper; callers still own
  and dispose their wrapper normally.

### Still Deferred

- `TCOD_tileset_observer_new`
- `TCOD_tileset_observer_delete`
- `TCOD_tileset_notify_tile_changed`
- `TCOD_tileset_reserve`
- `TCOD_tileset_render_to_surface`
- `TCOD_load_bdf`
- `TCOD_load_bdf_memory`
- `TCOD_tileset_load_truetype_`

Observer, reserve, notify, and SDL surface rendering functions remain out of
the safe public wrapper layer because upstream documents them as internal or
raw rendering details. `TCOD_tileset_load_truetype_` mutates the global default
tileset, so the public owned wrapper uses `TCOD_load_truetype_font_` instead.

## Phase 5 Color Safe-Core Expansion

The color expansion owns the safe public `TCOD_color_*` value APIs while keeping
both Dart color types immutable and pointer-free.

### Additional Owned Symbols

- `TCOD_color_HSV`
- `TCOD_color_add`
- `TCOD_color_subtract`
- `TCOD_color_multiply`
- `TCOD_color_multiply_scalar`
- `TCOD_color_lerp`
- `TCOD_color_get_HSV`
- `TCOD_color_set_HSV`
- `TCOD_color_get_hue`
- `TCOD_color_set_hue`
- `TCOD_color_get_saturation`
- `TCOD_color_set_saturation`
- `TCOD_color_get_value`
- `TCOD_color_set_value`
- `TCOD_color_shift_hue`
- `TCOD_color_scale_HSV`
- `TCOD_color_gen_map`

### Safe Dart Surface

- `TcodColor` remains the RGB value type for `TCOD_color_t` and
  `TCOD_ColorRGB`.
- Native pointer-mutating HSV helpers are exposed as non-mutating Dart methods
  that return new `TcodColor` values.
- `TcodRgbaColor.alphaBlend` is implemented in Dart, because
  `TCOD_color_alpha_blend` is declared by the vendored headers but is not
  exported by the vendored shared library.
- `TcodColor.generateMap` returns only the initialized gradient range from
  index `0` through the final key index.

## P5-03: Minimal Console Inventory

`P5-03` is an inventory-only step for the first console slice:
`create/dispose/clear/setChar/setForeground/setBackground/putCharEx`.

The goal of this note is to fix the exact raw symbols needed before adding
internal wrappers in `P5-06` and the first public console API in `P5-10` and
`P5-12`.

### Required Symbols

#### Functions

- `TCOD_console_new`
- `TCOD_console_delete`
- `TCOD_console_clear`
- `TCOD_console_put_rgb`

#### Types And Structs

- `TCOD_Console`

#### Color Dependency

- `TCOD_color_t` as the console color struct alias used by pointer arguments

#### Enum Dependency

- `TCOD_bkgnd_flag_t`

### Wrapper Contract

- The first Dart console wrapper should use only the top-level
  `TCOD_console_*` functions above.
- It must not read `TCOD_Console` fields directly, even though the struct
  layout is available in bindings.
- `width` and `height` should be stored in the Dart wrapper from constructor
  arguments rather than queried with native getters.
- `setChar`, `setForeground`, `setBackground`, and `putCharEx` should all
  route through `TCOD_console_put_rgb`.
- `setChar` should pass `ch` with `fg == NULL` and `bg == NULL`.
- `setForeground` should pass `ch == 0` with `fg != NULL` and `bg == NULL`.
- `setBackground` should pass `ch == 0` with `fg == NULL`, `bg != NULL`, and
  `TCOD_BKGND_SET`.
- `putCharEx` should pass `ch`, `fg`, and `bg` together with `TCOD_BKGND_SET`.
- `clear` should rely on the default white-on-black state established by
  `TCOD_console_new`.
- Colors should be passed as raw `TCOD_color_t` values only; `TCOD_color_*`
  helper functions are not part of this inventory.

### Explicitly Deferred Symbols

These symbols are not owned by `P5-03` and must not be treated as part of the
minimal console inventory:

- `TCOD_console_get_width`
- `TCOD_console_get_height`
- `TCOD_console_set_default_foreground`
- `TCOD_console_set_default_background`
- `TCOD_console_put_char`
- `TCOD_console_get_char`
- `TCOD_console_get_char_foreground`
- `TCOD_console_get_char_background`
- `TCOD_console_get_default_foreground`
- `TCOD_console_get_default_background`
- `TCOD_console_set_background_flag`
- `TCOD_console_get_background_flag`
- `TCOD_console_set_alignment`
- `TCOD_console_get_alignment`
- `TCOD_console_blit`
- `TCOD_console_blit_key_color`
- `TCOD_console_rect`
- `TCOD_console_hline`
- `TCOD_console_vline`
- `TCOD_console_set_default_background_wrapper`
- `TCOD_console_set_default_foreground_wrapper`
- `TCOD_console_set_char_background_wrapper`
- `TCOD_console_set_char_foreground_wrapper`
- `TCOD_console_put_char_ex_wrapper`
- `TCOD_console_set_char`
- `TCOD_console_set_char_foreground`
- `TCOD_console_set_char_background`
- `TCOD_console_put_char_ex`
- `TCOD_ConsoleTile` as a direct wrapper dependency

### Boundaries With Neighbor Tasks

- `P5-03` owns only console allocation and mutation inventory.
- `P5-02` still owns `TCOD_Console` as a context-side signature dependency.
- `P5-04` and `P5-07` own tileset-specific symbols.
- Public color value types are still deferred beyond this step.

### Verification Rule

The matching unit test for `P5-03` should prove that `TcodBindings.fromLookup`
can serve this console slice with only:

- `TCOD_console_new`
- `TCOD_console_delete`
- `TCOD_console_clear`
- `TCOD_console_put_rgb`

If a future change needs extra lookups for this slice, then this note and the
task breakdown should be updated in the same change set.
