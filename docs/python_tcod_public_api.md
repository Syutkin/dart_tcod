# `python-tcod` API vs Current `dart_tcod`

Reference inventory of the modern public API exposed by the official `python-tcod` documentation, annotated with the closest currently implemented public `dart_tcod` API where one exists.

Sources:

- `python-tcod 21.2` Sphinx inventory: `https://python-tcod.readthedocs.io/en/latest/objects.inv`
- API index: `https://python-tcod.readthedocs.io/en/latest/`
- General index: `https://python-tcod.readthedocs.io/en/latest/genindex.html`
- Module pages under `https://python-tcod.readthedocs.io/en/latest/tcod/`

Inventory rules:

- Entries are generated from documented Sphinx `py:*` objects in the official inventory.
- Deprecated and legacy compatibility APIs are intentionally omitted.
- Python `__dunder__` protocol methods are marked `not applicable` unless an explicit Dart idiom is already exposed.
- `Dart status` values are `implemented`, `partial`, `not implemented`, or `not applicable`.

Total modern Python API entries listed here: 853.

Dart status summary:

- `implemented`: 152
- `partial`: 88
- `not implemented`: 491
- `not applicable`: 122

## tcod.bsp

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.bsp` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.bsp.BSP` | class | implemented | TcodBsp.create(...) |
| `tcod.bsp.BSP.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.bsp.BSP.children` | property | implemented | TcodBsp.children |
| `tcod.bsp.BSP.contains` | method | implemented | TcodBsp.contains(...) |
| `tcod.bsp.BSP.find_node` | method | implemented | TcodBsp.findNode(...) |
| `tcod.bsp.BSP.height` | property | implemented | TcodBsp.height |
| `tcod.bsp.BSP.horizontal` | property | implemented | TcodBsp.horizontal |
| `tcod.bsp.BSP.in_order` | method | implemented | TcodBsp.inOrder() |
| `tcod.bsp.BSP.inverted_level_order` | method | implemented | TcodBsp.invertedLevelOrder() |
| `tcod.bsp.BSP.level` | property | implemented | TcodBsp.level |
| `tcod.bsp.BSP.level_order` | method | implemented | TcodBsp.levelOrder() |
| `tcod.bsp.BSP.parent` | property | implemented | TcodBsp.parent |
| `tcod.bsp.BSP.position` | property | implemented | TcodBsp.position |
| `tcod.bsp.BSP.post_order` | method | implemented | TcodBsp.postOrder() |
| `tcod.bsp.BSP.pre_order` | method | implemented | TcodBsp.preOrder() |
| `tcod.bsp.BSP.split_once` | method | implemented | TcodBsp.splitOnce(...) |
| `tcod.bsp.BSP.split_recursive` | method | implemented | TcodBsp.splitRecursive(...) |
| `tcod.bsp.BSP.width` | property | implemented | TcodBsp.width |
| `tcod.bsp.BSP.x` | property | implemented | TcodBsp.x |
| `tcod.bsp.BSP.y` | property | implemented | TcodBsp.y |

## tcod.console

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.console` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.console.Console` | class | implemented | TcodConsole.create(...) |
| `tcod.console.Console.__bool__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__enter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__exit__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__getstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__setstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.__str__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.console.Console.bg` | property | partial | Use TcodConsole.getBackground(...), setBackground(...), or tilesRgb. |
| `tcod.console.Console.blit` | method | implemented | TcodConsole.blit(...) |
| `tcod.console.Console.ch` | property | partial | Use TcodConsole.getChar(...), setChar(...), or tilesRgb. |
| `tcod.console.Console.clear` | method | implemented | TcodConsole.clear() |
| `tcod.console.Console.close` | method | implemented | TcodConsole.dispose() |
| `tcod.console.Console.console_c` | property | not implemented |  |
| `tcod.console.Console.draw_frame` | method | implemented | TcodConsole.drawFrame(...) |
| `tcod.console.Console.draw_rect` | method | implemented | TcodConsole.drawRect(...) |
| `tcod.console.Console.draw_semigraphics` | method | not implemented |  |
| `tcod.console.Console.DTYPE` | constant | not implemented |  |
| `tcod.console.Console.fg` | property | partial | Use TcodConsole.getForeground(...), setForeground(...), or tilesRgb. |
| `tcod.console.Console.get_height_rect` | method | implemented | TcodConsole.getHeightRect(...) |
| `tcod.console.Console.height` | property | implemented | TcodConsole.height |
| `tcod.console.Console.hline` | method | implemented | TcodConsole.hLine(...) |
| `tcod.console.Console.print` | method | implemented | TcodConsole.print(...) |
| `tcod.console.Console.print_` | method | partial | Covered by TcodConsole.print(...). |
| `tcod.console.Console.print_frame` | method | implemented | TcodConsole.drawFrame(...) |
| `tcod.console.Console.print_rect` | method | implemented | TcodConsole.printRect(...) |
| `tcod.console.Console.put_char` | method | implemented | TcodConsole.putCharEx(...) / setChar(...) |
| `tcod.console.Console.rect` | method | implemented | TcodConsole.rect(...) |
| `tcod.console.Console.rgb` | property | partial | Use TcodConsole.tilesRgb. |
| `tcod.console.Console.rgba` | property | partial | Dart exposes RGB tiles without alpha as TcodConsole.tilesRgb. |
| `tcod.console.Console.vline` | method | implemented | TcodConsole.vLine(...) |
| `tcod.console.Console.width` | property | implemented | TcodConsole.width |
| `tcod.console.get_height_rect` | function | implemented | TcodConsole.getHeightRect(...) |
| `tcod.console.load_xp` | function | not implemented |  |
| `tcod.console.rgb_graphic` | constant | not implemented |  |
| `tcod.console.rgba_graphic` | constant | not implemented |  |
| `tcod.console.save_xp` | function | not implemented |  |

## tcod.context

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.context` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.context.Context` | class | implemented | TcodContext.create(...) |
| `tcod.context.Context.__enter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.context.Context.__exit__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.context.Context.__reduce__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.context.Context.change_tileset` | method | implemented | TcodContext.changeTileset(...) |
| `tcod.context.Context.close` | method | implemented | TcodContext.dispose() |
| `tcod.context.Context.convert_event` | method | partial | Mouse coordinate conversion is applied by pollEvent/waitForEvent. |
| `tcod.context.Context.new_console` | method | partial | Use TcodConsole.create(...) separately. |
| `tcod.context.Context.pixel_to_subtile` | method | implemented | TcodContext.screenPixelToTileDouble(...) |
| `tcod.context.Context.pixel_to_tile` | method | implemented | TcodContext.screenPixelToTileInt(...) |
| `tcod.context.Context.present` | method | implemented | TcodContext.present(...) |
| `tcod.context.Context.recommended_console_size` | method | implemented | TcodContext.recommendedConsoleSize(...) |
| `tcod.context.Context.renderer_type` | property | implemented | TcodContext.rendererType |
| `tcod.context.Context.save_screenshot` | method | implemented | TcodContext.saveScreenshot(...) |
| `tcod.context.Context.sdl_atlas` | property | not implemented |  |
| `tcod.context.Context.sdl_renderer` | property | not implemented |  |
| `tcod.context.Context.sdl_window` | property | not implemented |  |
| `tcod.context.Context.sdl_window_p` | property | not implemented |  |
| `tcod.context.new` | function | implemented | TcodContext.create(...) |
| `tcod.context.RENDERER_OPENGL` | constant | not implemented |  |
| `tcod.context.RENDERER_OPENGL2` | constant | partial | Closest current option is TcodRendererType.glsl. |
| `tcod.context.RENDERER_SDL` | constant | not implemented |  |
| `tcod.context.RENDERER_SDL2` | constant | implemented | TcodRendererType.sdl |
| `tcod.context.RENDERER_XTERM` | constant | implemented | TcodRendererType.xterm |
| `tcod.context.SDL_WINDOW_ALLOW_HIGHDPI` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_BORDERLESS` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_FULLSCREEN` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_HIDDEN` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_INPUT_GRABBED` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_MAXIMIZED` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_MINIMIZED` | constant | not implemented |  |
| `tcod.context.SDL_WINDOW_RESIZABLE` | constant | not implemented |  |

