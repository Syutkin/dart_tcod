# `libtcod` Phase 11 Symbol Inventory

This note records the raw binding surface owned by Phase 11. The phase was
intentionally narrowed to the Image subsystem instead of opening the broader
miscellaneous `libtcod` surface at once.

The public wrapper owns `TCOD_Image*` resources, keeps raw image pointers
internal, and exposes a direct Dart API for image creation, file I/O, pixel
access, transforms, transparency, and console blitting.

## P11-02/P11-03: Selected Subsystem

Phase 11 selected Image as the first follow-up subsystem after pathfinding.

Explicitly not part of this phase:

- BSP, which moved to Phase 12.
- Noise, which moved to Phase 13.
- Heightmap, which moved to Phase 14.
- Raw `TCOD_line_*` state/callback APIs. Dart exposes
  `TcodLine.bresenham(...)` as a pure Dart helper instead.
- Parser, zip, mouse, system, and other miscellaneous legacy APIs.

## P11-04/P11-06: Image Inventory

### Required Lifecycle And Constructors

- `TCOD_image_new`
- `TCOD_image_load`
- `TCOD_image_from_console`
- `TCOD_image_refresh_console`
- `TCOD_image_delete`

### Required Pixel And Query Functions

- `TCOD_image_get_size`
- `TCOD_image_get_pixel`
- `TCOD_image_get_mipmap_pixel`
- `TCOD_image_get_alpha`
- `TCOD_image_put_pixel`
- `TCOD_image_set_key_color`
- `TCOD_image_is_pixel_transparent`

### Required Transform Functions

- `TCOD_image_clear`
- `TCOD_image_invert`
- `TCOD_image_hflip`
- `TCOD_image_rotate90`
- `TCOD_image_vflip`
- `TCOD_image_scale`

### Required File I/O And Blit Functions

- `TCOD_image_save`
- `TCOD_image_blit`
- `TCOD_image_blit_rect`
- `TCOD_image_blit_2x`

### Required Types And Enums

- `TCOD_Image`
- `TCOD_Console`
- `TCOD_color_t`
- `TCOD_bkgnd_flag_t`

## Public Wrapper Shape

- `TcodImage.create(...)` owns a new `TCOD_Image*` from `TCOD_image_new`.
- `TcodImage.load(...)` owns a loaded `TCOD_Image*` from `TCOD_image_load`.
- `TcodImage.fromConsole(...)` owns a snapshot from
  `TCOD_image_from_console`.
- `TcodImage.refreshFromConsole(...)` updates an existing image through
  `TCOD_image_refresh_console`.
- `TcodImage.dispose()` releases the native image with `TCOD_image_delete`.
- `TcodImage.size` maps to `TCOD_image_get_size`.
- `TcodImage.getPixel(...)`, `getMipmapPixel(...)`, `getAlpha(...)`,
  `putPixel(...)`, `setKeyColor(...)`, and `isPixelTransparent(...)` map to
  the native pixel and transparency calls.
- `TcodImage.clear(...)`, `invert()`, `flipHorizontal()`, `rotate90(...)`,
  `flipVertical()`, and `scale(...)` map to the native transform calls.
- `TcodImage.save(...)` maps to `TCOD_image_save`.
- `TcodImage.blit(...)` and `TcodImage.blitRect(...)` map to the native console
  blit calls.
- `TcodImage.blit2x(...)` maps to `TCOD_image_blit_2x` for native
  semigraphic image blitting.

## Ownership And Validation Rules

- `TcodImage` owns only its `TCOD_Image*`.
- Destination consoles passed to blit methods are borrowed dependencies and
  must remain alive for the call.
- `TcodImage.fromConsole(...)` borrows the source console only for the
  constructor call; the resulting image owns its separate native image.
- File paths are marshalled as UTF-8 strings.
- Image and console pointers are checked for null before FFI calls.
- Public methods reject use-after-dispose before native calls.
- Width, height, coordinates, source rectangles, scale factors, and alpha
  values are validated in Dart before routing to native calls.

## Explicitly Not Public In This Phase

The following generated surfaces are intentionally outside Phase 11:

- Raw `TCOD_Image*` pointer exposure.
- Direct access to any internal image pixel buffer, if exposed by generated
  structs in the future.
- Raw SDL surface or renderer APIs involved in image loading/rendering.
- Callback-based or global-state line APIs:
  - `TCOD_line_init`
  - `TCOD_line_step`
  - `TCOD_line`
  - `TCOD_line_init_mt`
  - `TCOD_line_step_mt`
  - `TCOD_line_mt`

`TcodLine.bresenham(...)` remains pure Dart because it is deterministic,
allocation-free for callers, and avoids callback/lifecycle questions.

## Follow-Up Note: `blit2x`

`TCOD_image_blit_2x` was added after the initial image wrapper slice as
`TcodImage.blit2x(...)`. It is still recorded here because Phase 11 owns the
Image subsystem and the TODO now treats `P11-08` as completed Image work.

`TcodConsole.drawSemigraphics(...)` is a later Dart convenience built on top of
`TcodImage.blit2x(...)`; it is not a raw Phase 11 symbol.

## Verification Rule

The matching image symbol inventory test should prove that
`TcodBindings.fromLookup` can serve the selected Image subset with only:

- `TCOD_image_new`
- `TCOD_image_load`
- `TCOD_image_from_console`
- `TCOD_image_refresh_console`
- `TCOD_image_delete`
- `TCOD_image_clear`
- `TCOD_image_invert`
- `TCOD_image_hflip`
- `TCOD_image_rotate90`
- `TCOD_image_vflip`
- `TCOD_image_scale`
- `TCOD_image_save`
- `TCOD_image_get_size`
- `TCOD_image_get_pixel`
- `TCOD_image_get_mipmap_pixel`
- `TCOD_image_get_alpha`
- `TCOD_image_put_pixel`
- `TCOD_image_set_key_color`
- `TCOD_image_is_pixel_transparent`
- `TCOD_image_blit`
- `TCOD_image_blit_rect`
- `TCOD_image_blit_2x`

If a future Image change needs extra raw symbols, this note and the public API
inventory should be updated in the same change set.
