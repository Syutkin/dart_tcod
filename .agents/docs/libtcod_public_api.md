# `libtcod` Public API Coverage

This document tracks non-deprecated callable `libtcod` public API surface and
whether each public Dart wrapper is implemented in `dart_tcod`.

Inventory rules:

- Entries use future Dart wrapper names with inline raw mapping.
- `[x]` entries are implemented public wrapper surface.
- `[ ]` entries are remaining public wrapper surface.
- Deprecated callables and generated bridge helpers such as `*_wrapper` are
  intentionally omitted.
- Destructor-only functions are usually omitted because wrapper disposal is
  handled by owned resource types rather than one-to-one public API methods.

Future public wrapper decisions should follow the ownership rules in
`doc/wrapper_ownership.md`.

## Runtime / Errors / Strings / Library / Logging

- [x] `TcodException` -> Dart-only exception base
- [x] `TcodLoadException` -> Dart-only dynamic library load failure
- [x] `TcodDisposedException` -> Dart-only owned resource lifecycle guard
- [x] `TcodNativeException` -> `TCOD_get_error`
- [x] `TcodRuntime.configure(...)` -> Dart-only default `libtcod` and SDL3 runtime configuration
- [ ] `TcodString.duplicate(...)` -> `TCOD_strdup`
- [ ] `TcodString.compareIgnoreCase(...)` -> `TCOD_strcasecmp`
- [ ] `TcodString.compareIgnoreCaseN(...)` -> `TCOD_strncasecmp`
- [ ] `TcodError.message` -> `TCOD_get_error`
- [ ] `TcodError.set(...)` -> `TCOD_set_error`
- [ ] `TcodError.setFormat(...)` -> `TCOD_set_errorf`
- [ ] `TcodError.clear()` -> `TCOD_clear_error`
- [ ] `TcodDynamicLibrary.load(...)` -> `TCOD_load_library`
- [ ] `TcodDynamicLibrary.close()` -> `TCOD_close_library`
- [ ] `TcodDynamicLibrary.getFunctionAddress(...)` -> `TCOD_get_function_address`
- [ ] `TcodLog.setCallback(...)` -> `TCOD_set_log_callback`
- [ ] `TcodLog.setLevel(...)` -> `TCOD_set_log_level`
- [ ] `TcodLog.verbose(...)` -> `TCOD_log_verbose_`
- [ ] `TcodLog.verboseFormat(...)` -> `TCOD_log_verbose_fmt_`

## Color

- [x] `TcodColor(...)` -> Dart RGB value type
- [x] `TcodColor.fromHex(...)` -> Dart packed `0xRRGGBB` conversion
- [x] `TcodColor.hexValue` -> Dart packed `0xRRGGBB` conversion
- [x] `TcodRgbaColor(...)` -> Dart RGBA value type
- [x] `TcodRgbaColor.fromColor(...)` -> Dart RGB-to-RGBA conversion
- [x] `TcodColor.fromHsv(...)` -> `TCOD_color_HSV`
- [x] `TcodColor.add(...)` -> `TCOD_color_add`
- [x] `TcodColor.subtract(...)` -> `TCOD_color_subtract`
- [x] `TcodColor.multiply(...)` -> `TCOD_color_multiply`
- [x] `TcodColor.multiplyScalar(...)` -> `TCOD_color_multiply_scalar`
- [x] `TcodColor.lerp(...)` -> `TCOD_color_lerp`
- [x] `TcodRgbaColor.alphaBlend(...)` -> pure Dart RGBA alpha blend
- [x] `TcodColor.hsvValues(...)` -> `TCOD_color_get_HSV`
- [x] `TcodColor.setHsv(...)` -> `TCOD_color_set_HSV`
- [x] `TcodColor.hue` -> `TCOD_color_get_hue`
- [x] `TcodColor.setHue(...)` -> `TCOD_color_set_hue`
- [x] `TcodColor.saturation` -> `TCOD_color_get_saturation`
- [x] `TcodColor.setSaturation(...)` -> `TCOD_color_set_saturation`
- [x] `TcodColor.value` -> `TCOD_color_get_value`
- [x] `TcodColor.setValue(...)` -> `TCOD_color_set_value`
- [x] `TcodColor.shiftHue(...)` -> `TCOD_color_shift_hue`
- [x] `TcodColor.scaleHsv(...)` -> `TCOD_color_scale_HSV`
- [x] `TcodColor.generateMap(...)` -> `TCOD_color_gen_map`

## Context / Events / Renderer

### Context

- [x] `TcodContext.create(...)` -> `TCOD_context_new`
- [x] `TcodContext.present(...)` -> `TCOD_context_present`
- [x] `TcodContext.pollEvent()` -> `SDL_PollEvent`
- [x] `TcodContext.waitForEvent(...)` -> `SDL_WaitEvent`,
  `SDL_WaitEventTimeout`
- [x] `TcodContext.events(...)` -> Dart-only stream helper over
  `TcodContext.waitForEvent(...)`
- [x] Context mouse event coordinate conversion ->
  `TCOD_context_convert_event_coordinates`
- [x] `TcodContext.dispose()` -> `TCOD_context_delete`
- [x] `TcodContextOptions` -> `TCOD_ContextParams`
- [x] `TcodContextOptions.fullscreen` -> `SDL_WINDOW_FULLSCREEN`
- [x] `TcodContextOptions.resizable` -> `SDL_WINDOW_RESIZABLE`
- [x] `TcodContextOptions.highPixelDensity` ->
  `SDL_WINDOW_HIGH_PIXEL_DENSITY` / Python `SDL_WINDOW_ALLOW_HIGHDPI`
- [x] `TcodContextOptions.borderless` -> `SDL_WINDOW_BORDERLESS`
- [x] `TcodContextOptions.hidden` -> `SDL_WINDOW_HIDDEN`
- [x] `TcodContextOptions.inputGrabbed` ->
  Python `SDL_WINDOW_INPUT_GRABBED`
- [x] `TcodContextOptions.maximized` -> `SDL_WINDOW_MAXIMIZED`
- [x] `TcodContextOptions.minimized` -> `SDL_WINDOW_MINIMIZED`
- [x] `TcodContextOptions.copyWith(...)` -> Dart-only value helper
- [x] `TcodViewportOptions` -> `TCOD_ViewportOptions`
- [x] `TcodRendererType` -> `TCOD_renderer_t`
- [x] `TcodContext.recommendedConsoleSize(...)` ->
  `TCOD_context_recommended_console_size`
