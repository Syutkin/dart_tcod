# Аудит native API dart-tcod для libtcod 2.3.4

Исходная точка — `65dfae4`, заголовки SDL 3.4.22. Подсчёт по всем вызовам
`_lookup<` в `lib/src/bindings/tcod.g.dart` учитывает многострочные объявления.
Получилось 535 функций (517 libtcod и 18 SDL), из них 207 использовались в `lib/src`.
Предварительная оценка в плане учитывала только часть объявлений.

## Решения

- Исключены 7 внутренних функций без экспорта и 6 пустых реализаций. Из последних
  пять помечены deprecated, а `TCOD_sys_startup` имеет пустое тело в `sys_c.c`.
  Остальные заглушки находятся в `console_etc.c`, `heightmap_c.c` и `sys_sdl_c.c`.
- **Изменение публичного API.** Удалены `TcodTileset.reserve()` и
  `notifyTileChanged()`. Уберите предварительное резервирование. Записывайте
  изменённые пиксели через `setTile(codePoint, pixels)`. В `tileset.c` функции
  `TCOD_tileset_generate_tile` и `TCOD_tileset_set_tile_rgba` обеспечивают рост
  хранилища и уведомление наблюдателей. Публичного уведомления по tile ID нет.
  [Smoke-тест](../../smoke_test/wrapper/wrapper_native_smoke_test.dart) проверяет
  чтение после записи и замены, а также сохранность соседнего глифа.
  Уведомление подтверждено по исходникам.
- Остались 522 функции, из них 205 используются в обёртках. Для пункта 3
  выделены 317 кандидатов на исключение. Пять функций обхода BSP вызываются
  только в тестах. Перед сокращением нужно пересмотреть этот тест и зависимые типы.
- Среди оставшихся функций 122 помечены deprecated. Обёртки используют три из них.
  `TCOD_console_hline`, `TCOD_console_vline` и `TCOD_console_rect` вызывают
  `TCOD_console_draw_rect_rgb` в `console_drawing.c`. [Проверены](../../smoke_test/console/text_color_native_smoke_test.dart)
  символы линий, очистка прямоугольника и сохранность клеток за его границей.