## tcod.event

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.event` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.event.add_watch` | function | not implemented |  |
| `tcod.event.ControllerAxis` | class | not implemented |  |
| `tcod.event.ControllerAxis.axis` | property | not implemented |  |
| `tcod.event.ControllerAxis.controller` | property | not implemented |  |
| `tcod.event.ControllerAxis.sdl_event` | property | not implemented |  |
| `tcod.event.ControllerAxis.timestamp` | property | not implemented |  |
| `tcod.event.ControllerAxis.timestamp_ns` | property | not implemented |  |
| `tcod.event.ControllerAxis.value` | property | not implemented |  |
| `tcod.event.ControllerAxis.which` | property | not implemented |  |
| `tcod.event.ControllerButton` | class | not implemented |  |
| `tcod.event.ControllerButton.button` | property | not implemented |  |
| `tcod.event.ControllerButton.controller` | property | not implemented |  |
| `tcod.event.ControllerButton.pressed` | property | not implemented |  |
| `tcod.event.ControllerButton.sdl_event` | property | not implemented |  |
| `tcod.event.ControllerButton.timestamp` | property | not implemented |  |
| `tcod.event.ControllerButton.timestamp_ns` | property | not implemented |  |
| `tcod.event.ControllerButton.which` | property | not implemented |  |
| `tcod.event.ControllerDevice` | class | not implemented |  |
| `tcod.event.ControllerDevice.controller` | property | not implemented |  |
| `tcod.event.ControllerDevice.sdl_event` | property | not implemented |  |
| `tcod.event.ControllerDevice.timestamp` | property | not implemented |  |
| `tcod.event.ControllerDevice.timestamp_ns` | property | not implemented |  |
| `tcod.event.ControllerDevice.which` | property | not implemented |  |
| `tcod.event.ControllerEvent` | class | not implemented |  |
| `tcod.event.ControllerEvent.controller` | property | not implemented |  |
| `tcod.event.ControllerEvent.sdl_event` | property | not implemented |  |
| `tcod.event.ControllerEvent.timestamp` | property | not implemented |  |
| `tcod.event.ControllerEvent.timestamp_ns` | property | not implemented |  |
| `tcod.event.ControllerEvent.which` | property | not implemented |  |
| `tcod.event.Event` | class | implemented | TcodContextEvent |
| `tcod.event.Event.sdl_event` | property | not implemented |  |
| `tcod.event.Event.timestamp` | property | implemented | TcodContextEvent.timestamp |
| `tcod.event.Event.timestamp_ns` | property | implemented | TcodContextEvent.timestampNs |
| `tcod.event.EventDispatch.__class_getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.EventDispatch.dispatch` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controlleraxismotion` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controllerbuttondown` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controllerbuttonup` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controllerdeviceadded` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controllerdeviceremapped` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_controllerdeviceremoved` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joyaxismotion` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joyballmotion` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joybuttondown` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joybuttonup` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joydeviceadded` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joydeviceremoved` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_joyhatmotion` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_keydown` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_keyup` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_mousebuttondown` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_mousebuttonup` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_mousemotion` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_mousewheel` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_quit` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_textinput` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowclose` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowenter` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowexposed` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowfocusgained` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowfocuslost` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowhidden` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowleave` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowmaximized` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowminimized` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowmoved` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowresized` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowrestored` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.EventDispatch.ev_windowshown` | method | not applicable | Python dispatch helper; no direct Dart equivalent planned. |
| `tcod.event.get` | function | implemented | TcodContext.pollEvent() |
| `tcod.event.get_keyboard_state` | function | not implemented |  |
| `tcod.event.get_modifier_state` | function | not implemented |  |
| `tcod.event.get_mouse_state` | function | not implemented |  |
| `tcod.event.JoystickAxis` | class | not implemented |  |
| `tcod.event.JoystickAxis.axis` | property | not implemented |  |
| `tcod.event.JoystickAxis.joystick` | property | not implemented |  |
| `tcod.event.JoystickAxis.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickAxis.timestamp` | property | not implemented |  |
| `tcod.event.JoystickAxis.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickAxis.value` | property | not implemented |  |
| `tcod.event.JoystickAxis.which` | property | not implemented |  |
| `tcod.event.JoystickBall` | class | not implemented |  |
| `tcod.event.JoystickBall.ball` | property | not implemented |  |
| `tcod.event.JoystickBall.dx` | property | not implemented |  |
| `tcod.event.JoystickBall.dy` | property | not implemented |  |
| `tcod.event.JoystickBall.joystick` | property | not implemented |  |
| `tcod.event.JoystickBall.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickBall.timestamp` | property | not implemented |  |
| `tcod.event.JoystickBall.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickBall.which` | property | not implemented |  |
| `tcod.event.JoystickButton` | class | not implemented |  |
| `tcod.event.JoystickButton.button` | property | not implemented |  |
| `tcod.event.JoystickButton.joystick` | property | not implemented |  |
| `tcod.event.JoystickButton.pressed` | property | not implemented |  |
| `tcod.event.JoystickButton.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickButton.timestamp` | property | not implemented |  |
| `tcod.event.JoystickButton.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickButton.which` | property | not implemented |  |
| `tcod.event.JoystickDevice` | class | not implemented |  |
| `tcod.event.JoystickDevice.joystick` | property | not implemented |  |
| `tcod.event.JoystickDevice.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickDevice.timestamp` | property | not implemented |  |
| `tcod.event.JoystickDevice.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickDevice.which` | property | not implemented |  |
| `tcod.event.JoystickEvent` | class | not implemented |  |
| `tcod.event.JoystickEvent.joystick` | property | not implemented |  |
| `tcod.event.JoystickEvent.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickEvent.timestamp` | property | not implemented |  |
| `tcod.event.JoystickEvent.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickEvent.which` | property | not implemented |  |
| `tcod.event.JoystickHat` | class | not implemented |  |
| `tcod.event.JoystickHat.joystick` | property | not implemented |  |
| `tcod.event.JoystickHat.sdl_event` | property | not implemented |  |
| `tcod.event.JoystickHat.timestamp` | property | not implemented |  |
| `tcod.event.JoystickHat.timestamp_ns` | property | not implemented |  |
| `tcod.event.JoystickHat.which` | property | not implemented |  |
| `tcod.event.JoystickHat.x` | property | not implemented |  |
| `tcod.event.JoystickHat.y` | property | not implemented |  |
| `tcod.event.KeyboardEvent` | class | implemented | TcodKeyboardEvent |
| `tcod.event.KeyboardEvent.mod` | property | implemented | TcodKeyboardEvent.modifiers / hasModifier(...) |
| `tcod.event.KeyboardEvent.pressed` | property | implemented | TcodKeyboardEvent.isDown |
| `tcod.event.KeyboardEvent.repeat` | property | implemented | TcodKeyboardEvent.isRepeat |
| `tcod.event.KeyboardEvent.scancode` | property | implemented | TcodKeyboardEvent.scancode / scancodeValue |
| `tcod.event.KeyboardEvent.sdl_event` | property | not implemented |  |
| `tcod.event.KeyboardEvent.sym` | property | implemented | TcodKeyboardEvent.keycode |
| `tcod.event.KeyboardEvent.timestamp` | property | implemented | TcodKeyboardEvent.timestamp |
| `tcod.event.KeyboardEvent.timestamp_ns` | property | implemented | TcodKeyboardEvent.timestampNs |
| `tcod.event.KeyboardEvent.which` | property | implemented | TcodKeyboardEvent.which |
| `tcod.event.KeyboardEvent.window_id` | property | implemented | TcodKeyboardEvent.windowId |
| `tcod.event.KeyDown` | class | implemented | TcodKeyboardEvent.isDown == true |
| `tcod.event.KeyDown.mod` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.pressed` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.repeat` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.scancode` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.sdl_event` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.sym` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.timestamp` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.timestamp_ns` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.which` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyDown.window_id` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeySym` | enum | not implemented | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| `tcod.event.KeySym.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.KeySym.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.KeySym.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.KeySym.keysym` | property | not implemented | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| `tcod.event.KeySym.label` | property | not implemented | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| `tcod.event.KeySym.scancode` | property | not implemented | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| `tcod.event.KeyUp` | class | implemented | TcodKeyboardEvent.isDown == false |
| `tcod.event.KeyUp.mod` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.pressed` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.repeat` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.scancode` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.sdl_event` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.sym` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.timestamp` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.timestamp_ns` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.which` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.KeyUp.window_id` | property | partial | Covered by TcodKeyboardEvent plus isDown. |
| `tcod.event.Modifier` | enum | implemented | TcodKeyModifier |
| `tcod.event.Modifier.ALT` | constant | implemented | TcodKeyModifier.alt |
| `tcod.event.Modifier.CAPS` | constant | implemented | TcodKeyModifier.capsLock |
| `tcod.event.Modifier.CTRL` | constant | implemented | TcodKeyModifier.ctrl |
| `tcod.event.Modifier.GUI` | constant | implemented | TcodKeyModifier.gui |
| `tcod.event.Modifier.LALT` | constant | implemented | TcodKeyModifier.leftAlt |
| `tcod.event.Modifier.LCTRL` | constant | implemented | TcodKeyModifier.leftCtrl |
| `tcod.event.Modifier.LGUI` | constant | implemented | TcodKeyModifier.leftGui |
| `tcod.event.Modifier.LSHIFT` | constant | implemented | TcodKeyModifier.leftShift |
| `tcod.event.Modifier.MODE` | constant | implemented | TcodKeyModifier.mode |
| `tcod.event.Modifier.NONE` | constant | implemented | TcodKeyModifier.none |
| `tcod.event.Modifier.NUM` | constant | implemented | TcodKeyModifier.numLock |
| `tcod.event.Modifier.RALT` | constant | implemented | TcodKeyModifier.rightAlt |
| `tcod.event.Modifier.RCTRL` | constant | implemented | TcodKeyModifier.rightCtrl |
| `tcod.event.Modifier.RGUI` | constant | implemented | TcodKeyModifier.rightGui |
| `tcod.event.Modifier.RSHIFT` | constant | implemented | TcodKeyModifier.rightShift |
| `tcod.event.Modifier.SHIFT` | constant | implemented | TcodKeyModifier.shift |
| `tcod.event.MouseButton` | enum | implemented | TcodMouseButton |
| `tcod.event.MouseButton.__contains__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.__dir__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.__getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.__iter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.__len__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButton.LEFT` | constant | implemented | TcodMouseButton.left |
| `tcod.event.MouseButton.MIDDLE` | constant | implemented | TcodMouseButton.middle |
| `tcod.event.MouseButton.RIGHT` | constant | implemented | TcodMouseButton.right |
| `tcod.event.MouseButton.X1` | constant | implemented | TcodMouseButton.x1 |
| `tcod.event.MouseButton.X2` | constant | implemented | TcodMouseButton.x2 |
| `tcod.event.MouseButtonDown` | class | implemented | TcodMouseButtonEvent.isDown == true |
| `tcod.event.MouseButtonDown.button` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.integer_position` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.position` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.sdl_event` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.timestamp` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.timestamp_ns` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.which` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonDown.window_id` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonEvent` | class | implemented | TcodMouseButtonEvent |
| `tcod.event.MouseButtonEvent.button` | property | implemented | TcodMouseButtonEvent.button / buttonValue |
| `tcod.event.MouseButtonEvent.integer_position` | property | implemented | TcodMouseButtonEvent.integerPosition |
| `tcod.event.MouseButtonEvent.position` | property | implemented | TcodMouseButtonEvent.x / y |
| `tcod.event.MouseButtonEvent.sdl_event` | property | not implemented |  |
| `tcod.event.MouseButtonEvent.timestamp` | property | implemented | TcodMouseButtonEvent.timestamp |
| `tcod.event.MouseButtonEvent.timestamp_ns` | property | implemented | TcodMouseButtonEvent.timestampNs |
| `tcod.event.MouseButtonEvent.which` | property | implemented | TcodMouseButtonEvent.which |
| `tcod.event.MouseButtonEvent.window_id` | property | implemented | TcodMouseButtonEvent.windowId |
| `tcod.event.MouseButtonMask` | enum | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonMask.__contains__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButtonMask.__dir__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButtonMask.__getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButtonMask.__iter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButtonMask.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.MouseButtonMask.LEFT` | constant | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonMask.MIDDLE` | constant | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonMask.RIGHT` | constant | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonMask.X1` | constant | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonMask.X2` | constant | partial | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| `tcod.event.MouseButtonUp` | class | implemented | TcodMouseButtonEvent.isDown == false |
| `tcod.event.MouseButtonUp.button` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.integer_position` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.position` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.sdl_event` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.timestamp` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.timestamp_ns` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.which` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseButtonUp.window_id` | property | partial | Covered by TcodMouseButtonEvent plus isDown. |
| `tcod.event.MouseMotion` | class | implemented | TcodMouseMotionEvent |
| `tcod.event.MouseMotion.integer_motion` | property | implemented | TcodMouseMotionEvent.integerMotion |
| `tcod.event.MouseMotion.integer_position` | property | implemented | TcodMouseMotionEvent.integerPosition |
| `tcod.event.MouseMotion.motion` | property | implemented | TcodMouseMotionEvent.deltaX / deltaY |
| `tcod.event.MouseMotion.position` | property | implemented | TcodMouseMotionEvent.x / y |
| `tcod.event.MouseMotion.sdl_event` | property | not implemented |  |
| `tcod.event.MouseMotion.state` | property | implemented | TcodMouseMotionEvent.buttonMask / hasButton(...) |
| `tcod.event.MouseMotion.timestamp` | property | implemented | TcodMouseMotionEvent.timestamp |
| `tcod.event.MouseMotion.timestamp_ns` | property | implemented | TcodMouseMotionEvent.timestampNs |
| `tcod.event.MouseMotion.which` | property | implemented | TcodMouseMotionEvent.which |
| `tcod.event.MouseMotion.window_id` | property | implemented | TcodMouseMotionEvent.windowId |
| `tcod.event.MouseState` | class | not implemented |  |
| `tcod.event.MouseState.integer_position` | property | not implemented |  |
| `tcod.event.MouseState.position` | property | not implemented |  |
| `tcod.event.MouseState.sdl_event` | property | not implemented |  |
| `tcod.event.MouseState.state` | property | not implemented |  |
| `tcod.event.MouseState.timestamp` | property | not implemented |  |
| `tcod.event.MouseState.timestamp_ns` | property | not implemented |  |
| `tcod.event.MouseState.which` | property | not implemented |  |
| `tcod.event.MouseState.window_id` | property | not implemented |  |
| `tcod.event.MouseWheel` | class | implemented | TcodMouseWheelEvent |
| `tcod.event.MouseWheel.flipped` | property | implemented | TcodMouseWheelEvent.isFlipped |
| `tcod.event.MouseWheel.integer_position` | property | implemented | TcodMouseWheelEvent.integerPosition |
| `tcod.event.MouseWheel.position` | property | implemented | TcodMouseWheelEvent.mouseX / mouseY |
| `tcod.event.MouseWheel.sdl_event` | property | partial | Covered by TcodMouseWheelEvent where matching fields exist. |
| `tcod.event.MouseWheel.timestamp` | property | implemented | TcodMouseWheelEvent.timestamp |
| `tcod.event.MouseWheel.timestamp_ns` | property | implemented | TcodMouseWheelEvent.timestampNs |
| `tcod.event.MouseWheel.which` | property | implemented | TcodMouseWheelEvent.which |
| `tcod.event.MouseWheel.window_id` | property | implemented | TcodMouseWheelEvent.windowId |
| `tcod.event.MouseWheel.x` | property | implemented | TcodMouseWheelEvent.deltaX / integerDeltaX |
| `tcod.event.MouseWheel.y` | property | implemented | TcodMouseWheelEvent.deltaY / integerDeltaY |
| `tcod.event.Point` | class | not implemented |  |
| `tcod.event.Point.__class_getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.Point.x` | property | not implemented |  |
| `tcod.event.Point.y` | property | not implemented |  |
| `tcod.event.Quit` | class | implemented | TcodQuitEvent |
| `tcod.event.Quit.sdl_event` | property | not implemented |  |
| `tcod.event.Quit.timestamp` | property | implemented | TcodQuitEvent.timestamp |
| `tcod.event.Quit.timestamp_ns` | property | implemented | TcodQuitEvent.timestampNs |
| `tcod.event.remove_watch` | function | not implemented |  |
| `tcod.event.Scancode` | enum | implemented | TcodScancode |
| `tcod.event.Scancode.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.Scancode.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.Scancode.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.Scancode.keysym` | property | not implemented |  |
| `tcod.event.Scancode.label` | property | not implemented |  |
| `tcod.event.Scancode.scancode` | property | not implemented |  |
| `tcod.event.TextInput` | class | implemented | TcodTextInputEvent |
| `tcod.event.TextInput.sdl_event` | property | not implemented |  |
| `tcod.event.TextInput.text` | property | implemented | TcodTextInputEvent.text |
| `tcod.event.TextInput.timestamp` | property | implemented | TcodTextInputEvent.timestamp |
| `tcod.event.TextInput.timestamp_ns` | property | implemented | TcodTextInputEvent.timestampNs |
| `tcod.event.time` | function | not implemented |  |
| `tcod.event.time_ns` | function | not implemented |  |
| `tcod.event.Undefined` | class | not implemented |  |
| `tcod.event.Undefined.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.event.Undefined.sdl_event` | property | not implemented |  |
| `tcod.event.Undefined.timestamp` | property | not implemented |  |
| `tcod.event.Undefined.timestamp_ns` | property | not implemented |  |
| `tcod.event.wait` | function | implemented | TcodContext.waitForEvent(...) |
| `tcod.event.WindowEvent` | class | implemented | TcodWindowEvent |
| `tcod.event.WindowEvent.data` | property | implemented | TcodWindowEvent.data1 / data2 |
| `tcod.event.WindowEvent.sdl_event` | property | not implemented | Raw SDL event is not public. |
| `tcod.event.WindowEvent.timestamp` | property | implemented | TcodWindowEvent.timestamp |
| `tcod.event.WindowEvent.timestamp_ns` | property | implemented | TcodWindowEvent.timestampNs |
| `tcod.event.WindowEvent.type` | property | implemented | TcodWindowEvent.kind / type |
| `tcod.event.WindowEvent.window_id` | property | implemented | TcodWindowEvent.windowId |
| `tcod.event.WindowMoved` | class | partial | Covered by TcodWindowEvent.kind == moved. |
| `tcod.event.WindowMoved.data` | property | partial | Covered by TcodWindowEvent.data1 / data2. |
| `tcod.event.WindowMoved.sdl_event` | property | not implemented | Raw SDL event is not public. |
| `tcod.event.WindowMoved.timestamp` | property | partial | Covered by TcodWindowEvent.timestamp. |
| `tcod.event.WindowMoved.timestamp_ns` | property | not implemented |  |
| `tcod.event.WindowMoved.type` | property | partial | Covered by TcodWindowEvent.kind / type. |
| `tcod.event.WindowMoved.window_id` | property | partial | Covered by TcodWindowEvent.windowId. |
| `tcod.event.WindowMoved.x` | property | partial | Covered by TcodWindowEvent.data1. |
| `tcod.event.WindowMoved.y` | property | partial | Covered by TcodWindowEvent.data2. |
| `tcod.event.WindowResized` | class | partial | Covered by TcodWindowEvent.kind == resized. |
| `tcod.event.WindowResized.data` | property | partial | Covered by TcodWindowEvent.data1 / data2. |
| `tcod.event.WindowResized.height` | property | partial | Covered by TcodWindowEvent.data2. |
| `tcod.event.WindowResized.sdl_event` | property | not implemented | Raw SDL event is not public. |
| `tcod.event.WindowResized.timestamp` | property | partial | Covered by TcodWindowEvent.timestamp. |
| `tcod.event.WindowResized.timestamp_ns` | property | not implemented |  |
| `tcod.event.WindowResized.type` | property | partial | Covered by TcodWindowEvent.kind / type. |
| `tcod.event.WindowResized.width` | property | partial | Covered by TcodWindowEvent.data1. |
| `tcod.event.WindowResized.window_id` | property | partial | Covered by TcodWindowEvent.windowId. |

## tcod.image

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.image` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.image.Image` | class | implemented | TcodImage.create(...) / TcodImage.load(...) |
| `tcod.image.Image.blit` | method | implemented | TcodImage.blit(...) |
| `tcod.image.Image.blit_2x` | method | not implemented |  |
| `tcod.image.Image.blit_rect` | method | implemented | TcodImage.blitRect(...) |
| `tcod.image.Image.clear` | method | implemented | TcodImage.clear(...) |
| `tcod.image.Image.from_array` | method | not implemented |  |
| `tcod.image.Image.from_file` | method | implemented | TcodImage.load(...) |
| `tcod.image.Image.get_alpha` | method | implemented | TcodImage.getAlpha(...) |
| `tcod.image.Image.get_mipmap_pixel` | method | implemented | TcodImage.getMipmapPixel(...) |
| `tcod.image.Image.get_pixel` | method | implemented | TcodImage.getPixel(...) |
| `tcod.image.Image.height` | property | implemented | TcodImage.size.height |
| `tcod.image.Image.hflip` | method | implemented | TcodImage.flipHorizontal() |
| `tcod.image.Image.invert` | method | implemented | TcodImage.invert() |
| `tcod.image.Image.put_pixel` | method | implemented | TcodImage.putPixel(...) |
| `tcod.image.Image.refresh_console` | method | implemented | TcodImage.refreshFromConsole(...) |
| `tcod.image.Image.rotate90` | method | implemented | TcodImage.rotate90(...) |
| `tcod.image.Image.save_as` | method | implemented | TcodImage.save(...) |
| `tcod.image.Image.scale` | method | implemented | TcodImage.scale(...) |
| `tcod.image.Image.set_key_color` | method | implemented | TcodImage.setKeyColor(...) |
| `tcod.image.Image.vflip` | method | implemented | TcodImage.flipVertical() |
| `tcod.image.Image.width` | property | implemented | TcodImage.size.width |
| `tcod.image.load` | function | implemented | TcodImage.load(...) |

## tcod.los

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.los` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.los.bresenham` | function | implemented | TcodLine.bresenham(...) |

## tcod.map

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.map` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.map.compute_fov` | function | implemented | TcodMap.computeVisibleFov(...) |
| `tcod.map.Map` | class | implemented | TcodMap.create(...) |
| `tcod.map.Map.__getstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.map.Map.__setstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.map.Map.compute_fov` | method | implemented | TcodMap.computeVisibleFov(...) / computeFov(...) |
| `tcod.map.Map.fov` | property | partial | Use TcodMap.isInFov(...) after computeFov(...). |
| `tcod.map.Map.height` | property | implemented | TcodMap.height |
| `tcod.map.Map.transparent` | property | partial | Use TcodMap.isTransparent(...) / setProperties(...). |
| `tcod.map.Map.walkable` | property | partial | Use TcodMap.isWalkable(...) / setProperties(...). |
| `tcod.map.Map.width` | property | implemented | TcodMap.width |

## tcod.noise

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.noise` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.noise.Algorithm` | enum | not implemented |  |
| `tcod.noise.Algorithm.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Algorithm.PERLIN` | constant | not implemented |  |
| `tcod.noise.Algorithm.SIMPLEX` | constant | not implemented |  |
| `tcod.noise.Algorithm.WAVELET` | constant | not implemented |  |
| `tcod.noise.grid` | function | not implemented |  |
| `tcod.noise.Implementation` | enum | not implemented |  |
| `tcod.noise.Implementation.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Implementation.FBM` | constant | not implemented |  |
| `tcod.noise.Implementation.SIMPLE` | constant | not implemented |  |
| `tcod.noise.Implementation.TURBULENCE` | constant | not implemented |  |
| `tcod.noise.Noise` | class | not implemented |  |
| `tcod.noise.Noise.__getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Noise.__getstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Noise.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Noise.__setstate__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.noise.Noise.algorithm` | property | not implemented |  |
| `tcod.noise.Noise.dimensions` | property | not implemented |  |
| `tcod.noise.Noise.get_point` | method | not implemented |  |
| `tcod.noise.Noise.hurst` | property | not implemented |  |
| `tcod.noise.Noise.implementation` | property | not implemented |  |
| `tcod.noise.Noise.lacunarity` | property | not implemented |  |
| `tcod.noise.Noise.noise_c` | property | not implemented |  |
| `tcod.noise.Noise.octaves` | property | not implemented |  |
| `tcod.noise.Noise.sample_mgrid` | method | not implemented |  |
| `tcod.noise.Noise.sample_ogrid` | method | not implemented |  |

## tcod.path

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.path` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.path.AStar` | class | partial | TcodPath.createFromMap(...) covers map-backed A* paths. |
| `tcod.path.AStar.get_path` | method | partial | Use TcodPath.compute(...), get(...), size, and walk(...). |
| `tcod.path.CustomGraph` | class | not implemented |  |
| `tcod.path.CustomGraph.add_edge` | method | not implemented |  |
| `tcod.path.CustomGraph.add_edges` | method | not implemented |  |
| `tcod.path.CustomGraph.ndim` | property | not implemented |  |
| `tcod.path.CustomGraph.set_heuristic` | method | not implemented |  |
| `tcod.path.CustomGraph.shape` | property | not implemented |  |
| `tcod.path.Dijkstra` | class | implemented | TcodDijkstra.create(...) |
| `tcod.path.Dijkstra.get_path` | method | partial | Use TcodDijkstra.setPath(...), get(...), size, and walk(). |
| `tcod.path.Dijkstra.set_goal` | method | partial | Use TcodDijkstra.compute(rootX, rootY), then setPath(...) for a target. |
| `tcod.path.dijkstra2d` | function | not implemented |  |
| `tcod.path.EdgeCostCallback` | type alias | not implemented |  |
| `tcod.path.hillclimb2d` | function | not implemented |  |
| `tcod.path.maxarray` | function | not implemented |  |
| `tcod.path.NodeCostArray` | type alias | not implemented |  |
| `tcod.path.NodeCostArray.__new__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.path.NodeCostArray.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.path.path2d` | function | not implemented |  |
| `tcod.path.Pathfinder` | class | partial | `TcodPathfinder.create2d(...)`; 2D grid-only v1. |
| `tcod.path.Pathfinder.add_root` | method | partial | `TcodPathfinder.addRoot(...)`. |
| `tcod.path.Pathfinder.clear` | method | partial | `TcodPathfinder.clear()`. |
| `tcod.path.Pathfinder.distance` | property | partial | `TcodPathfinder.distanceAt(...)`; no public raw array view. |
| `tcod.path.Pathfinder.path_from` | method | partial | `TcodPathfinder.pathFrom(...)`. |
| `tcod.path.Pathfinder.path_to` | method | partial | `TcodPathfinder.pathTo(...)`. |
| `tcod.path.Pathfinder.rebuild_frontier` | method | partial | `TcodPathfinder.rebuildFrontier()`. |
| `tcod.path.Pathfinder.resolve` | method | partial | `TcodPathfinder.resolve()`; `computeStep()` is also available for incremental native stepping. |
| `tcod.path.Pathfinder.traversal` | property | partial | Internal Dart-owned traversal buffer; no public raw array view. |
| `tcod.path.SimpleGraph` | class | partial | `TcodPathfinder.create2d(...)` accepts a flat 2D cost grid. |
| `tcod.path.SimpleGraph.ndim` | property | partial | Fixed to 2D for `TcodPathfinder` v1. |
| `tcod.path.SimpleGraph.set_heuristic` | method | not implemented |  |
| `tcod.path.SimpleGraph.shape` | property | not implemented |  |

## tcod.random

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.random` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.random.Random` | class | implemented | TcodRandom.create(...) |
| `tcod.random.Random.__getstate__` | method | partial | TcodRandom.saveState(); Dart exposes an explicit disposable TcodRandomState instead of Python pickle protocol. |
| `tcod.random.Random.__setstate__` | method | partial | TcodRandom.restoreState(...); Dart keeps state ownership explicit. |
| `tcod.random.Random.gauss` | method | partial | Use TcodRandomDistribution.gaussian with nextDouble(...). |
| `tcod.random.Random.inverse_gauss` | method | partial | Use gaussian inverse distributions with nextDouble(...). |
| `tcod.random.Random.randint` | method | implemented | TcodRandom.nextInt(...) |
| `tcod.random.Random.random_c` | property | not implemented |  |
| `tcod.random.Random.uniform` | method | implemented | TcodRandom.nextDouble(...) |

## tcod.render

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.render` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.render.SDLConsoleRender` | class | not implemented |  |
| `tcod.render.SDLConsoleRender.atlas` | property | not implemented |  |
| `tcod.render.SDLConsoleRender.render` | method | not implemented |  |
| `tcod.render.SDLTilesetAtlas` | class | not implemented |  |
| `tcod.render.SDLTilesetAtlas.tileset` | property | not implemented |  |

## tcod.tileset

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.tileset` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.tileset.CHARMAP_CP437` | constant | implemented | TcodTilesetCharmap.cp437 |
| `tcod.tileset.CHARMAP_TCOD` | constant | implemented | TcodTilesetCharmap.tcod |
| `tcod.tileset.load_bdf` | function | partial | TcodTileset.loadFallbackFont(...) loads libtcod fallback fonts. |
| `tcod.tileset.load_tilesheet` | function | implemented | TcodTileset.loadTilesheet(...) |
| `tcod.tileset.load_truetype_font` | function | implemented | TcodTileset.loadTrueType(...) |
| `tcod.tileset.procedural_block_elements` | function | not implemented |  |
| `tcod.tileset.Tileset` | class | implemented | TcodTileset.loadTilesheet(...) |
| `tcod.tileset.Tileset.__add__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__contains__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__copy__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__delitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__getitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__iadd__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__ior__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__iter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__len__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__or__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.__setitem__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.tileset.Tileset.get_tile` | method | implemented | TcodTileset.getTile(...) / getTileInto(...) |
| `tcod.tileset.Tileset.remap` | method | partial | TcodTileset.assignTile(...) remaps one tile/codepoint pair. |
| `tcod.tileset.Tileset.render` | method | not implemented |  |
| `tcod.tileset.Tileset.tile_height` | property | implemented | TcodTileset.tileHeight |
| `tcod.tileset.Tileset.tile_shape` | property | implemented | TcodTileset.tileWidth / tileHeight |
| `tcod.tileset.Tileset.tile_width` | property | implemented | TcodTileset.tileWidth |

## tcod.sdl.audio

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.sdl.audio` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.sdl.audio.AllowedChanges` | enum | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.ANY` | constant | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.CHANNELS` | constant | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.FORMAT` | constant | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.FREQUENCY` | constant | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.NONE` | constant | not implemented |  |
| `tcod.sdl.audio.AllowedChanges.SAMPLES` | constant | not implemented |  |
| `tcod.sdl.audio.AudioDevice` | class | not implemented |  |
| `tcod.sdl.audio.AudioDevice.__enter__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.audio.AudioDevice.__exit__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.audio.AudioDevice.__repr__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.audio.AudioDevice.bind` | method | not implemented |  |
| `tcod.sdl.audio.AudioDevice.buffer_bytes` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.buffer_samples` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.channels` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.close` | method | not implemented |  |
| `tcod.sdl.audio.AudioDevice.convert` | method | not implemented |  |
| `tcod.sdl.audio.AudioDevice.device_id` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.format` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.frequency` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.gain` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.is_capture` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.is_physical` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.name` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.new_stream` | method | not implemented |  |
| `tcod.sdl.audio.AudioDevice.open` | method | not implemented |  |
| `tcod.sdl.audio.AudioDevice.paused` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.silence` | property | not implemented |  |
| `tcod.sdl.audio.AudioDevice.stopped` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream` | class | not implemented |  |
| `tcod.sdl.audio.AudioStream.__new__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.audio.AudioStream.available_bytes` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.available_samples` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.close` | method | not implemented |  |
| `tcod.sdl.audio.AudioStream.dequeue_audio` | method | not implemented |  |
| `tcod.sdl.audio.AudioStream.flush` | method | not implemented |  |
| `tcod.sdl.audio.AudioStream.frequency_ratio` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.gain` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.getter_callback` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.new` | method | not implemented |  |
| `tcod.sdl.audio.AudioStream.putter_callback` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.queue_audio` | method | not implemented |  |
| `tcod.sdl.audio.AudioStream.queued_bytes` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.queued_samples` | property | not implemented |  |
| `tcod.sdl.audio.AudioStream.unbind` | method | not implemented |  |
| `tcod.sdl.audio.AudioStreamCallbackData` | class | not implemented |  |
| `tcod.sdl.audio.AudioStreamCallbackData.additional_bytes` | property | not implemented |  |
| `tcod.sdl.audio.AudioStreamCallbackData.additional_samples` | property | not implemented |  |
| `tcod.sdl.audio.AudioStreamCallbackData.total_bytes` | property | not implemented |  |
| `tcod.sdl.audio.AudioStreamCallbackData.total_samples` | property | not implemented |  |
| `tcod.sdl.audio.BasicMixer` | class | not implemented |  |
| `tcod.sdl.audio.BasicMixer.close` | method | not implemented |  |
| `tcod.sdl.audio.BasicMixer.device` | property | not implemented |  |
| `tcod.sdl.audio.BasicMixer.get_channel` | method | not implemented |  |
| `tcod.sdl.audio.BasicMixer.play` | method | not implemented |  |
| `tcod.sdl.audio.BasicMixer.stop` | method | not implemented |  |
| `tcod.sdl.audio.Channel` | class | not implemented |  |
| `tcod.sdl.audio.Channel.busy` | property | not implemented |  |
| `tcod.sdl.audio.Channel.fadeout` | method | not implemented |  |
| `tcod.sdl.audio.Channel.mixer` | property | not implemented |  |
| `tcod.sdl.audio.Channel.play` | method | not implemented |  |
| `tcod.sdl.audio.Channel.stop` | method | not implemented |  |
| `tcod.sdl.audio.convert_audio` | function | not implemented |  |
| `tcod.sdl.audio.get_capture_devices` | function | not implemented |  |
| `tcod.sdl.audio.get_default_playback` | function | not implemented |  |
| `tcod.sdl.audio.get_default_recording` | function | not implemented |  |
| `tcod.sdl.audio.get_devices` | function | not implemented |  |
| `tcod.sdl.audio.open` | function | not implemented |  |

## tcod.sdl.joystick

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.sdl.joystick` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.sdl.joystick.controller_event_state` | function | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis` | enum | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.LEFTX` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.LEFTY` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.RIGHTX` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.RIGHTY` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.TRIGGERLEFT` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerAxis.TRIGGERRIGHT` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton` | enum | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.A` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.B` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.BACK` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.DPAD_DOWN` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.DPAD_LEFT` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.DPAD_RIGHT` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.DPAD_UP` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.GUIDE` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.LEFTSHOULDER` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.LEFTSTICK` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.MISC1` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.PADDLE1` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.PADDLE2` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.PADDLE3` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.PADDLE4` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.RIGHTSHOULDER` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.RIGHTSTICK` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.START` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.TOUCHPAD` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.X` | constant | not implemented |  |
| `tcod.sdl.joystick.ControllerButton.Y` | constant | not implemented |  |
| `tcod.sdl.joystick.GameController` | class | not implemented |  |
| `tcod.sdl.joystick.GameController.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.joystick.GameController.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.joystick.GameController.get_axis` | method | not implemented |  |
| `tcod.sdl.joystick.GameController.get_button` | method | not implemented |  |
| `tcod.sdl.joystick.GameController.joystick` | property | not implemented |  |
| `tcod.sdl.joystick.get_controllers` | function | not implemented |  |
| `tcod.sdl.joystick.get_joysticks` | function | not implemented |  |
| `tcod.sdl.joystick.init` | function | not implemented |  |
| `tcod.sdl.joystick.Joystick` | class | not implemented |  |
| `tcod.sdl.joystick.Joystick.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.joystick.Joystick.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.joystick.Joystick.axes` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.balls` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.buttons` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.get_axis` | method | not implemented |  |
| `tcod.sdl.joystick.Joystick.get_ball` | method | not implemented |  |
| `tcod.sdl.joystick.Joystick.get_button` | method | not implemented |  |
| `tcod.sdl.joystick.Joystick.get_hat` | method | not implemented |  |
| `tcod.sdl.joystick.Joystick.guid` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.hats` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.id` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.name` | property | not implemented |  |
| `tcod.sdl.joystick.Joystick.sdl_joystick_p` | property | not implemented |  |
| `tcod.sdl.joystick.joystick_event_state` | function | not implemented |  |

## tcod.sdl.render

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.sdl.render` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.sdl.render.BlendFactor` | enum | not implemented |  |
| `tcod.sdl.render.BlendFactor.DST_ALPHA` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.DST_COLOR` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ONE` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ONE_MINUS_DST_ALPHA` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ONE_MINUS_DST_COLOR` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ONE_MINUS_SRC_ALPHA` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ONE_MINUS_SRC_COLOR` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.SRC_ALPHA` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.SRC_COLOR` | constant | not implemented |  |
| `tcod.sdl.render.BlendFactor.ZERO` | constant | not implemented |  |
| `tcod.sdl.render.BlendMode` | enum | not implemented |  |
| `tcod.sdl.render.BlendMode.ADD` | constant | not implemented |  |
| `tcod.sdl.render.BlendMode.BLEND` | constant | not implemented |  |
| `tcod.sdl.render.BlendMode.INVALID` | constant | not implemented |  |
| `tcod.sdl.render.BlendMode.MOD` | constant | not implemented |  |
| `tcod.sdl.render.BlendMode.NONE` | constant | not implemented |  |
| `tcod.sdl.render.BlendOperation` | enum | not implemented |  |
| `tcod.sdl.render.BlendOperation.ADD` | constant | not implemented |  |
| `tcod.sdl.render.BlendOperation.MAXIMUM` | constant | not implemented |  |
| `tcod.sdl.render.BlendOperation.MINIMUM` | constant | not implemented |  |
| `tcod.sdl.render.BlendOperation.REV_SUBTRACT` | constant | not implemented |  |
| `tcod.sdl.render.BlendOperation.SUBTRACT` | constant | not implemented |  |
| `tcod.sdl.render.compose_blend_mode` | function | not implemented |  |
| `tcod.sdl.render.LogicalPresentation` | enum | not implemented |  |
| `tcod.sdl.render.LogicalPresentation.DISABLED` | constant | not implemented |  |
| `tcod.sdl.render.LogicalPresentation.INTEGER_SCALE` | constant | not implemented |  |
| `tcod.sdl.render.LogicalPresentation.LETTERBOX` | constant | not implemented |  |
| `tcod.sdl.render.LogicalPresentation.OVERSCAN` | constant | not implemented |  |
| `tcod.sdl.render.LogicalPresentation.STRETCH` | constant | not implemented |  |
| `tcod.sdl.render.new_renderer` | function | not implemented |  |
| `tcod.sdl.render.Renderer` | class | not implemented |  |
| `tcod.sdl.render.Renderer.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.render.Renderer.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.render.Renderer.clear` | method | not implemented |  |
| `tcod.sdl.render.Renderer.clip_rect` | property | not implemented |  |
| `tcod.sdl.render.Renderer.coordinates_from_window` | method | not implemented |  |
| `tcod.sdl.render.Renderer.coordinates_to_window` | method | not implemented |  |
| `tcod.sdl.render.Renderer.copy` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_blend_mode` | property | not implemented |  |
| `tcod.sdl.render.Renderer.draw_color` | property | not implemented |  |
| `tcod.sdl.render.Renderer.draw_line` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_lines` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_point` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_points` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_rect` | method | not implemented |  |
| `tcod.sdl.render.Renderer.draw_rects` | method | not implemented |  |
| `tcod.sdl.render.Renderer.fill_rect` | method | not implemented |  |
| `tcod.sdl.render.Renderer.fill_rects` | method | not implemented |  |
| `tcod.sdl.render.Renderer.geometry` | method | not implemented |  |
| `tcod.sdl.render.Renderer.logical_size` | property | not implemented |  |
| `tcod.sdl.render.Renderer.new_texture` | method | not implemented |  |
| `tcod.sdl.render.Renderer.output_size` | property | not implemented |  |
| `tcod.sdl.render.Renderer.present` | method | not implemented |  |
| `tcod.sdl.render.Renderer.read_pixels` | method | not implemented |  |
| `tcod.sdl.render.Renderer.scale` | property | not implemented |  |
| `tcod.sdl.render.Renderer.set_logical_presentation` | method | not implemented |  |
| `tcod.sdl.render.Renderer.set_render_target` | method | not implemented |  |
| `tcod.sdl.render.Renderer.set_vsync` | method | not implemented |  |
| `tcod.sdl.render.Renderer.upload_texture` | method | not implemented |  |
| `tcod.sdl.render.Renderer.viewport` | property | not implemented |  |
| `tcod.sdl.render.RendererFlip` | enum | not implemented |  |
| `tcod.sdl.render.RendererFlip.HORIZONTAL` | constant | not implemented |  |
| `tcod.sdl.render.RendererFlip.NONE` | constant | not implemented |  |
| `tcod.sdl.render.RendererFlip.VERTICAL` | constant | not implemented |  |
| `tcod.sdl.render.ScaleMode` | enum | not implemented |  |
| `tcod.sdl.render.ScaleMode.LINEAR` | constant | not implemented |  |
| `tcod.sdl.render.ScaleMode.NEAREST` | constant | not implemented |  |
| `tcod.sdl.render.Texture` | class | not implemented |  |
| `tcod.sdl.render.Texture.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.render.Texture.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.render.Texture.access` | property | not implemented |  |
| `tcod.sdl.render.Texture.alpha_mod` | property | not implemented |  |
| `tcod.sdl.render.Texture.blend_mode` | property | not implemented |  |
| `tcod.sdl.render.Texture.color_mod` | property | not implemented |  |
| `tcod.sdl.render.Texture.format` | property | not implemented |  |
| `tcod.sdl.render.Texture.height` | property | not implemented |  |
| `tcod.sdl.render.Texture.scale_mode` | property | not implemented |  |
| `tcod.sdl.render.Texture.update` | method | not implemented |  |
| `tcod.sdl.render.Texture.width` | property | not implemented |  |
| `tcod.sdl.render.TextureAccess` | enum | not implemented |  |
| `tcod.sdl.render.TextureAccess.STATIC` | constant | not implemented |  |
| `tcod.sdl.render.TextureAccess.STREAMING` | constant | not implemented |  |
| `tcod.sdl.render.TextureAccess.TARGET` | constant | not implemented |  |