- [x] `TcodContext.isFullscreen` -> `SDL_GetWindowFlags`
- [x] `TcodContext.setFullscreen(...)` -> `SDL_SetWindowFullscreen`
- [x] `TcodContext.isResizable` -> `SDL_GetWindowFlags`
- [x] `TcodContext.setResizable(...)` -> `SDL_SetWindowResizable`
- [x] `TcodContext.isHighPixelDensity` -> `SDL_GetWindowFlags`
- [x] `TcodContext.isBorderless` -> `SDL_GetWindowFlags`
- [x] `TcodContext.setBorderless(...)` -> `SDL_SetWindowBordered`
- [x] `TcodContext.isHidden` -> `SDL_GetWindowFlags`
- [x] `TcodContext.show()` -> `SDL_ShowWindow`
- [x] `TcodContext.hide()` -> `SDL_HideWindow`
- [x] `TcodContext.isInputGrabbed` -> `SDL_GetWindowFlags`
- [x] `TcodContext.setInputGrabbed(...)` -> `SDL_SetWindowMouseGrab`
- [x] `TcodContext.isMaximized` -> `SDL_GetWindowFlags`
- [x] `TcodContext.maximize()` -> `SDL_MaximizeWindow`
- [x] `TcodContext.isMinimized` -> `SDL_GetWindowFlags`
- [x] `TcodContext.minimize()` -> `SDL_MinimizeWindow`
- [x] `TcodContext.restore()` -> `SDL_RestoreWindow`
- [x] `TcodContext.screenPixelToTileDouble(...)` -> `TCOD_context_screen_pixel_to_tile_d`
- [x] `TcodContext.screenPixelToTileInt(...)` -> `TCOD_context_screen_pixel_to_tile_i`
- [ ] `TcodContext.convertEventCoordinates(...)` -> `TCOD_context_convert_event_coordinates`
  (deferred as public API; queued Dart events already expose converted mouse
  tile coordinates)
- [x] `TcodContext.saveScreenshot(...)` -> `TCOD_context_save_screenshot`
- [x] `TcodContext.changeTileset(...)` -> `TCOD_context_change_tileset`
- [x] `TcodContext.rendererType` -> `TCOD_context_get_renderer_type`
- [ ] `TcodContext.screenCapture(...)` -> `TCOD_context_screen_capture`
- [ ] `TcodContext.screenCaptureAlloc(...)` -> `TCOD_context_screen_capture_alloc`
- [ ] `TcodContext.setMouseTransform(...)` -> `TCOD_context_set_mouse_transform`

### Context Platform / Raw

- [ ] `TcodContext.sdlWindow` -> `TCOD_context_get_sdl_window`
- [ ] `TcodContext.sdlRenderer` -> `TCOD_context_get_sdl_renderer`

### Context Events / Input

- [x] `TcodContextEvent` -> `SDL_Event`
- [x] `TcodContextEvent.timestampNs` -> `SDL_Event.timestamp`
- [x] `TcodQuitEvent` -> `SDL_Event.quit`
- [x] `TcodWindowEvent` -> `SDL_WindowEvent`
- [x] `TcodWindowEventType` -> `SDL_EVENT_WINDOW_*`
- [x] `TcodKeyboardEvent` -> `SDL_KeyboardEvent`
- [x] `TcodKeyboardEvent.windowId` / `which` -> `SDL_KeyboardEvent`
- [x] `TcodKeyboardEvent.hasModifier(...)` -> `SDL_Keymod` bitmask check
- [x] `TcodKeyboardEvent.hasShift` -> `SDL_KMOD_SHIFT`
- [x] `TcodKeyboardEvent.hasCtrl` -> `SDL_KMOD_CTRL`
- [x] `TcodKeyboardEvent.hasAlt` -> `SDL_KMOD_ALT`
- [x] `TcodKeyboardEvent.hasGui` -> `SDL_KMOD_GUI`
- [x] `TcodKeyboardEvent.scancodeValue` -> `SDL_Scancode`
- [x] `TcodMouseMotionEvent` -> `SDL_MouseMotionEvent`
- [x] `TcodMouseMotionEvent.windowId` / `which` -> `SDL_MouseMotionEvent`
- [x] `TcodMouseMotionEvent.integerPosition` / `integerMotion` -> Dart-only
  convenience getters over converted coordinates
- [x] `TcodMouseMotionEvent.hasButton(...)` -> `SDL_BUTTON_MASK`
- [x] `TcodMouseMotionEvent.isLeftButtonDown` -> `SDL_BUTTON_LMASK`
- [x] `TcodMouseMotionEvent.isMiddleButtonDown` -> `SDL_BUTTON_MMASK`
- [x] `TcodMouseMotionEvent.isRightButtonDown` -> `SDL_BUTTON_RMASK`
- [x] `TcodMouseButtonEvent` -> `SDL_MouseButtonEvent`
- [x] `TcodMouseButtonEvent.windowId` / `which` -> `SDL_MouseButtonEvent`
- [x] `TcodMouseButtonEvent.integerPosition` -> Dart-only convenience getter
  over converted coordinates
- [x] `TcodMouseButtonEvent.buttonValue` -> `SDL_BUTTON_*`
- [x] `TcodMouseWheelEvent` -> `SDL_MouseWheelEvent`
- [x] `TcodMouseWheelEvent.windowId` / `which` -> `SDL_MouseWheelEvent`
- [x] `TcodMouseWheelEvent.integerPosition` -> Dart-only convenience getter
  over converted coordinates
- [x] `TcodTextInputEvent` -> `SDL_TextInputEvent`
- [x] `TcodContext.keyboardState()` -> `SDL_PumpEvents` + `SDL_GetKeyboardState`
- [x] `TcodKeyboardState` -> copied `SDL_GetKeyboardState` snapshot
- [x] `TcodContext.modifierState()` -> `SDL_PumpEvents` + `SDL_GetModState`
- [x] `TcodModifierState` -> `SDL_Keymod`
- [x] `TcodContext.mouseState()` -> `SDL_PumpEvents` + `SDL_GetMouseState`
- [x] `TcodMouseState` -> `SDL_GetMouseState` plus context tile conversion
- [x] `TcodKeyModifier` -> `SDL_Keymod`
- [x] `TcodMouseButton` -> `SDL_BUTTON_*`, `SDL_BUTTON_MASK`
- [x] `TcodMouseButton.fromValue(...)` -> `SDL_BUTTON_*`
- [x] `TcodScancode` -> `SDL_Scancode`
- [x] `TcodScancode.fromValue(...)` -> `SDL_Scancode`

### Renderer / Viewport / SDL

- [ ] `TcodViewport.create(...)` -> `TCOD_viewport_new`
- [ ] `TcodRenderer.initSdl2(...)` -> `TCOD_renderer_init_sdl2`
- [ ] `TcodRenderer.initSdl3(...)` -> `TCOD_renderer_init_sdl3`
- [ ] `TcodSdl2Atlas.create(...)` -> `TCOD_sdl2_atlas_new`
- [ ] `TcodSdl2Renderer.setupTexture(...)` -> `TCOD_sdl2_render_texture_setup`
- [ ] `TcodSdl2Renderer.renderTexture(...)` -> `TCOD_sdl2_render_texture`

## Console

### Core / Tiles

- [x] `TcodConsole.create(...)` -> `TCOD_console_new`
- [x] `TcodConsole.width` -> Dart-owned console metadata
- [x] `TcodConsole.height` -> Dart-owned console metadata
- [x] `TcodConsole.tilesRgb` -> native `TCOD_Console.tiles` buffer view
- [x] `TcodConsole.clear()` -> `TCOD_console_clear`
- [x] `TcodConsole.setChar(...)` -> `TCOD_console_put_rgb`
- [x] `TcodConsole.setForeground(...)` -> `TCOD_console_put_rgb`
- [x] `TcodConsole.setBackground(...)` -> `TCOD_console_put_rgb`
- [x] `TcodConsole.putCharEx(...)` -> `TCOD_console_put_rgb`
- [x] `TcodConsole.print(...)` -> `TCOD_console_printn`
- [x] `TcodConsole.printRect(...)` -> `TCOD_console_printn_rect`
- [x] `TcodConsole.getHeightRect(...)` -> `TCOD_console_get_height_rect_n`
- [x] `TcodConsole.drawRect(...)` -> `TCOD_console_draw_rect_rgb`
- [x] `TcodConsole.drawFrame(...)` -> `TCOD_console_draw_frame_rgb`,
  `TCOD_console_printn`