- Все 8 функций `TCOD_pf_*` экспортируются. [Автор сообщил о прекращении разработки](https://github.com/libtcod/libtcod/issues/212#issuecomment-7583721482).
  Linux-тесты используют [локальный патч](../../tool/patch/fix-pathfinder-graph-costs-and-traversal.patch).
  Результаты нельзя переносить на непатченый pathfinder. Для `TCOD_pf_compute_step`
  остаётся пробел в smoke-покрытии. Миграция backend вынесена в отдельный этап.

## Как читать инвентарь

Сверены [официальные архивы 2.3.4](https://github.com/libtcod/libtcod/releases/tag/2.3.4)
с проверкой SHA-256. В колонке экспорта указано число комплектов с символом.
Во всех четырёх отсутствуют одни и те же семь функций.

| Платформа | Проверка | libtcod | SDL |
|---|---|---|---|
| Linux x64 | nm -D --defined-only | 510/517 | 18/18 в libtcod |
| macOS x64 | llvm-objdump --macho --exports-trie | 510/517 | 18/18 в libtcod |
| macOS arm64 | llvm-objdump --macho --exports-trie | 510/517 | 18/18 в libtcod |
| Windows x64 | llvm-readobj --coff-exports | 510/517 | 18/18 в SDL3.dll |

Отдельно проверена локальная сборка Linux x64 с SDL 3.4.20 в libSDL3.so.
Результаты по экспортам совпали. На Windows и macOS проверены таблицы экспортов
релизов upstream. Загрузка пакета, ABI и поведение на этих системах требуют запуска CI.

- Обёртка обозначена именем файла без суффикса `_native_calls.dart`. Учтены
  прямые ссылки на методы биндингов, включая передачу метода как callback.
  Внутренний `tileset` обращается к `TCOD_tileset_get_tile`, а публичный
  `getTile()` читает через `TCOD_tileset_get_tile_`.
- Статус «обычная» означает отсутствие `DeprecatedAttr` в AST Clang и известных
  исключений этого аудита. Это не гарантия стабильности или корректности.
- «Сценарий» означает, что во время `dart run tool/run_smoke_tests.dart`
  временная трассировка `TcodLibrary._lookupSymbol` зафиксировала запрос из обёртки
  (147 из 205). Это косвенное свидетельство, оно не гарантирует отдельную проверку
  результата каждого вызова. «Экспорт» означает, что сработала только
  [проверка доступности](../../smoke_test/bindings/symbol_resolution_native_smoke_test.dart).
  Для 58 используемых функций нужны дополнительные сценарии. Общий тест экспортов
  открывает библиотеки напрямую и в трассировку не входит.

## Исключены (13)

| Функция | Обёртка | Статус upstream | Экспорт | Smoke Linux |
|---|---|---|---|---|
| `TCOD_color_alpha_blend` | — | внутренняя | 0/4 | — |
| `TCOD_console_disable_keyboard_repeat` | — | устарела и пустая | 4/4 | — |
| `TCOD_console_resize_` | — | внутренняя | 0/4 | — |
| `TCOD_console_set_dirty` | — | устарела и пустая | 4/4 | — |
| `TCOD_console_set_keyboard_repeat` | — | устарела и пустая | 4/4 | — |
| `TCOD_context_new_` | — | внутренняя | 0/4 | — |
| `TCOD_heightmap_islandify` | — | устарела и пустая | 4/4 | — |
| `TCOD_mouse_includes_touch` | — | устарела и пустая | 4/4 | — |
| `TCOD_sys_startup` | — | пустая | 4/4 | — |
| `TCOD_tileset_notify_tile_changed` | tileset до удаления | внутренняя | 0/4 | — |
| `TCOD_tileset_observer_delete` | — | внутренняя | 0/4 | — |
| `TCOD_tileset_observer_new` | — | внутренняя | 0/4 | — |
| `TCOD_tileset_reserve` | tileset до удаления | внутренняя | 0/4 | — |

## Вызовы из lib/src (205)

| Функция | Обёртка | Статус upstream | Экспорт | Smoke Linux |
|---|---|---|---|---|
| `SDL_GetKeyboardState` | context_input | обычная | 4/4 | экспорт |
| `SDL_GetModState` | context_input | обычная | 4/4 | экспорт |
| `SDL_GetMouseState` | context_input | обычная | 4/4 | экспорт |
| `SDL_GetTicksNS` | context_input | обычная | 4/4 | экспорт |
| `SDL_GetWindowFlags` | context | обычная | 4/4 | экспорт |
| `SDL_HideWindow` | context | обычная | 4/4 | экспорт |
| `SDL_MaximizeWindow` | context | обычная | 4/4 | экспорт |
| `SDL_MinimizeWindow` | context | обычная | 4/4 | экспорт |
| `SDL_PollEvent` | context_event | обычная | 4/4 | сценарий |
| `SDL_PumpEvents` | context_event, context_input | обычная | 4/4 | экспорт |
| `SDL_RestoreWindow` | context | обычная | 4/4 | экспорт |
| `SDL_SetWindowBordered` | context | обычная | 4/4 | экспорт |
| `SDL_SetWindowFullscreen` | context | обычная | 4/4 | экспорт |
| `SDL_SetWindowMouseGrab` | context | обычная | 4/4 | экспорт |
| `SDL_SetWindowResizable` | context | обычная | 4/4 | экспорт |
| `SDL_ShowWindow` | context | обычная | 4/4 | экспорт |
| `SDL_WaitEvent` | context_event | обычная | 4/4 | экспорт |
| `SDL_WaitEventTimeout` | context_event | обычная | 4/4 | сценарий |
| `TCOD_bsp_contains` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_delete` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_father` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_find_node` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_is_leaf` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_left` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_new_with_size` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_remove_sons` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_resize` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_right` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_split_once` | bsp | обычная | 4/4 | сценарий |
| `TCOD_bsp_split_recursive` | bsp | обычная | 4/4 | сценарий |
| `TCOD_clear_error` | native_error | обычная | 4/4 | сценарий |
| `TCOD_color_HSV` | color | обычная | 4/4 | сценарий |
| `TCOD_color_add` | color | обычная | 4/4 | сценарий |
| `TCOD_color_gen_map` | color | обычная | 4/4 | сценарий |
| `TCOD_color_get_HSV` | color | обычная | 4/4 | сценарий |
| `TCOD_color_get_hue` | color | обычная | 4/4 | экспорт |
| `TCOD_color_get_saturation` | color | обычная | 4/4 | экспорт |
| `TCOD_color_get_value` | color | обычная | 4/4 | экспорт |
| `TCOD_color_lerp` | color | обычная | 4/4 | сценарий |
| `TCOD_color_multiply` | color | обычная | 4/4 | экспорт |
| `TCOD_color_multiply_scalar` | color | обычная | 4/4 | сценарий |
| `TCOD_color_scale_HSV` | color | обычная | 4/4 | экспорт |
| `TCOD_color_set_HSV` | color | обычная | 4/4 | экспорт |
| `TCOD_color_set_hue` | color | обычная | 4/4 | экспорт |
| `TCOD_color_set_saturation` | color | обычная | 4/4 | экспорт |
| `TCOD_color_set_value` | color | обычная | 4/4 | экспорт |
| `TCOD_color_shift_hue` | color | обычная | 4/4 | экспорт |
| `TCOD_color_subtract` | color | обычная | 4/4 | сценарий |
| `TCOD_console_blit` | console | обычная | 4/4 | экспорт |
| `TCOD_console_blit_key_color` | console | обычная | 4/4 | экспорт |
| `TCOD_console_clear` | console | обычная | 4/4 | сценарий |
| `TCOD_console_delete` | console | обычная | 4/4 | сценарий |
| `TCOD_console_draw_frame_rgb` | console | обычная | 4/4 | сценарий |
| `TCOD_console_draw_rect_rgb` | console | обычная | 4/4 | сценарий |
| `TCOD_console_get_char` | console | обычная | 4/4 | сценарий |
| `TCOD_console_get_char_background` | console | обычная | 4/4 | экспорт |
| `TCOD_console_get_char_foreground` | console | обычная | 4/4 | экспорт |
| `TCOD_console_get_height_rect_n` | console | обычная | 4/4 | сценарий |
| `TCOD_console_hline` | console | устарела | 4/4 | сценарий |
| `TCOD_console_new` | console | обычная | 4/4 | сценарий |
| `TCOD_console_printn` | console | обычная | 4/4 | сценарий |
| `TCOD_console_printn_rect` | console | обычная | 4/4 | сценарий |
| `TCOD_console_put_rgb` | console | обычная | 4/4 | экспорт |
| `TCOD_console_rect` | console | устарела | 4/4 | сценарий |
| `TCOD_console_vline` | console | устарела | 4/4 | сценарий |
| `TCOD_context_change_tileset` | context | обычная | 4/4 | сценарий |
| `TCOD_context_convert_event_coordinates` | context_event | обычная | 4/4 | сценарий |
| `TCOD_context_delete` | context | обычная | 4/4 | сценарий |
| `TCOD_context_get_renderer_type` | context | обычная | 4/4 | сценарий |
| `TCOD_context_get_sdl_window` | context | обычная | 4/4 | экспорт |
| `TCOD_context_new` | context | обычная | 4/4 | сценарий |
| `TCOD_context_present` | context | обычная | 4/4 | сценарий |
| `TCOD_context_recommended_console_size` | context | обычная | 4/4 | экспорт |
| `TCOD_context_save_screenshot` | context | обычная | 4/4 | сценарий |
| `TCOD_context_screen_pixel_to_tile_d` | context | обычная | 4/4 | сценарий |
| `TCOD_context_screen_pixel_to_tile_i` | context | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_compute` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_delete` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_get` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_get_distance` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_is_empty` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_new` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_path_set` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_path_walk` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_dijkstra_reverse` | dijkstra | обычная | 4/4 | экспорт |
| `TCOD_dijkstra_size` | dijkstra | обычная | 4/4 | сценарий |
| `TCOD_get_default_tileset` | tileset | обычная | 4/4 | экспорт |
| `TCOD_get_error` | native_error | обычная | 4/4 | экспорт |
| `TCOD_heightmap_add` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_add_fbm` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_add_hill` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_add_hm` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_add_voronoi` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_clamp` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_clear` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_copy` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_count_cells` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_delete` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_dig_bezier` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_dig_hill` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_get_interpolated_value` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_get_minmax` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_get_normal` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_get_slope` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_has_land_on_border` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_kernel_transform` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_lerp_hm` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_mid_point_displacement` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_multiply_hm` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_new` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_normalize` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_rain_erosion` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_scale` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_heightmap_scale_fbm` | heightmap | обычная | 4/4 | сценарий |
| `TCOD_image_blit` | image | обычная | 4/4 | экспорт |
| `TCOD_image_blit_2x` | image | обычная | 4/4 | сценарий |
| `TCOD_image_blit_rect` | image | обычная | 4/4 | экспорт |
| `TCOD_image_clear` | image | обычная | 4/4 | экспорт |
| `TCOD_image_delete` | image | обычная | 4/4 | сценарий |
| `TCOD_image_from_console` | image | обычная | 4/4 | экспорт |
| `TCOD_image_get_alpha` | image | обычная | 4/4 | сценарий |
| `TCOD_image_get_mipmap_pixel` | image | обычная | 4/4 | сценарий |
| `TCOD_image_get_pixel` | image | обычная | 4/4 | сценарий |
| `TCOD_image_get_size` | image | обычная | 4/4 | сценарий |
| `TCOD_image_hflip` | image | обычная | 4/4 | сценарий |
| `TCOD_image_invert` | image | обычная | 4/4 | сценарий |
| `TCOD_image_is_pixel_transparent` | image | обычная | 4/4 | сценарий |
| `TCOD_image_load` | image | обычная | 4/4 | сценарий |
| `TCOD_image_new` | image | обычная | 4/4 | сценарий |
| `TCOD_image_put_pixel` | image | обычная | 4/4 | сценарий |
| `TCOD_image_refresh_console` | image | обычная | 4/4 | экспорт |
| `TCOD_image_rotate90` | image | обычная | 4/4 | сценарий |
| `TCOD_image_save` | image | обычная | 4/4 | сценарий |
| `TCOD_image_scale` | image | обычная | 4/4 | сценарий |
| `TCOD_image_set_key_color` | image | обычная | 4/4 | сценарий |
| `TCOD_image_vflip` | image | обычная | 4/4 | сценарий |
| `TCOD_load_truetype_font_` | tileset | обычная | 4/4 | экспорт |
| `TCOD_map_clear` | map | обычная | 4/4 | сценарий |
| `TCOD_map_compute_fov` | map | обычная | 4/4 | сценарий |
| `TCOD_map_copy` | map | обычная | 4/4 | экспорт |
| `TCOD_map_delete` | map | обычная | 4/4 | сценарий |
| `TCOD_map_is_in_fov` | map | обычная | 4/4 | сценарий |
| `TCOD_map_is_transparent` | map | обычная | 4/4 | экспорт |
| `TCOD_map_is_walkable` | map | обычная | 4/4 | экспорт |
| `TCOD_map_new` | map | обычная | 4/4 | сценарий |
| `TCOD_map_set_in_fov` | map | обычная | 4/4 | экспорт |
| `TCOD_map_set_properties` | map | обычная | 4/4 | сценарий |
| `TCOD_noise_delete` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get` | noise | обычная | 4/4 | экспорт |
| `TCOD_noise_get_ex` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get_fbm` | noise | обычная | 4/4 | экспорт |
| `TCOD_noise_get_fbm_ex` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get_fbm_vectorized` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get_turbulence` | noise | обычная | 4/4 | экспорт |
| `TCOD_noise_get_turbulence_ex` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get_turbulence_vectorized` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_get_vectorized` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_new` | noise | обычная | 4/4 | сценарий |
| `TCOD_noise_set_type` | noise | обычная | 4/4 | сценарий |
| `TCOD_path_compute` | path | обычная | 4/4 | сценарий |
| `TCOD_path_delete` | path | обычная | 4/4 | сценарий |
| `TCOD_path_get` | path | обычная | 4/4 | сценарий |
| `TCOD_path_get_destination` | path | обычная | 4/4 | сценарий |
| `TCOD_path_get_origin` | path | обычная | 4/4 | сценарий |
| `TCOD_path_is_empty` | path | обычная | 4/4 | сценарий |
| `TCOD_path_new_using_map` | path | обычная | 4/4 | сценарий |
| `TCOD_path_reverse` | path | обычная | 4/4 | экспорт |
| `TCOD_path_size` | path | обычная | 4/4 | сценарий |
| `TCOD_path_walk` | path | обычная | 4/4 | сценарий |
| `TCOD_pf_compute` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_compute_step` | pathfinder | заброшена | 4/4 | экспорт |
| `TCOD_pf_delete` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_new` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_recompile` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_set_distance_pointer` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_set_graph2d_pointer` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_pf_set_traversal_pointer` | pathfinder | заброшена | 4/4 | сценарий |
| `TCOD_random_delete` | random | обычная | 4/4 | сценарий |
| `TCOD_random_dice_new` | random | обычная | 4/4 | сценарий |
| `TCOD_random_dice_roll` | random | обычная | 4/4 | сценарий |
| `TCOD_random_dice_roll_s` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_double` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_double_mean` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_float` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_float_mean` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_int` | random | обычная | 4/4 | сценарий |
| `TCOD_random_get_int_mean` | random | обычная | 4/4 | сценарий |
| `TCOD_random_new` | random | обычная | 4/4 | экспорт |
| `TCOD_random_new_from_seed` | random | обычная | 4/4 | сценарий |
| `TCOD_random_restore` | random | обычная | 4/4 | сценарий |
| `TCOD_random_save` | random | обычная | 4/4 | сценарий |
| `TCOD_random_set_distribution` | random | обычная | 4/4 | сценарий |
| `TCOD_set_default_tileset` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_assign_tile` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_delete` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_get_tile` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_get_tile_` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_get_tile_height_` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_get_tile_width_` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_load` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_load_fallback_font_` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_load_mem` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_load_raw` | tileset | обычная | 4/4 | экспорт |
| `TCOD_tileset_new` | tileset | обычная | 4/4 | сценарий |
| `TCOD_tileset_set_tile_` | tileset | обычная | 4/4 | сценарий |

## Только в тестах инвентаря (5)

| Функция | Обёртка | Статус upstream | Экспорт | Smoke Linux |
|---|---|---|---|---|
| `TCOD_bsp_traverse_in_order` | — | обычная | 4/4 | экспорт |
| `TCOD_bsp_traverse_inverted_level_order` | — | обычная | 4/4 | экспорт |
| `TCOD_bsp_traverse_level_order` | — | обычная | 4/4 | экспорт |
| `TCOD_bsp_traverse_post_order` | — | обычная | 4/4 | экспорт |
| `TCOD_bsp_traverse_pre_order` | — | обычная | 4/4 | экспорт |

## Без прямых вызовов (312)

| Функция | Обёртка | Статус upstream | Экспорт | Smoke Linux |
|---|---|---|---|---|
| `TCOD_bsp_new` | — | обычная | 4/4 | экспорт |
| `TCOD_close_library` | — | устарела | 4/4 | экспорт |
| `TCOD_color_RGB` | — | устарела | 4/4 | экспорт |
| `TCOD_color_equals` | — | обычная | 4/4 | экспорт |
| `TCOD_condition_broadcast` | — | устарела | 4/4 | экспорт |
| `TCOD_condition_delete` | — | устарела | 4/4 | экспорт |
| `TCOD_condition_new` | — | устарела | 4/4 | экспорт |
| `TCOD_condition_signal` | — | устарела | 4/4 | экспорт |
| `TCOD_condition_wait` | — | устарела | 4/4 | экспорт |
| `TCOD_console_check_for_keypress` | — | устарела | 4/4 | экспорт |
| `TCOD_console_credits` | — | устарела | 4/4 | экспорт |
| `TCOD_console_credits_render` | — | устарела | 4/4 | экспорт |
| `TCOD_console_credits_render_ex` | — | обычная | 4/4 | экспорт |
| `TCOD_console_credits_reset` | — | устарела | 4/4 | экспорт |
| `TCOD_console_flush` | — | обычная | 4/4 | экспорт |
| `TCOD_console_flush_ex` | — | обычная | 4/4 | экспорт |
| `TCOD_console_from_file` | — | обычная | 4/4 | экспорт |
| `TCOD_console_from_xp` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_alignment` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_background_flag` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_default_background` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_default_foreground` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_fade` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_fading_color` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_height` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_height_rect` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_height_rect_fmt` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_height_rect_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_get_height_rect_wn` | — | обычная | 4/4 | экспорт |
| `TCOD_console_get_width` | — | обычная | 4/4 | экспорт |
| `TCOD_console_has_mouse_focus` | — | устарела | 4/4 | экспорт |
| `TCOD_console_init_root` | — | устарела | 4/4 | экспорт |
| `TCOD_console_init_root_` | — | устарела | 4/4 | экспорт |
| `TCOD_console_is_active` | — | устарела | 4/4 | экспорт |
| `TCOD_console_is_fullscreen` | — | устарела | 4/4 | экспорт |
| `TCOD_console_is_key_pressed` | — | устарела | 4/4 | экспорт |
| `TCOD_console_is_window_closed` | — | устарела | 4/4 | экспорт |
| `TCOD_console_list_from_xp` | — | устарела | 4/4 | экспорт |
| `TCOD_console_list_save_xp` | — | устарела | 4/4 | экспорт |
| `TCOD_console_load_apf` | — | обычная | 4/4 | экспорт |
| `TCOD_console_load_asc` | — | обычная | 4/4 | экспорт |
| `TCOD_console_load_xp` | — | обычная | 4/4 | экспорт |
| `TCOD_console_map_ascii_code_to_font` | — | устарела | 4/4 | экспорт |
| `TCOD_console_map_ascii_codes_to_font` | — | устарела | 4/4 | экспорт |
| `TCOD_console_map_string_to_font` | — | устарела | 4/4 | экспорт |
| `TCOD_console_map_string_to_font_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_ex` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_ex_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_frame` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_rect` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_rect_ex` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_rect_ex_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_rect_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_print_utf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printf_ex` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printf_frame` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printf_rect` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printf_rect_ex` | — | устарела | 4/4 | экспорт |
| `TCOD_console_printn_frame` | — | устарела | 4/4 | экспорт |
| `TCOD_console_put_char` | — | устарела | 4/4 | экспорт |
| `TCOD_console_put_char_ex` | — | устарела | 4/4 | экспорт |
| `TCOD_console_save_apf` | — | обычная | 4/4 | экспорт |
| `TCOD_console_save_asc` | — | обычная | 4/4 | экспорт |
| `TCOD_console_save_xp` | — | обычная | 4/4 | экспорт |
| `TCOD_console_set_alignment` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_background_flag` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_char` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_char_background` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_char_foreground` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_color_control` | — | обычная | 4/4 | экспорт |
| `TCOD_console_set_custom_font` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_default_background` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_default_foreground` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_fade` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_fullscreen` | — | устарела | 4/4 | экспорт |
| `TCOD_console_set_key_color` | — | обычная | 4/4 | экспорт |
| `TCOD_console_set_window_title` | — | устарела | 4/4 | экспорт |
| `TCOD_console_vprintf` | — | устарела | 4/4 | экспорт |
| `TCOD_console_vprintf_rect` | — | устарела | 4/4 | экспорт |
| `TCOD_console_wait_for_keypress` | — | устарела | 4/4 | экспорт |
| `TCOD_context_get_sdl_renderer` | — | обычная | 4/4 | экспорт |
| `TCOD_context_screen_capture` | — | обычная | 4/4 | экспорт |
| `TCOD_context_screen_capture_alloc` | — | обычная | 4/4 | экспорт |
| `TCOD_context_set_mouse_transform` | — | обычная | 4/4 | экспорт |
| `TCOD_dijkstra_new_using_function` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_clear` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_new` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_pop` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_push` | — | обычная | 4/4 | экспорт |
| `TCOD_frontier_size` | — | обычная | 4/4 | экспорт |
| `TCOD_get_function_address` | — | устарела | 4/4 | экспорт |
| `TCOD_heap_clear` | — | обычная | 4/4 | экспорт |
| `TCOD_heap_init` | — | обычная | 4/4 | экспорт |
| `TCOD_heap_uninit` | — | обычная | 4/4 | экспорт |
| `TCOD_heightmap_kernel_transform_out` | — | обычная | 4/4 | экспорт |
| `TCOD_heightmap_threshold_mask` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_expect_token_type` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_expect_token_value` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_get_last_javadoc` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_get_token_name` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_hextoint` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_new` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_new_intern` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_parse` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_parse_until_token_type` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_parse_until_token_value` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_restore` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_savepoint` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_set_data_buffer` | — | обычная | 4/4 | экспорт |
| `TCOD_lex_set_data_file` | — | обычная | 4/4 | экспорт |
| `TCOD_line` | — | обычная | 4/4 | экспорт |
| `TCOD_line_init` | — | устарела | 4/4 | экспорт |
| `TCOD_line_init_mt` | — | обычная | 4/4 | экспорт |
| `TCOD_line_mt` | — | устарела | 4/4 | экспорт |
| `TCOD_line_step` | — | устарела | 4/4 | экспорт |
| `TCOD_line_step_mt` | — | обычная | 4/4 | экспорт |
| `TCOD_list_add_all` | — | обычная | 4/4 | экспорт |
| `TCOD_list_allocate` | — | устарела | 4/4 | экспорт |
| `TCOD_list_begin` | — | обычная | 4/4 | экспорт |
| `TCOD_list_clear` | — | обычная | 4/4 | экспорт |
| `TCOD_list_clear_and_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_list_contains` | — | обычная | 4/4 | экспорт |
| `TCOD_list_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_list_duplicate` | — | обычная | 4/4 | экспорт |
| `TCOD_list_end` | — | обычная | 4/4 | экспорт |
| `TCOD_list_get` | — | обычная | 4/4 | экспорт |
| `TCOD_list_insert_before` | — | обычная | 4/4 | экспорт |
| `TCOD_list_is_empty` | — | обычная | 4/4 | экспорт |
| `TCOD_list_new` | — | устарела | 4/4 | экспорт |
| `TCOD_list_peek` | — | обычная | 4/4 | экспорт |
| `TCOD_list_pop` | — | обычная | 4/4 | экспорт |
| `TCOD_list_push` | — | обычная | 4/4 | экспорт |
| `TCOD_list_remove` | — | обычная | 4/4 | экспорт |
| `TCOD_list_remove_fast` | — | обычная | 4/4 | экспорт |
| `TCOD_list_remove_iterator` | — | обычная | 4/4 | экспорт |
| `TCOD_list_remove_iterator_fast` | — | обычная | 4/4 | экспорт |
| `TCOD_list_reverse` | — | обычная | 4/4 | экспорт |
| `TCOD_list_set` | — | обычная | 4/4 | экспорт |
| `TCOD_list_size` | — | обычная | 4/4 | экспорт |
| `TCOD_load_bdf` | — | обычная | 4/4 | экспорт |
| `TCOD_load_bdf_memory` | — | обычная | 4/4 | экспорт |
| `TCOD_load_library` | — | устарела | 4/4 | экспорт |
| `TCOD_load_xp` | — | обычная | 4/4 | экспорт |
| `TCOD_load_xp_from_memory` | — | обычная | 4/4 | экспорт |
| `TCOD_log_verbose_` | — | обычная | 4/4 | экспорт |
| `TCOD_log_verbose_fmt_` | — | обычная | 4/4 | экспорт |
| `TCOD_map_get_height` | — | обычная | 4/4 | экспорт |
| `TCOD_map_get_nb_cells` | — | обычная | 4/4 | экспорт |
| `TCOD_map_get_width` | — | обычная | 4/4 | экспорт |
| `TCOD_minheap_heapify` | — | обычная | 4/4 | экспорт |
| `TCOD_minheap_pop` | — | обычная | 4/4 | экспорт |
| `TCOD_minheap_push` | — | обычная | 4/4 | экспорт |
| `TCOD_mouse_get_status` | — | устарела | 4/4 | экспорт |
| `TCOD_mouse_is_cursor_visible` | — | устарела | 4/4 | экспорт |
| `TCOD_mouse_move` | — | устарела | 4/4 | экспорт |
| `TCOD_mouse_show_cursor` | — | устарела | 4/4 | экспорт |
| `TCOD_mutex_delete` | — | устарела | 4/4 | экспорт |
| `TCOD_mutex_in` | — | устарела | 4/4 | экспорт |
| `TCOD_mutex_new` | — | устарела | 4/4 | экспорт |
| `TCOD_mutex_out` | — | устарела | 4/4 | экспорт |
| `TCOD_namegen_destroy` | — | обычная | 4/4 | экспорт |
| `TCOD_namegen_generate` | — | обычная | 4/4 | экспорт |
| `TCOD_namegen_generate_custom` | — | обычная | 4/4 | экспорт |
| `TCOD_namegen_get_sets` | — | обычная | 4/4 | экспорт |
| `TCOD_namegen_parse` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_bool_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_char_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_color_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_dice_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_float_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_integer_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_property_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_string_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parse_value_list_value` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_error` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_bool_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_char_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_color_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_custom_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_dice_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_dice_property_py` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_float_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_int_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_list_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_get_string_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_has_property` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_new` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_new_custom_type` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_new_struct` | — | обычная | 4/4 | экспорт |
| `TCOD_parser_run` | — | обычная | 4/4 | экспорт |
| `TCOD_path_new_using_function` | — | обычная | 4/4 | экспорт |
| `TCOD_printf_rgb` | — | обычная | 4/4 | экспорт |
| `TCOD_printn_rgb` | — | обычная | 4/4 | экспорт |
| `TCOD_quit` | — | обычная | 4/4 | экспорт |
| `TCOD_random_get_instance` | — | обычная | 4/4 | экспорт |
| `TCOD_renderer_init_sdl2` | — | обычная | 4/4 | экспорт |
| `TCOD_renderer_init_sdl3` | — | обычная | 4/4 | экспорт |
| `TCOD_save_xp` | — | обычная | 4/4 | экспорт |
| `TCOD_save_xp_to_memory` | — | обычная | 4/4 | экспорт |
| `TCOD_sdl2_atlas_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_sdl2_atlas_new` | — | обычная | 4/4 | экспорт |
| `TCOD_sdl2_render_texture` | — | обычная | 4/4 | экспорт |
| `TCOD_sdl2_render_texture_setup` | — | обычная | 4/4 | экспорт |
| `TCOD_semaphore_delete` | — | устарела | 4/4 | экспорт |
| `TCOD_semaphore_lock` | — | устарела | 4/4 | экспорт |
| `TCOD_semaphore_new` | — | устарела | 4/4 | экспорт |
| `TCOD_semaphore_unlock` | — | устарела | 4/4 | экспорт |
| `TCOD_set_error` | — | обычная | 4/4 | экспорт |
| `TCOD_set_errorf` | — | обычная | 4/4 | экспорт |
| `TCOD_set_log_callback` | — | обычная | 4/4 | экспорт |
| `TCOD_set_log_level` | — | обычная | 4/4 | экспорт |
| `TCOD_strcasecmp` | — | обычная | 4/4 | экспорт |
| `TCOD_strdup` | — | обычная | 4/4 | экспорт |
| `TCOD_strncasecmp` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_flag` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_list_property` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_property` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_structure` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_value_list` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_add_value_list_sized` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_get_name` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_get_type` | — | обычная | 4/4 | экспорт |
| `TCOD_struct_is_mandatory` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_accumulate_console` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_accumulate_console_` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_check_for_event` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_clipboard_get` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_clipboard_set` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_create_directory` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_delete_directory` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_delete_file` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_elapsed_milli` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_elapsed_seconds` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_file_exists` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_force_fullscreen_resolution` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_SDL_renderer` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_get_SDL_window` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_get_char_size` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_current_resolution` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_directory_content` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_fps` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_fullscreen_offsets` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_internal_console` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_get_internal_context` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_get_last_frame_length` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_num_cores` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_renderer` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_sdl_renderer` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_get_sdl_window` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_is_directory` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_process_key_event` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_process_mouse_event` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_read_file` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_register_SDL_renderer` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_save_screenshot` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_set_fps` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_set_renderer` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_shutdown` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_sleep_milli` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_update_char` | — | обычная | 4/4 | экспорт |
| `TCOD_sys_wait_for_event` | — | устарела | 4/4 | экспорт |
| `TCOD_sys_write_file` | — | устарела | 4/4 | экспорт |
| `TCOD_text_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_text_get` | — | обычная | 4/4 | экспорт |
| `TCOD_text_init` | — | обычная | 4/4 | экспорт |
| `TCOD_text_init2` | — | обычная | 4/4 | экспорт |
| `TCOD_text_render` | — | обычная | 4/4 | экспорт |
| `TCOD_text_reset` | — | обычная | 4/4 | экспорт |
| `TCOD_text_set_colors` | — | обычная | 4/4 | экспорт |
| `TCOD_text_set_pos` | — | обычная | 4/4 | экспорт |
| `TCOD_text_set_properties` | — | обычная | 4/4 | экспорт |
| `TCOD_text_update` | — | обычная | 4/4 | экспорт |
| `TCOD_thread_delete` | — | устарела | 4/4 | экспорт |
| `TCOD_thread_new` | — | устарела | 4/4 | экспорт |
| `TCOD_thread_wait` | — | устарела | 4/4 | экспорт |
| `TCOD_tileset_load_truetype_` | — | устарела | 4/4 | экспорт |
| `TCOD_tileset_render_to_surface` | — | обычная | 4/4 | экспорт |
| `TCOD_tree_add_son` | — | обычная | 4/4 | экспорт |
| `TCOD_tree_new` | — | обычная | 4/4 | экспорт |
| `TCOD_viewport_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_viewport_new` | — | обычная | 4/4 | экспорт |
| `TCOD_vprintf_rgb` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_delete` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_char` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_color` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_console` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_current_bytes` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_data` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_float` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_image` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_int` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_random` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_remaining_bytes` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_get_string` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_load_from_file` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_new` | — | устарела | 4/4 | экспорт |
| `TCOD_zip_put_char` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_color` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_console` | — | устарела | 4/4 | экспорт |
| `TCOD_zip_put_data` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_float` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_image` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_int` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_random` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_put_string` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_save_to_file` | — | обычная | 4/4 | экспорт |
| `TCOD_zip_skip_bytes` | — | обычная | 4/4 | экспорт |
