# `libtcod` Phase 7 Symbol Inventory

This note records the raw binding surface owned by Phase 7: color helpers,
UTF-8 console text printing, wrapped text height, and simple RGB rectangle and
frame drawing.

Phase 7 deliberately did not expose the broad legacy console printing surface.
The public Dart API favors explicit Dart strings, explicit colors, and
non-varargs native calls.

## P7-02/P7-03: Text And Drawing Inventory

### Required Console Functions

- `TCOD_console_printn`
- `TCOD_console_printn_rect`
- `TCOD_console_get_height_rect_n`
- `TCOD_console_draw_rect_rgb`
- `TCOD_console_draw_frame_rgb`

### Required Console Types And Enums

- `TCOD_Console`
- `TCOD_alignment_t`
- `TCOD_bkgnd_flag_t`
- `TCOD_color_t`

### Public Wrapper Shape

- `TcodConsole.print(...)` maps to `TCOD_console_printn`.
- `TcodConsole.printRect(...)` maps to `TCOD_console_printn_rect`.
- `TcodConsole.getHeightRect(...)` maps to `TCOD_console_get_height_rect_n`.
- `TcodConsole.drawRect(...)` maps to `TCOD_console_draw_rect_rgb`.
- `TcodConsole.drawFrame(...)` maps to `TCOD_console_draw_frame_rgb`.
- `TcodFrameDecoration` is a Dart value helper for the 9-character frame
  decoration string expected by `TCOD_console_draw_frame_rgb`.
- Frame titles are drawn by composing `TCOD_console_draw_frame_rgb` with
  `TCOD_console_printn`; raw print-frame functions are not exposed.

## P7-04: Color Inventory

### Required Color Functions

- `TCOD_color_HSV`
- `TCOD_color_add`
- `TCOD_color_subtract`
- `TCOD_color_multiply`
- `TCOD_color_multiply_scalar`
- `TCOD_color_lerp`
- `TCOD_color_get_HSV`
- `TCOD_color_get_hue`
- `TCOD_color_get_saturation`
- `TCOD_color_get_value`
- `TCOD_color_set_HSV`
- `TCOD_color_set_hue`
- `TCOD_color_set_saturation`
- `TCOD_color_set_value`
- `TCOD_color_shift_hue`
- `TCOD_color_scale_HSV`
- `TCOD_color_gen_map`

### Public Wrapper Shape

- `TcodColor` is the public RGB value type.
- `TcodRgbaColor` is a Dart RGBA value type used where alpha is useful.
- Packed hex helpers are pure Dart and do not require native calls.
- HSV construction, mutation, interpolation, and color-map generation use the
  native `TCOD_color_*` helpers listed above.
- `TcodRgbaColor.alphaBlend(...)` is pure Dart and does not use libtcod.

## Explicitly Not Public In This Phase

The following symbols are generated but were intentionally not part of the
Phase 7 public wrapper surface:

- C varargs formatting APIs:
  - `TCOD_console_printf`
  - `TCOD_console_printf_ex`
  - `TCOD_console_printf_rect`
  - `TCOD_console_printf_rect_ex`
  - `TCOD_console_printf_frame`
  - `TCOD_console_vprintf`
  - `TCOD_console_vprintf_rect`
- Legacy format-string APIs:
  - `TCOD_console_print`
  - `TCOD_console_print_ex`
  - `TCOD_console_print_rect`
  - `TCOD_console_print_rect_ex`
  - `TCOD_console_print_frame`
  - `TCOD_console_get_height_rect`
  - `TCOD_console_get_height_rect_fmt`
- Deprecated UTF variants:
  - `TCOD_console_print_utf`
  - `TCOD_console_print_ex_utf`
  - `TCOD_console_print_rect_utf`
  - `TCOD_console_print_rect_ex_utf`
  - `TCOD_console_get_height_rect_utf`
- Legacy frame helpers:
  - `TCOD_console_printn_frame`
  - `TCOD_console_print_double_frame`
- Width-only text height helper:
  - `TCOD_console_get_height_rect_wn`

The C formatting and varargs functions are a poor Dart API fit. Dart callers
should pass already formatted strings to `TcodConsole.print(...)` or
`TcodConsole.printRect(...)`.

`TCOD_console_printn_frame` and `TCOD_console_print_double_frame` remain
excluded because `TcodConsole.drawFrame(...)` already exposes the explicit RGB
frame path and composes title drawing with `TcodConsole.print(...)`.

## Later Follow-Ups

These console helpers were added outside the original Phase 7 text/color
slice:

- `TcodConsole.getChar(...)`
- `TcodConsole.getForeground(...)`
- `TcodConsole.getBackground(...)`
- `TcodConsole.rect(...)`
- `TcodConsole.hLine(...)`
- `TcodConsole.vLine(...)`
- `TcodConsole.blit(...)`
- `TcodConsole.blitWithKeyColor(...)`
- `TcodImage.blit2x(...)`
- `TcodConsole.drawSemigraphics(...)`

They should be tracked in the public API inventory, but they should not be
treated as required Phase 7 symbols.

## Verification Rule

The matching unit and smoke coverage for Phase 7 should prove that
`TcodBindings.fromLookup` can serve the selected color/text subset and that
public wrappers route through:

- the selected `TCOD_color_*` functions;
- `TCOD_console_printn`;
- `TCOD_console_printn_rect`;
- `TCOD_console_get_height_rect_n`;
- `TCOD_console_draw_rect_rgb`;
- `TCOD_console_draw_frame_rgb`.

If a future change exposes more legacy text or color symbols, this note and the
public API inventory should be updated in the same change set.