- [x] `TcodConsole.drawSemigraphics(...)` -> Dart convenience over
  `TcodImage.blit2x(...)`
- [x] `TcodConsole.dispose()` -> `TCOD_console_delete`
- [x] `TcodConsoleTile` -> `TCOD_ConsoleTile`
- [x] `TcodConsoleTile.copyWith(...)` -> Dart-only value helper
- [x] `TcodConsoleTilesRgbView.width` -> native `TCOD_Console.w` metadata
- [x] `TcodConsoleTilesRgbView.height` -> native `TCOD_Console.h` metadata
- [x] `TcodConsoleTilesRgbView.operator [](...)` -> native `TCOD_Console.tiles` buffer view
- [x] `TcodConsoleTilesRgbView.fillRect(...)` -> native `TCOD_Console.tiles` buffer writes
- [x] `TcodConsoleTilesRgbColumnView.operator [](...)` -> native `TCOD_Console.tiles` buffer view
- [x] `TcodConsoleTilesRgbColumnView.operator []=(...)` -> native `TCOD_Console.tiles` buffer writes
- [x] `TcodTextAlignment` -> `TCOD_alignment_t`
- [x] `TcodBackgroundFlag` -> `TCOD_bkgnd_flag_t`

### Instance-Style

- [ ] `TcodConsole.setKeyColor(...)` -> `TCOD_console_set_key_color`
- [x] `TcodConsole.blit(...)` -> `TCOD_console_blit`
- [x] `TcodConsole.blitWithKeyColor(...)` -> `TCOD_console_blit_key_color`
- [ ] `TcodConsole.defaultBackground` -> `TCOD_console_get_default_background`
- [ ] `TcodConsole.setDefaultBackground(...)` -> `TCOD_console_set_default_background`
- [ ] `TcodConsole.defaultForeground` -> `TCOD_console_get_default_foreground`
- [ ] `TcodConsole.setDefaultForeground(...)` -> `TCOD_console_set_default_foreground`
- [ ] `TcodConsole.backgroundFlag` -> `TCOD_console_get_background_flag`
- [ ] `TcodConsole.setBackgroundFlag(...)` -> `TCOD_console_set_background_flag`
- [ ] `TcodConsole.alignment` -> `TCOD_console_get_alignment`
- [ ] `TcodConsole.setAlignment(...)` -> `TCOD_console_set_alignment`
- [x] `TcodConsole.getChar(...)` -> `TCOD_console_get_char`
- [x] `TcodConsole.getForeground(...)` -> `TCOD_console_get_char_foreground`
- [x] `TcodConsole.getBackground(...)` -> `TCOD_console_get_char_background`
- [ ] `TcodConsole.resize(...)` -> `TCOD_console_resize_`
- [x] `TcodConsole.rect(...)` -> `TCOD_console_rect`
- [x] `TcodConsole.hLine(...)` -> `TCOD_console_hline`
- [x] `TcodConsole.vLine(...)` -> `TCOD_console_vline`
- [ ] `TcodConsole.putChar(...)` -> `TCOD_console_put_char`
- [ ] `TcodConsole.put(...)` -> `TCOD_console_put_rgb`
- [ ] `TcodConsole.printFrame(...)` -> `TCOD_console_print_frame`
- [ ] `TcodConsole.printfFrame(...)` -> `TCOD_console_printf_frame`
- [ ] `TcodConsole.printNFrame(...)` -> `TCOD_console_printn_frame`
- [ ] `TcodConsole.getHeightRectForWidth(...)` -> `TCOD_console_get_height_rect_wn`
- [ ] `TcodConsole.fillBackground(...)` -> `TCOD_console_fill_background`
- [ ] `TcodConsole.fillForeground(...)` -> `TCOD_console_fill_foreground`
- [ ] `TcodConsole.fillChar(...)` -> `TCOD_console_fill_char`
- [ ] `TcodConsole.doubleHLine(...)` -> `TCOD_console_double_hline`
- [ ] `TcodConsole.doubleVLine(...)` -> `TCOD_console_double_vline`
- [ ] `TcodConsole.printDoubleFrame(...)` -> `TCOD_console_print_double_frame`
- [ ] `TcodConsole.printToString(...)` -> `TCOD_console_print_return_string`

### Legacy / Global

- [ ] `TcodConsole.checkForKeypress(...)` -> `TCOD_console_check_for_keypress`
- [ ] `TcodConsole.waitForKeypress(...)` -> `TCOD_console_wait_for_keypress`
- [ ] `TcodConsole.showCredits()` -> `TCOD_console_credits`
- [ ] `TcodConsole.creditsRender(...)` -> `TCOD_console_credits_render`
- [ ] `TcodConsole.creditsRenderEx(...)` -> `TCOD_console_credits_render_ex`
- [ ] `TcodConsole.resetCredits()` -> `TCOD_console_credits_reset`
- [ ] `TcodConsole.disableKeyboardRepeat()` -> `TCOD_console_disable_keyboard_repeat`
- [ ] `TcodConsole.setKeyboardRepeat(...)` -> `TCOD_console_set_keyboard_repeat`
- [ ] `TcodConsole.flush()` -> `TCOD_console_flush`
- [ ] `TcodConsole.flushEx(...)` -> `TCOD_console_flush_ex`
- [ ] `TcodConsole.isKeyPressed(...)` -> `TCOD_console_is_key_pressed`
- [ ] `TcodConsole.loadBdf(...)` -> `TCOD_load_bdf`
- [ ] `TcodConsole.loadBdfFromMemory(...)` -> `TCOD_load_bdf_memory`
- [ ] `TcodConsole.loadTruetypeFont(...)` -> `TCOD_load_truetype_font_`
- [ ] `TcodConsole.setCustomFont(...)` -> `TCOD_console_set_custom_font`
- [ ] `TcodConsole.mapAsciiCodeToFont(...)` -> `TCOD_console_map_ascii_code_to_font`
- [ ] `TcodConsole.mapAsciiCodesToFont(...)` -> `TCOD_console_map_ascii_codes_to_font`
- [ ] `TcodConsole.mapStringToFont(...)` -> `TCOD_console_map_string_to_font`
- [ ] `TcodConsole.mapStringToFontUtf(...)` -> `TCOD_console_map_string_to_font_utf`
- [ ] `TcodConsole.setDirty(...)` -> `TCOD_console_set_dirty`
- [ ] `TcodConsole.printfRgb(...)` -> `TCOD_printf_rgb`
- [ ] `TcodConsole.printNRgb(...)` -> `TCOD_printn_rgb`
- [ ] `TcodConsole.vprintfRgb(...)` -> `TCOD_vprintf_rgb`
- [ ] `TcodConsole.fromFile(...)` -> `TCOD_console_from_file`
- [ ] `TcodConsole.loadAsc(...)` -> `TCOD_console_load_asc`
- [ ] `TcodConsole.loadApf(...)` -> `TCOD_console_load_apf`
- [ ] `TcodConsole.saveAsc(...)` -> `TCOD_console_save_asc`
- [ ] `TcodConsole.saveApf(...)` -> `TCOD_console_save_apf`
- [ ] `TcodConsole.fade` -> `TCOD_console_get_fade`
- [ ] `TcodConsole.setFade(...)` -> `TCOD_console_set_fade`
- [ ] `TcodConsole.fadingColor` -> `TCOD_console_get_fading_color`
- [ ] `TcodConsole.initRoot(...)` -> `TCOD_console_init_root`
- [ ] `TcodConsole.initRootVsync(...)` -> `TCOD_console_init_root_`
- [ ] `TcodConsole.setWindowTitle(...)` -> `TCOD_console_set_window_title`
- [ ] `TcodConsole.fullscreen` -> `TCOD_console_is_fullscreen`
- [ ] `TcodConsole.setFullscreen(...)` -> `TCOD_console_set_fullscreen`
- [ ] `TcodConsole.hasMouseFocus` -> `TCOD_console_has_mouse_focus`
- [ ] `TcodConsole.isActive` -> `TCOD_console_is_active`
- [ ] `TcodConsole.isWindowClosed` -> `TCOD_console_is_window_closed`
- [ ] `TcodConsole.setColorControl(...)` -> `TCOD_console_set_color_control`
- [ ] `TcodConsole.fromXp(...)` -> `TCOD_console_from_xp`
- [ ] `TcodConsole.loadXpInto(...)` -> `TCOD_console_load_xp`
- [ ] `TcodConsole.saveXp(...)` -> `TCOD_console_save_xp`
- [ ] `TcodConsole.listFromXp(...)` -> `TCOD_console_list_from_xp`
- [ ] `TcodConsole.listSaveXp(...)` -> `TCOD_console_list_save_xp`
- [ ] `TcodConsole.loadXp(...)` -> `TCOD_load_xp`
- [ ] `TcodConsole.loadXpFromMemory(...)` -> `TCOD_load_xp_from_memory`
- [ ] `TcodConsole.saveXpFile(...)` -> `TCOD_save_xp`
- [ ] `TcodConsole.saveXpToMemory(...)` -> `TCOD_save_xp_to_memory`