## tcod.sdl.mouse

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.sdl.mouse` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.sdl.mouse.capture` | function | not implemented |  |
| `tcod.sdl.mouse.Cursor` | class | not implemented |  |
| `tcod.sdl.mouse.Cursor.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.mouse.Cursor.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.mouse.get_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.get_default_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.get_focus` | function | not implemented |  |
| `tcod.sdl.mouse.get_global_state` | function | not implemented |  |
| `tcod.sdl.mouse.get_relative_mode` | function | not implemented |  |
| `tcod.sdl.mouse.get_relative_state` | function | not implemented |  |
| `tcod.sdl.mouse.get_state` | function | not implemented |  |
| `tcod.sdl.mouse.new_color_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.new_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.new_system_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.set_cursor` | function | not implemented |  |
| `tcod.sdl.mouse.set_relative_mode` | function | not implemented |  |
| `tcod.sdl.mouse.show` | function | not implemented |  |
| `tcod.sdl.mouse.SystemCursor` | enum | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.ARROW` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.CROSSHAIR` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.HAND` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.IBEAM` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.NO` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.SIZEALL` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.SIZENESW` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.SIZENS` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.SIZENWSE` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.SIZEWE` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.WAIT` | constant | not implemented |  |
| `tcod.sdl.mouse.SystemCursor.WAITARROW` | constant | not implemented |  |
| `tcod.sdl.mouse.warp_global` | function | not implemented |  |
| `tcod.sdl.mouse.warp_in_window` | function | not implemented |  |

## tcod.sdl.video

| Python API | Kind | Dart status | Dart API / Note |
| --- | --- | --- | --- |
| `tcod.sdl.video` | module | not applicable | Python module namespace; no direct Dart wrapper. |
| `tcod.sdl.video.Capitalization` | enum | not implemented |  |
| `tcod.sdl.video.Capitalization.LETTERS` | constant | not implemented |  |
| `tcod.sdl.video.Capitalization.NONE` | constant | not implemented |  |
| `tcod.sdl.video.Capitalization.SENTENCES` | constant | not implemented |  |
| `tcod.sdl.video.Capitalization.WORDS` | constant | not implemented |  |
| `tcod.sdl.video.FlashOperation` | enum | not implemented |  |
| `tcod.sdl.video.FlashOperation.BRIEFLY` | constant | not implemented |  |
| `tcod.sdl.video.FlashOperation.CANCEL` | constant | not implemented |  |
| `tcod.sdl.video.FlashOperation.UNTIL_FOCUSED` | constant | not implemented |  |
| `tcod.sdl.video.get_grabbed_window` | function | not implemented |  |
| `tcod.sdl.video.new_window` | function | not implemented |  |
| `tcod.sdl.video.screen_saver_allowed` | function | not implemented |  |
| `tcod.sdl.video.TextInputType` | enum | not implemented |  |
| `tcod.sdl.video.TextInputType.NUMBER` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.NUMBER_PASSWORD_HIDDEN` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.NUMBER_PASSWORD_VISIBLE` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT_EMAIL` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT_NAME` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT_PASSWORD_HIDDEN` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT_PASSWORD_VISIBLE` | constant | not implemented |  |
| `tcod.sdl.video.TextInputType.TEXT_USERNAME` | constant | not implemented |  |
| `tcod.sdl.video.Window` | class | not implemented |  |
| `tcod.sdl.video.Window.__eq__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.video.Window.__hash__` | method | not applicable | Python protocol method; use Dart idioms only when needed. |
| `tcod.sdl.video.Window.border_size` | property | not implemented |  |
| `tcod.sdl.video.Window.flags` | property | not implemented |  |
| `tcod.sdl.video.Window.flash` | method | not implemented |  |
| `tcod.sdl.video.Window.fullscreen` | property | not implemented |  |
| `tcod.sdl.video.Window.grab` | property | not implemented |  |
| `tcod.sdl.video.Window.hide` | method | not implemented |  |
| `tcod.sdl.video.Window.keyboard_grab` | property | not implemented |  |
| `tcod.sdl.video.Window.max_size` | property | not implemented |  |
| `tcod.sdl.video.Window.maximize` | method | not implemented |  |
| `tcod.sdl.video.Window.min_size` | property | not implemented |  |
| `tcod.sdl.video.Window.minimize` | method | not implemented |  |
| `tcod.sdl.video.Window.mouse_grab` | property | not implemented |  |
| `tcod.sdl.video.Window.mouse_rect` | property | not implemented |  |
| `tcod.sdl.video.Window.opacity` | property | not implemented |  |
| `tcod.sdl.video.Window.position` | property | not implemented |  |
| `tcod.sdl.video.Window.raise_window` | method | not implemented |  |
| `tcod.sdl.video.Window.relative_mouse_mode` | property | not implemented |  |
| `tcod.sdl.video.Window.resizable` | property | not implemented |  |
| `tcod.sdl.video.Window.restore` | method | not implemented |  |
| `tcod.sdl.video.Window.set_icon` | method | not implemented |  |
| `tcod.sdl.video.Window.set_text_input_area` | method | not implemented |  |
| `tcod.sdl.video.Window.show` | method | not implemented |  |
| `tcod.sdl.video.Window.size` | property | not implemented |  |
| `tcod.sdl.video.Window.start_text_input` | method | not implemented |  |
| `tcod.sdl.video.Window.stop_text_input` | method | not implemented |  |
| `tcod.sdl.video.Window.title` | property | not implemented |  |
| `tcod.sdl.video.WindowFlags` | enum | not implemented |  |
| `tcod.sdl.video.WindowFlags.ALLOW_HIGHDPI` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.ALWAYS_ON_TOP` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.BORDERLESS` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.FULLSCREEN` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.HIDDEN` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.INPUT_FOCUS` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.MAXIMIZED` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.METAL` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.MINIMIZED` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.MOUSE_CAPTURE` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.MOUSE_FOCUS` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.MOUSE_GRABBED` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.OPENGL` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.POPUP_MENU` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.RESIZABLE` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.TOOLTIP` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.UTILITY` | constant | not implemented |  |
| `tcod.sdl.video.WindowFlags.VULKAN` | constant | not implemented |  |