## Tileset

### Core

- [x] `TcodTileset.loadTilesheet(...)` -> `TCOD_tileset_load`
- [x] `TcodTileset.path` -> Dart-owned tileset metadata
- [x] `TcodTileset.columns` -> Dart-owned tileset metadata
- [x] `TcodTileset.rows` -> Dart-owned tileset metadata
- [x] `TcodTileset.charmap` -> Dart-owned tileset metadata
- [x] `TcodTileset.dispose()` -> `TCOD_tileset_delete`
- [x] `TcodTilesetCharmap.tcod` -> generated libtcod tilesheet charmap
- [x] `TcodTileset.create(...)` -> `TCOD_tileset_new`
- [x] `TcodTileset.tileWidth` -> `TCOD_tileset_get_tile_width_`
- [x] `TcodTileset.tileHeight` -> `TCOD_tileset_get_tile_height_`
- [x] `TcodTileset.getTileInto(...)` -> `TCOD_tileset_get_tile_`
- [x] `TcodTileset.setTile(...)` -> `TCOD_tileset_set_tile_`
- [x] `TcodTileset.loadTilesheetFromMemory(...)` -> `TCOD_tileset_load_mem`
- [x] `TcodTileset.loadRaw(...)` -> `TCOD_tileset_load_raw`
- [x] `TcodTileset.assignTile(...)` -> `TCOD_tileset_assign_tile`
- [x] `TcodTileset.getTile(...)` -> `TCOD_tileset_get_tile_`
- [x] `TcodTileset.notifyTileChanged(...)` -> `TCOD_tileset_notify_tile_changed`
- [x] `TcodTileset.reserve(...)` -> `TCOD_tileset_reserve`
- [x] `TcodTileset.defaultTileset` -> `TCOD_get_default_tileset`
- [x] `TcodTileset.setDefaultTileset(...)` -> `TCOD_set_default_tileset`
- [x] `TcodTileset.loadFallbackFont(...)` -> `TCOD_tileset_load_fallback_font_`
- [x] `TcodTileset.loadTrueType(...)` -> `TCOD_load_truetype_font_`

### Platform / Raw

- [ ] `TcodTileset.renderToSurface(...)` -> `TCOD_tileset_render_to_surface`
- [ ] `TcodTilesetObserver.create(...)` -> `TCOD_tileset_observer_new`

## Random

- [x] `TcodRandom.create(...)` -> `TCOD_random_new`,
  `TCOD_random_new_from_seed`
- [x] `TcodRandom.algorithm` -> Dart-owned RNG metadata
- [x] `TcodRandom.seed` -> Dart-owned RNG metadata
- [x] `TcodRandom.distribution` -> Dart-owned RNG metadata
- [x] `TcodRandom.nextInt(...)` -> `TCOD_random_get_int`
- [x] `TcodRandom.nextDouble(...)` -> `TCOD_random_get_double`
- [x] `TcodRandom.dispose()` -> `TCOD_random_delete`
- [x] Optional RNG distribution setup -> `TCOD_random_set_distribution`
- [x] `TcodRandomAlgorithm` -> `TCOD_random_algo_t`
- [x] `TcodRandomDistribution` -> `TCOD_distribution_t`
- [ ] `TcodRandom.instance` -> `TCOD_random_get_instance` (deferred:
  libtcod global mutable RNG; needs a non-owned lifecycle model)
- [x] `TcodRandom.saveState()` -> `TCOD_random_save`
- [x] `TcodRandom.restoreState(...)` -> `TCOD_random_restore`
- [x] `TcodRandomState.dispose()` -> `TCOD_random_delete`
- [x] `TcodRandom.nextFloat(...)` -> `TCOD_random_get_float`
- [x] `TcodRandom.nextIntMean(...)` -> `TCOD_random_get_int_mean`
- [x] `TcodRandom.nextFloatMean(...)` -> `TCOD_random_get_float_mean`
- [x] `TcodRandom.nextDoubleMean(...)` -> `TCOD_random_get_double_mean`
- [x] `TcodRandomDice.create(...)` -> `TCOD_random_dice_new`
- [x] `TcodRandom.rollDice(...)` -> `TCOD_random_dice_roll`
- [x] `TcodRandom.rollDiceString(...)` -> `TCOD_random_dice_roll_s`

## Map / FOV / Pathfinding

### Map / FOV

Coordinate-bearing map, FOV, pathfinding, and grid helpers use zero-based
`(x, y)` tile coordinates: `x` is the horizontal column in `[0, width)`, and
`y` is the vertical row in `[0, height)`. Nested Dart tile buffers are
column-major and should be accessed as `tiles[x][y]`.

- [x] `TcodMap.create(...)` -> `TCOD_map_new`
- [x] `TcodMap.width` -> Dart-owned map metadata
- [x] `TcodMap.height` -> Dart-owned map metadata
- [x] `TcodMap.cellCount` -> Dart-owned map metadata
- [x] `TcodMap.clear(...)` -> `TCOD_map_clear`
- [x] `TcodMap.copyFrom(...)` -> `TCOD_map_copy`
- [x] `TcodMap.setProperties(...)` -> `TCOD_map_set_properties`
- [x] `TcodMap.computeFov(...)` -> `TCOD_map_compute_fov`
- [x] `TcodMap.computeVisibleFov(...)` -> `TCOD_map_compute_fov`,
  `TCOD_map_is_in_fov`
- [x] `TcodMap.isInFov(...)` -> `TCOD_map_is_in_fov`
- [x] `TcodMap.setInFov(...)` -> `TCOD_map_set_in_fov`
- [x] `TcodMap.isTransparent(...)` -> `TCOD_map_is_transparent`
- [x] `TcodMap.isWalkable(...)` -> `TCOD_map_is_walkable`
- [x] `TcodMap.dispose()` -> `TCOD_map_delete`
- [x] `TcodFovAlgorithm` -> `TCOD_fov_algorithm_t`

### Path

- [x] `TcodPath.createFromMap(...)` -> `TCOD_path_new_using_map`
- [ ] `TcodPath.createFromCallback(...)` -> `TCOD_path_new_using_function`
  (deferred/no-go for current public API; prefer map-backed paths or
  Dart-owned pathfinder grids)
- [x] `TcodPath.compute(...)` -> `TCOD_path_compute`
- [x] `TcodPath.get(...)` -> `TCOD_path_get`
- [x] `TcodPath.origin` -> `TCOD_path_get_origin`
- [x] `TcodPath.destination` -> `TCOD_path_get_destination`
- [x] `TcodPath.isEmpty` -> `TCOD_path_is_empty`
- [x] `TcodPath.size` -> `TCOD_path_size`
- [x] `TcodPath.walk(...)` -> `TCOD_path_walk`
- [x] `TcodPath.reverse()` -> `TCOD_path_reverse`
- [x] `TcodPath.dispose()` -> `TCOD_path_delete`
- [x] `TcodPathPoint` -> Dart-only `(x, y)` value type

### Dijkstra

- [x] `TcodDijkstra.create(...)` -> `TCOD_dijkstra_new`
- [ ] `TcodDijkstra.createFromCallback(...)` -> `TCOD_dijkstra_new_using_function`
- [x] `TcodDijkstra.compute(...)` -> `TCOD_dijkstra_compute`
- [x] `TcodDijkstra.get(...)` -> `TCOD_dijkstra_get`
- [x] `TcodDijkstra.distanceTo(...)` -> `TCOD_dijkstra_get_distance`
- [x] `TcodDijkstra.isEmpty` -> `TCOD_dijkstra_is_empty`
- [x] `TcodDijkstra.size` -> `TCOD_dijkstra_size`
- [x] `TcodDijkstra.setPath(...)` -> `TCOD_dijkstra_path_set`
- [x] `TcodDijkstra.walk(...)` -> `TCOD_dijkstra_path_walk`
- [x] `TcodDijkstra.reverse()` -> `TCOD_dijkstra_reverse`
- [x] `TcodDijkstra.dispose()` -> `TCOD_dijkstra_delete`

### Pathfinder / Frontier Low-Level

- [x] `TcodPathfinder.create2d(...)` -> `TCOD_pf_new`
- [x] `TcodPathfinder.resolve()` -> `TCOD_pf_compute`
- [x] `TcodPathfinder.computeStep(...)` -> `TCOD_pf_compute_step`
- [x] `TcodPathfinder.rebuildFrontier()` -> `TCOD_pf_recompile`
- [x] `TcodPathfinder.addRoot(...)` -> Dart-owned distance buffer + `TCOD_pf_recompile`
- [x] `TcodPathfinder.clear()` -> Dart-owned distance/traversal buffers
- [x] `TcodPathfinder.distanceAt(...)` -> Dart-owned distance buffer
- [x] `TcodPathfinder.pathFrom(...)` -> Dart-owned traversal buffer
- [x] `TcodPathfinder.pathTo(...)` -> Dart-owned traversal buffer
- [x] `TcodPathfinder.path2d(...)` -> Dart helper over `TcodPathfinder.create2d(...)`
- [x] `TcodPathfinder.dispose()` -> `TCOD_pf_delete`
- [ ] `TcodPathfinder.setDistancePointer(...)` -> intentionally not public
- [ ] `TcodPathfinder.setGraph2dPointer(...)` -> intentionally not public
- [ ] `TcodPathfinder.setTraversalPointer(...)` -> intentionally not public
- [ ] `TcodFrontier.create(...)` -> intentionally not public
- [ ] `TcodFrontier.clear()` -> intentionally not public
- [ ] `TcodFrontier.pop(...)` -> intentionally not public
- [ ] `TcodFrontier.push(...)` -> intentionally not public
- [ ] `TcodFrontier.size` -> intentionally not public

`TcodPathfinder` v1 is intentionally 2D grid-only and hides raw pointer APIs.
Its public shape follows the python-tcod `Pathfinder`/`SimpleGraph` workflow:
create a cost grid, add one or more roots, resolve distances, then query
`pathFrom`/`pathTo`. Design reference:
https://python-tcod.readthedocs.io/en/latest/tcod/path.html

## Line

- [x] `TcodLine.bresenham(...)` -> pure Dart Bresenham helper

Raw `TCOD_line_*` state/callback APIs are intentionally not exposed as public
Dart wrappers. The public API follows modern python-tcod and exposes the
Dart-friendly `TcodLine.bresenham(...)` helper instead.

## Image

- [x] `TcodImage.create(...)` -> `TCOD_image_new`
- [x] `TcodImage.fromRgbPixels(...)` -> `TCOD_image_new` + `TCOD_image_put_pixel`
- [x] `TcodImage.fromRgbRows(...)` -> `TCOD_image_new` + `TCOD_image_put_pixel`
- [x] `TcodImage.fromConsole(...)` -> `TCOD_image_from_console`
- [x] `TcodImage.refreshFromConsole(...)` -> `TCOD_image_refresh_console`
- [x] `TcodImage.clear(...)` -> `TCOD_image_clear`
- [x] `TcodImage.invert()` -> `TCOD_image_invert`
- [x] `TcodImage.flipHorizontal()` -> `TCOD_image_hflip`
- [x] `TcodImage.rotate90(...)` -> `TCOD_image_rotate90`
- [x] `TcodImage.flipVertical()` -> `TCOD_image_vflip`
- [x] `TcodImage.scale(...)` -> `TCOD_image_scale`
- [x] `TcodImage.load(...)` -> `TCOD_image_load`
- [x] `TcodImage.save(...)` -> `TCOD_image_save`
- [x] `TcodImage.size` -> `TCOD_image_get_size`
- [x] `TcodImage.getPixel(...)` -> `TCOD_image_get_pixel`
- [x] `TcodImage.getMipmapPixel(...)` -> `TCOD_image_get_mipmap_pixel`
- [x] `TcodImage.getAlpha(...)` -> `TCOD_image_get_alpha`
- [x] `TcodImage.putPixel(...)` -> `TCOD_image_put_pixel`
- [x] `TcodImage.setKeyColor(...)` -> `TCOD_image_set_key_color`
- [x] `TcodImage.isPixelTransparent(...)` -> `TCOD_image_is_pixel_transparent`
- [x] `TcodImage.blit(...)` -> `TCOD_image_blit`
- [x] `TcodImage.blitRect(...)` -> `TCOD_image_blit_rect`
- [x] `TcodImage.blit2x(...)` -> `TCOD_image_blit_2x`

## Noise

- [x] `TcodNoise.create(...)` -> `TCOD_noise_new`
- [x] `TcodNoise.dispose()` -> `TCOD_noise_delete`
- [x] `TcodNoise.algorithm` -> `TCOD_noise_set_type`
- [x] `TcodNoise.getPoint(...)` with `TcodNoiseImplementation.simple` -> `TCOD_noise_get_ex`
- [x] `TcodNoise.getPoint(...)` with `TcodNoiseImplementation.fbm` -> `TCOD_noise_get_fbm_ex`
- [x] `TcodNoise.getPoint(...)` with `TcodNoiseImplementation.turbulence` -> `TCOD_noise_get_turbulence_ex`
- [x] `TcodNoiseNativeCalls.get(...)` -> `TCOD_noise_get` internal scalar coverage
- [x] `TcodNoiseNativeCalls.getFbm(...)` -> `TCOD_noise_get_fbm` internal scalar coverage
- [x] `TcodNoiseNativeCalls.getTurbulence(...)` -> `TCOD_noise_get_turbulence` internal scalar coverage
- [x] `TcodNoise.sampleGrid2D(...)` with `TcodNoiseImplementation.simple` -> `TCOD_noise_get_vectorized`
- [x] `TcodNoise.sampleGrid2D(...)` with `TcodNoiseImplementation.fbm` -> `TCOD_noise_get_fbm_vectorized`
- [x] `TcodNoise.sampleGrid2D(...)` with `TcodNoiseImplementation.turbulence` -> `TCOD_noise_get_turbulence_vectorized`

## BSP

- [x] `TcodBsp.create(...)` -> `TCOD_bsp_new_with_size`
- [ ] Empty/rootless BSP constructor -> `TCOD_bsp_new` (deferred)
- [x] `TcodBsp.x` -> `TCOD_bsp_t.x`
- [x] `TcodBsp.y` -> `TCOD_bsp_t.y`
- [x] `TcodBsp.width` -> `TCOD_bsp_t.w`
- [x] `TcodBsp.height` -> `TCOD_bsp_t.h`
- [x] `TcodBsp.level` -> `TCOD_bsp_t.level`
- [x] `TcodBsp.position` -> `TCOD_bsp_t.position`
- [x] `TcodBsp.horizontal` -> `TCOD_bsp_t.horizontal`
- [x] `TcodBsp.left` -> `TCOD_bsp_left`
- [x] `TcodBsp.right` -> `TCOD_bsp_right`
- [x] `TcodBsp.parent` -> `TCOD_bsp_father`
- [x] `TcodBsp.children` -> Dart pair view over `left`/`right`
- [x] `TcodBsp.isLeaf` -> `TCOD_bsp_is_leaf`
- [x] `TcodBsp.contains(...)` -> `TCOD_bsp_contains`
- [x] `TcodBsp.findNode(...)` -> `TCOD_bsp_find_node`
- [x] `TcodBsp.resize(...)` -> `TCOD_bsp_resize`
- [x] `TcodBsp.splitOnce(...)` -> `TCOD_bsp_split_once`
- [x] `TcodBsp.splitRecursive(...)` -> `TCOD_bsp_split_recursive`
- [x] `TcodBsp.removeChildren()` -> `TCOD_bsp_remove_sons`
- [x] `TcodBsp.dispose()` -> `TCOD_bsp_delete`
- [x] `TcodBsp.preOrder()` -> Dart traversal over BSP child views
- [x] `TcodBsp.inOrder()` -> Dart traversal over BSP child views
- [x] `TcodBsp.postOrder()` -> Dart traversal over BSP child views
- [x] `TcodBsp.levelOrder()` -> Dart traversal over BSP child views
- [x] `TcodBsp.invertedLevelOrder()` -> Dart traversal over BSP child views
- [ ] Raw BSP callback traversal APIs -> `TCOD_bsp_traverse_*` (intentionally
  internal/deferred)

## Heightmap

- [x] `TcodHeightmap.create(...)` -> `TCOD_heightmap_new`
- [x] `TcodHeightmap.dispose()` -> `TCOD_heightmap_delete`
- [x] `TcodHeightmap.clear()` -> `TCOD_heightmap_clear`
- [x] `TcodHeightmap.setValue(...)` -> `TCOD_heightmap_set_value`
- [x] `TcodHeightmap.getValue(...)` -> `TCOD_heightmap_get_value`
- [x] `TcodHeightmap.getInterpolatedValue(...)` -> `TCOD_heightmap_get_interpolated_value`
- [x] `TcodHeightmap.getSlope(...)` -> `TCOD_heightmap_get_slope`
- [x] `TcodHeightmap.getNormal(...)` -> `TCOD_heightmap_get_normal`
- [x] `TcodHeightmap.getMinMax(...)` -> `TCOD_heightmap_get_minmax`
- [x] `TcodHeightmap.countCells(...)` -> `TCOD_heightmap_count_cells`
- [x] `TcodHeightmap.hasLandOnBorder(...)` -> `TCOD_heightmap_has_land_on_border`
- [x] `TcodHeightmap.copyFrom(...)` -> `TCOD_heightmap_copy`
- [x] `TcodHeightmap.add(...)` -> `TCOD_heightmap_add`
- [x] `TcodHeightmap.addHeightmap(...)` -> `TCOD_heightmap_add_hm`
- [x] `TcodHeightmap.addHill(...)` -> `TCOD_heightmap_add_hill`
- [x] `TcodHeightmap.digHill(...)` -> `TCOD_heightmap_dig_hill`
- [x] `TcodHeightmap.digBezier(...)` -> `TCOD_heightmap_dig_bezier`
- [x] `TcodHeightmap.addVoronoi(...)` -> `TCOD_heightmap_add_voronoi`
- [x] `TcodHeightmap.addFbm(...)` -> `TCOD_heightmap_add_fbm`
- [x] `TcodHeightmap.scaleFbm(...)` -> `TCOD_heightmap_scale_fbm`
- [x] `TcodHeightmap.normalize(...)` -> `TCOD_heightmap_normalize`
- [x] `TcodHeightmap.clamp(...)` -> `TCOD_heightmap_clamp`
- [x] `TcodHeightmap.scale(...)` -> `TCOD_heightmap_scale`
- [x] `TcodHeightmap.rainErosion(...)` -> `TCOD_heightmap_rain_erosion`
- [x] `TcodHeightmap.kernelTransform(...)` -> `TCOD_heightmap_kernel_transform`
- [x] `TcodHeightmap.islandify(...)` -> intentionally not public; `TCOD_heightmap_islandify` is deprecated/no-op upstream.
- [x] `TcodHeightmap.lerpHeightmap(...)` -> `TCOD_heightmap_lerp_hm`
- [x] `TcodHeightmap.multiplyHeightmap(...)` -> `TCOD_heightmap_multiply_hm`
- [x] `TcodHeightmap.midPointDisplacement(...)` -> `TCOD_heightmap_mid_point_displacement`

## Text

- [ ] `TcodText.create(...)` -> `TCOD_text_init`
- [ ] `TcodText.createWithProperties(...)` -> `TCOD_text_init2`
- [ ] `TcodText.get(...)` -> `TCOD_text_get`
- [ ] `TcodText.render(...)` -> `TCOD_text_render`
- [ ] `TcodText.reset()` -> `TCOD_text_reset`
- [ ] `TcodText.setColors(...)` -> `TCOD_text_set_colors`
- [ ] `TcodText.setPosition(...)` -> `TCOD_text_set_pos`
- [ ] `TcodText.setProperties(...)` -> `TCOD_text_set_properties`
- [ ] `TcodText.update(...)` -> `TCOD_text_update`

## Namegen

- [ ] `TcodNamegen.parse(...)` -> `TCOD_namegen_parse`
- [ ] `TcodNamegen.generate(...)` -> `TCOD_namegen_generate`
- [ ] `TcodNamegen.generateCustom(...)` -> `TCOD_namegen_generate_custom`
- [ ] `TcodNamegen.sets` -> `TCOD_namegen_get_sets`

## Parser / Struct / Lex

### Parser

- [ ] `TcodParser.create(...)` -> `TCOD_parser_new`
- [ ] `TcodParser.addCustomType(...)` -> `TCOD_parser_new_custom_type`
- [ ] `TcodParser.createStruct(...)` -> `TCOD_parser_new_struct`
- [ ] `TcodParser.run(...)` -> `TCOD_parser_run`
- [ ] `TcodParser.hasProperty(...)` -> `TCOD_parser_has_property`
- [ ] `TcodParser.getBoolProperty(...)` -> `TCOD_parser_get_bool_property`
- [ ] `TcodParser.getCharProperty(...)` -> `TCOD_parser_get_char_property`
- [ ] `TcodParser.getColorProperty(...)` -> `TCOD_parser_get_color_property`
- [ ] `TcodParser.getCustomProperty(...)` -> `TCOD_parser_get_custom_property`
- [ ] `TcodParser.getDiceProperty(...)` -> `TCOD_parser_get_dice_property`
- [ ] `TcodParser.getFloatProperty(...)` -> `TCOD_parser_get_float_property`
- [ ] `TcodParser.getIntProperty(...)` -> `TCOD_parser_get_int_property`
- [ ] `TcodParser.getListProperty(...)` -> `TCOD_parser_get_list_property`
- [ ] `TcodParser.getStringProperty(...)` -> `TCOD_parser_get_string_property`
- [ ] `TcodParser.error(...)` -> `TCOD_parser_error`

### Parse Value Utilities

- [ ] `TcodParser.parseBoolValue(...)` -> `TCOD_parse_bool_value`
- [ ] `TcodParser.parseCharValue(...)` -> `TCOD_parse_char_value`
- [ ] `TcodParser.parseColorValue(...)` -> `TCOD_parse_color_value`
- [ ] `TcodParser.parseDiceValue(...)` -> `TCOD_parse_dice_value`
- [ ] `TcodParser.parseFloatValue(...)` -> `TCOD_parse_float_value`
- [ ] `TcodParser.parseIntegerValue(...)` -> `TCOD_parse_integer_value`
- [ ] `TcodParser.parsePropertyValue(...)` -> `TCOD_parse_property_value`
- [ ] `TcodParser.parseStringValue(...)` -> `TCOD_parse_string_value`
- [ ] `TcodParser.parseValueListValue(...)` -> `TCOD_parse_value_list_value`

### Parser Struct

- [ ] `TcodParserStruct.addFlag(...)` -> `TCOD_struct_add_flag`
- [ ] `TcodParserStruct.addListProperty(...)` -> `TCOD_struct_add_list_property`
- [ ] `TcodParserStruct.addProperty(...)` -> `TCOD_struct_add_property`
- [ ] `TcodParserStruct.addStructure(...)` -> `TCOD_struct_add_structure`
- [ ] `TcodParserStruct.addValueList(...)` -> `TCOD_struct_add_value_list`
- [ ] `TcodParserStruct.addValueListSized(...)` -> `TCOD_struct_add_value_list_sized`
- [ ] `TcodParserStruct.name` -> `TCOD_struct_get_name`
- [ ] `TcodParserStruct.type` -> `TCOD_struct_get_type`
- [ ] `TcodParserStruct.isMandatory(...)` -> `TCOD_struct_is_mandatory`

### Lex

- [ ] `TcodLex.create(...)` -> `TCOD_lex_new`
- [ ] `TcodLex.parse(...)` -> `TCOD_lex_parse`
- [ ] `TcodLex.parseUntilTokenType(...)` -> `TCOD_lex_parse_until_token_type`
- [ ] `TcodLex.parseUntilTokenValue(...)` -> `TCOD_lex_parse_until_token_value`
- [ ] `TcodLex.expectTokenType(...)` -> `TCOD_lex_expect_token_type`
- [ ] `TcodLex.expectTokenValue(...)` -> `TCOD_lex_expect_token_value`
- [ ] `TcodLex.tokenName(...)` -> `TCOD_lex_get_token_name`
- [ ] `TcodLex.lastJavadoc` -> `TCOD_lex_get_last_javadoc`
- [ ] `TcodLex.hexToInt(...)` -> `TCOD_lex_hextoint`
- [ ] `TcodLex.savepoint()` -> `TCOD_lex_savepoint`
- [ ] `TcodLex.restore(...)` -> `TCOD_lex_restore`
- [ ] `TcodLex.setDataBuffer(...)` -> `TCOD_lex_set_data_buffer`
- [ ] `TcodLex.setDataFile(...)` -> `TCOD_lex_set_data_file`

## Zip

- [ ] `TcodZip.create(...)` -> `TCOD_zip_new`
- [ ] `TcodZip.loadFromFile(...)` -> `TCOD_zip_load_from_file`
- [ ] `TcodZip.saveToFile(...)` -> `TCOD_zip_save_to_file`
- [ ] `TcodZip.skipBytes(...)` -> `TCOD_zip_skip_bytes`
- [ ] `TcodZip.currentBytes` -> `TCOD_zip_get_current_bytes`
- [ ] `TcodZip.remainingBytes` -> `TCOD_zip_get_remaining_bytes`
- [ ] `TcodZip.putChar(...)` -> `TCOD_zip_put_char`
- [ ] `TcodZip.getChar(...)` -> `TCOD_zip_get_char`
- [ ] `TcodZip.putColor(...)` -> `TCOD_zip_put_color`
- [ ] `TcodZip.getColor(...)` -> `TCOD_zip_get_color`
- [ ] `TcodZip.putConsole(...)` -> `TCOD_zip_put_console`
- [ ] `TcodZip.getConsole(...)` -> `TCOD_zip_get_console`
- [ ] `TcodZip.putData(...)` -> `TCOD_zip_put_data`
- [ ] `TcodZip.getData(...)` -> `TCOD_zip_get_data`
- [ ] `TcodZip.putFloat(...)` -> `TCOD_zip_put_float`
- [ ] `TcodZip.getFloat(...)` -> `TCOD_zip_get_float`
- [ ] `TcodZip.putImage(...)` -> `TCOD_zip_put_image`
- [ ] `TcodZip.getImage(...)` -> `TCOD_zip_get_image`
- [ ] `TcodZip.putInt(...)` -> `TCOD_zip_put_int`
- [ ] `TcodZip.getInt(...)` -> `TCOD_zip_get_int`
- [ ] `TcodZip.putRandom(...)` -> `TCOD_zip_put_random`
- [ ] `TcodZip.getRandom(...)` -> `TCOD_zip_get_random`
- [ ] `TcodZip.putString(...)` -> `TCOD_zip_put_string`
- [ ] `TcodZip.getString(...)` -> `TCOD_zip_get_string`

## Mouse

- [ ] `TcodMouse.status` -> `TCOD_mouse_get_status`
- [ ] `TcodMouse.includesTouch` -> `TCOD_mouse_includes_touch`
- [ ] `TcodMouse.cursorVisible` -> `TCOD_mouse_is_cursor_visible`
- [ ] `TcodMouse.move(...)` -> `TCOD_mouse_move`
- [ ] `TcodMouse.showCursor(...)` -> `TCOD_mouse_show_cursor`

## Sys

- [ ] `TcodSys.accumulateConsole(...)` -> `TCOD_sys_accumulate_console`
- [ ] `TcodSys.accumulateConsoleRaw(...)` -> `TCOD_sys_accumulate_console_`
- [ ] `TcodSys.checkForEvent(...)` -> `TCOD_sys_check_for_event`
- [ ] `TcodSys.clipboardText` -> `TCOD_sys_clipboard_get`
- [ ] `TcodSys.setClipboardText(...)` -> `TCOD_sys_clipboard_set`
- [ ] `TcodSys.createDirectory(...)` -> `TCOD_sys_create_directory`
- [ ] `TcodSys.deleteDirectory(...)` -> `TCOD_sys_delete_directory`
- [ ] `TcodSys.deleteFile(...)` -> `TCOD_sys_delete_file`
- [ ] `TcodSys.elapsedMilliseconds` -> `TCOD_sys_elapsed_milli`
- [ ] `TcodSys.elapsedSeconds` -> `TCOD_sys_elapsed_seconds`
- [ ] `TcodSys.fileExists(...)` -> `TCOD_sys_file_exists`
- [ ] `TcodSys.forceFullscreenResolution(...)` -> `TCOD_sys_force_fullscreen_resolution`
- [ ] `TcodSys.sdlRendererLegacy` -> `TCOD_sys_get_SDL_renderer`
- [ ] `TcodSys.sdlWindowLegacy` -> `TCOD_sys_get_SDL_window`
- [ ] `TcodSys.charSize` -> `TCOD_sys_get_char_size`
- [ ] `TcodSys.currentResolution` -> `TCOD_sys_get_current_resolution`
- [ ] `TcodSys.currentResolutionX` -> `TCOD_sys_get_current_resolution_x`
- [ ] `TcodSys.currentResolutionY` -> `TCOD_sys_get_current_resolution_y`
- [ ] `TcodSys.directoryContent(...)` -> `TCOD_sys_get_directory_content`
- [ ] `TcodSys.fps` -> `TCOD_sys_get_fps`
- [ ] `TcodSys.setFps(...)` -> `TCOD_sys_set_fps`
- [ ] `TcodSys.fullscreenOffsets` -> `TCOD_sys_get_fullscreen_offsets`
- [ ] `TcodSys.internalConsole` -> `TCOD_sys_get_internal_console`
- [ ] `TcodSys.internalContext` -> `TCOD_sys_get_internal_context`
- [ ] `TcodSys.lastFrameLength` -> `TCOD_sys_get_last_frame_length`
- [ ] `TcodSys.numCores` -> `TCOD_sys_get_num_cores`
- [ ] `TcodSys.renderer` -> `TCOD_sys_get_renderer`
- [ ] `TcodSys.setRenderer(...)` -> `TCOD_sys_set_renderer`
- [ ] `TcodSys.sdlRenderer` -> `TCOD_sys_get_sdl_renderer`
- [ ] `TcodSys.sdlWindow` -> `TCOD_sys_get_sdl_window`
- [ ] `TcodSys.isDirectory(...)` -> `TCOD_sys_is_directory`
- [ ] `TcodSys.processKeyEvent(...)` -> `TCOD_sys_process_key_event`
- [ ] `TcodSys.processMouseEvent(...)` -> `TCOD_sys_process_mouse_event`
- [ ] `TcodSys.readFile(...)` -> `TCOD_sys_read_file`
- [ ] `TcodSys.registerSdlRenderer(...)` -> `TCOD_sys_register_SDL_renderer`
- [ ] `TcodSys.saveScreenshot(...)` -> `TCOD_sys_save_screenshot`
- [ ] `TcodSys.shutdown()` -> `TCOD_sys_shutdown`
- [ ] `TcodSys.sleepMilliseconds(...)` -> `TCOD_sys_sleep_milli`
- [ ] `TcodSys.startup()` -> `TCOD_sys_startup`
- [ ] `TcodSys.updateChar(...)` -> `TCOD_sys_update_char`
- [ ] `TcodSys.waitForEvent(...)` -> `TCOD_sys_wait_for_event`
- [ ] `TcodSys.writeFile(...)` -> `TCOD_sys_write_file`
- [ ] `TcodSys.quit()` -> `TCOD_quit`

## Thread / Mutex / Semaphore / Condition

- [ ] `TcodThread.create(...)` -> `TCOD_thread_new`
- [ ] `TcodThread.wait()` -> `TCOD_thread_wait`
- [ ] `TcodMutex.create(...)` -> `TCOD_mutex_new`
- [ ] `TcodMutex.lock()` -> `TCOD_mutex_in`
- [ ] `TcodMutex.unlock()` -> `TCOD_mutex_out`
- [ ] `TcodSemaphore.create(...)` -> `TCOD_semaphore_new`
- [ ] `TcodSemaphore.lock()` -> `TCOD_semaphore_lock`
- [ ] `TcodSemaphore.unlock()` -> `TCOD_semaphore_unlock`
- [ ] `TcodCondition.create(...)` -> `TCOD_condition_new`
- [ ] `TcodCondition.signal()` -> `TCOD_condition_signal`
- [ ] `TcodCondition.broadcast()` -> `TCOD_condition_broadcast`
- [ ] `TcodCondition.wait(...)` -> `TCOD_condition_wait`

## Tree / Heap / Misc / Low-Level

- [ ] `TcodTree.create(...)` -> `TCOD_tree_new`
- [ ] `TcodTree.addChild(...)` -> `TCOD_tree_add_son`
- [ ] `TcodHeap.init(...)` -> `TCOD_heap_init`
- [ ] `TcodHeap.clear(...)` -> `TCOD_heap_clear`
- [ ] `TcodHeap.uninit(...)` -> `TCOD_heap_uninit`
- [ ] `TcodMinHeap.heapify(...)` -> `TCOD_minheap_heapify`
- [ ] `TcodMinHeap.pop(...)` -> `TCOD_minheap_pop`
- [ ] `TcodMinHeap.push(...)` -> `TCOD_minheap_push`
