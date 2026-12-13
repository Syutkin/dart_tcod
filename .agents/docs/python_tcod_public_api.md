# `python-tcod` API vs Current `dart_tcod`

Reference inventory for the documented public APIs in the libtcod-facing modules below, with the closest public `dart_tcod` API where one exists.

Sources:

- `python-tcod 21.2.5` module documentation and its `21.2` Sphinx inventory: `https://python-tcod.readthedocs.io/en/latest/objects.inv`
- API index: `https://python-tcod.readthedocs.io/en/latest/`
- General index: `https://python-tcod.readthedocs.io/en/latest/genindex.html`
- Module pages under `https://python-tcod.readthedocs.io/en/latest/tcod/`

Inventory rules:

- Entries are generated from documented Sphinx `py:*` objects in the official inventory.
- Deprecated objects and members of deprecated classes are omitted.
- Standalone `tcod.sdl.*` modules are outside the scope of this inventory.
- Python `__dunder__` protocol methods are intentionally omitted.
- `Implemented` and `Partial` are checkbox columns. Rows with both boxes empty
  are either not implemented or not applicable; the note explains which case
  applies when needed.

Total modern Python API entries listed here: 425.

Dart coverage summary:

- checked `Implemented`: 325
- checked `Partial`: 25
- unchecked: 75

## tcod.bsp

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.bsp.BSP` | class | TcodBsp.create(...) |
| [x] | [ ] | `tcod.bsp.BSP.children` | property | TcodBsp.children |
| [x] | [ ] | `tcod.bsp.BSP.contains` | method | TcodBsp.contains(...) |
| [x] | [ ] | `tcod.bsp.BSP.find_node` | method | TcodBsp.findNode(...) |
| [x] | [ ] | `tcod.bsp.BSP.height` | property | TcodBsp.height |
| [x] | [ ] | `tcod.bsp.BSP.horizontal` | property | TcodBsp.horizontal |
| [x] | [ ] | `tcod.bsp.BSP.in_order` | method | TcodBsp.inOrder() |
| [x] | [ ] | `tcod.bsp.BSP.inverted_level_order` | method | TcodBsp.invertedLevelOrder() |
| [x] | [ ] | `tcod.bsp.BSP.level` | property | TcodBsp.level |
| [x] | [ ] | `tcod.bsp.BSP.level_order` | method | TcodBsp.levelOrder() |
| [x] | [ ] | `tcod.bsp.BSP.parent` | property | TcodBsp.parent |
| [x] | [ ] | `tcod.bsp.BSP.position` | property | TcodBsp.position |
| [x] | [ ] | `tcod.bsp.BSP.post_order` | method | TcodBsp.postOrder() |
| [x] | [ ] | `tcod.bsp.BSP.pre_order` | method | TcodBsp.preOrder() |
| [x] | [ ] | `tcod.bsp.BSP.split_once` | method | TcodBsp.splitOnce(...) |
| [x] | [ ] | `tcod.bsp.BSP.split_recursive` | method | TcodBsp.splitRecursive(...) |
| [x] | [ ] | `tcod.bsp.BSP.width` | property | TcodBsp.width |
| [x] | [ ] | `tcod.bsp.BSP.x` | property | TcodBsp.x |
| [x] | [ ] | `tcod.bsp.BSP.y` | property | TcodBsp.y |

## tcod.console

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.console.Console` | class | TcodConsole.create(...) |
| [ ] | [x] | `tcod.console.Console.bg` | property | Use TcodConsole.getBackground(...), setBackground(...), or tilesRgb. |
| [x] | [ ] | `tcod.console.Console.blit` | method | TcodConsole.blit(...) |
| [ ] | [x] | `tcod.console.Console.ch` | property | Use TcodConsole.getChar(...), setChar(...), or tilesRgb. |
| [x] | [ ] | `tcod.console.Console.clear` | method | TcodConsole.clear() |
| [x] | [ ] | `tcod.console.Console.close` | method | TcodConsole.dispose() |
| [ ] | [ ] | `tcod.console.Console.console_c` | property |  |
| [x] | [ ] | `tcod.console.Console.draw_frame` | method | TcodConsole.drawFrame(...) |
| [x] | [ ] | `tcod.console.Console.draw_rect` | method | TcodConsole.drawRect(...) |
| [x] | [ ] | `tcod.console.Console.draw_semigraphics` | method | TcodConsole.drawSemigraphics(...) |
| [ ] | [ ] | `tcod.console.Console.DTYPE` | constant |  |
| [ ] | [x] | `tcod.console.Console.fg` | property | Use TcodConsole.getForeground(...), setForeground(...), or tilesRgb. |
| [x] | [ ] | `tcod.console.Console.get_height_rect` | method | TcodConsole.getHeightRect(...) |
| [x] | [ ] | `tcod.console.Console.height` | property | TcodConsole.height |
| [x] | [ ] | `tcod.console.Console.print` | method | TcodConsole.print(...) |
| [x] | [ ] | `tcod.console.Console.put_char` | method | TcodConsole.putCharEx(...) / setChar(...) |
| [ ] | [x] | `tcod.console.Console.rgb` | property | Use TcodConsole.tilesRgb. |
| [ ] | [x] | `tcod.console.Console.rgba` | property | Dart exposes RGB tiles without alpha as TcodConsole.tilesRgb. |
| [x] | [ ] | `tcod.console.Console.width` | property | TcodConsole.width |
| [x] | [ ] | `tcod.console.get_height_rect` | function | TcodConsole.getHeightRect(...) |
| [ ] | [ ] | `tcod.console.load_xp` | function |  |
| [ ] | [ ] | `tcod.console.rgb_graphic` | constant |  |
| [ ] | [ ] | `tcod.console.rgba_graphic` | constant |  |
| [ ] | [ ] | `tcod.console.save_xp` | function |  |

## tcod.context

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.context.Context` | class | TcodContext.create(...) |
| [x] | [ ] | `tcod.context.Context.change_tileset` | method | TcodContext.changeTileset(...) |
| [x] | [ ] | `tcod.context.Context.close` | method | TcodContext.dispose() |
| [ ] | [x] | `tcod.context.Context.convert_event` | method | Mouse coordinate conversion is applied by pollEvent/waitForEvent. |
| [ ] | [x] | `tcod.context.Context.new_console` | method | Use TcodConsole.create(...) separately. |
| [x] | [ ] | `tcod.context.Context.pixel_to_subtile` | method | TcodContext.screenPixelToTileDouble(...) |
| [x] | [ ] | `tcod.context.Context.pixel_to_tile` | method | TcodContext.screenPixelToTileInt(...) |
| [x] | [ ] | `tcod.context.Context.present` | method | TcodContext.present(...) |
| [x] | [ ] | `tcod.context.Context.recommended_console_size` | method | TcodContext.recommendedConsoleSize(...) |
| [x] | [ ] | `tcod.context.Context.renderer_type` | property | TcodContext.rendererType |
| [x] | [ ] | `tcod.context.Context.save_screenshot` | method | TcodContext.saveScreenshot(...) |
| [ ] | [ ] | `tcod.context.Context.sdl_atlas` | property |  |
| [ ] | [x] | `tcod.context.Context.sdl_renderer` | property | `TcodContext.sdlRenderer` provides a borrowed address for SDL interoperability. Python returns a [Renderer object](https://python-tcod.readthedocs.io/en/latest/tcod/context.html#tcod.context.Context.sdl_renderer). |
| [ ] | [ ] | `tcod.context.Context.sdl_window` | property |  |
| [ ] | [ ] | `tcod.context.Context.sdl_window_p` | property |  |
| [x] | [ ] | `tcod.context.new` | function | TcodContext.create(...) |
| [ ] | [ ] | `tcod.context.RENDERER_OPENGL` | constant |  |
| [ ] | [x] | `tcod.context.RENDERER_OPENGL2` | constant | Closest current option is TcodRendererType.glsl. |
| [ ] | [ ] | `tcod.context.RENDERER_SDL` | constant |  |
| [x] | [ ] | `tcod.context.RENDERER_SDL2` | constant | TcodRendererType.sdl |
| [x] | [ ] | `tcod.context.RENDERER_XTERM` | constant | TcodRendererType.xterm |
| [x] | [ ] | `tcod.context.SDL_WINDOW_ALLOW_HIGHDPI` | constant | TcodContextOptions.highPixelDensity / TcodContext.isHighPixelDensity |
| [x] | [ ] | `tcod.context.SDL_WINDOW_BORDERLESS` | constant | TcodContextOptions.borderless / TcodContext.isBorderless |
| [x] | [ ] | `tcod.context.SDL_WINDOW_FULLSCREEN` | constant | TcodContextOptions.fullscreen / TcodContext.isFullscreen |
| [x] | [ ] | `tcod.context.SDL_WINDOW_HIDDEN` | constant | TcodContextOptions.hidden / TcodContext.isHidden |
| [x] | [ ] | `tcod.context.SDL_WINDOW_INPUT_GRABBED` | constant | TcodContextOptions.inputGrabbed / TcodContext.isInputGrabbed |
| [x] | [ ] | `tcod.context.SDL_WINDOW_MAXIMIZED` | constant | TcodContextOptions.maximized / TcodContext.isMaximized |
| [x] | [ ] | `tcod.context.SDL_WINDOW_MINIMIZED` | constant | TcodContextOptions.minimized / TcodContext.isMinimized |
| [x] | [ ] | `tcod.context.SDL_WINDOW_RESIZABLE` | constant | TcodContextOptions.resizable / TcodContext.isResizable |

## tcod.event

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [ ] | [ ] | `tcod.event.add_watch` | function |  |
| [x] | [ ] | `tcod.event.ControllerAxis` | class | TcodGamepadAxisEvent |
| [x] | [ ] | `tcod.event.ControllerAxis.axis` | property | TcodGamepadAxisEvent.axis |
| [x] | [ ] | `tcod.event.ControllerAxis.controller` | property | TcodGamepadEvent.controllerId |
| [x] | [ ] | `tcod.event.ControllerAxis.timestamp` | property | TcodGamepadEvent.timestamp |
| [x] | [ ] | `tcod.event.ControllerAxis.timestamp_ns` | property | TcodGamepadEvent.timestampNs |
| [x] | [ ] | `tcod.event.ControllerAxis.value` | property | TcodGamepadAxisEvent.value |
| [x] | [ ] | `tcod.event.ControllerAxis.which` | property | TcodGamepadEvent.which |
| [x] | [ ] | `tcod.event.ControllerButton` | class | TcodGamepadButtonEvent |
| [x] | [ ] | `tcod.event.ControllerButton.button` | property | TcodGamepadButtonEvent.button |
| [x] | [ ] | `tcod.event.ControllerButton.controller` | property | TcodGamepadEvent.controllerId |
| [x] | [ ] | `tcod.event.ControllerButton.pressed` | property | TcodGamepadButtonEvent.isDown |
| [x] | [ ] | `tcod.event.ControllerButton.timestamp` | property | TcodGamepadEvent.timestamp |
| [x] | [ ] | `tcod.event.ControllerButton.timestamp_ns` | property | TcodGamepadEvent.timestampNs |
| [x] | [ ] | `tcod.event.ControllerButton.which` | property | TcodGamepadEvent.which |
| [x] | [ ] | `tcod.event.ControllerDevice` | class | TcodGamepadDeviceEvent |
| [x] | [ ] | `tcod.event.ControllerDevice.controller` | property | TcodGamepadEvent.controllerId |
| [x] | [ ] | `tcod.event.ControllerDevice.timestamp` | property | TcodGamepadEvent.timestamp |
| [x] | [ ] | `tcod.event.ControllerDevice.timestamp_ns` | property | TcodGamepadEvent.timestampNs |
| [x] | [ ] | `tcod.event.ControllerDevice.which` | property | TcodGamepadEvent.which |
| [x] | [ ] | `tcod.event.ControllerEvent` | class | TcodGamepadEvent |
| [x] | [ ] | `tcod.event.ControllerEvent.controller` | property | TcodGamepadEvent.controllerId |
| [x] | [ ] | `tcod.event.ControllerEvent.timestamp` | property | TcodGamepadEvent.timestamp |
| [x] | [ ] | `tcod.event.ControllerEvent.timestamp_ns` | property | TcodGamepadEvent.timestampNs |
| [x] | [ ] | `tcod.event.ControllerEvent.which` | property | TcodGamepadEvent.which |
| [x] | [ ] | `tcod.event.Event` | class | TcodContextEvent |
| [x] | [ ] | `tcod.event.Event.timestamp` | property | TcodContextEvent.timestamp |
| [x] | [ ] | `tcod.event.Event.timestamp_ns` | property | TcodContextEvent.timestampNs |
| [x] | [ ] | `tcod.event.get` | function | TcodContext.pollEvent() |
| [x] | [ ] | `tcod.event.get_keyboard_state` | function | TcodContext.keyboardState() |
| [x] | [ ] | `tcod.event.get_modifier_state` | function | TcodContext.modifierState() |
| [x] | [ ] | `tcod.event.get_mouse_state` | function | TcodContext.mouseState() |
| [x] | [ ] | `tcod.event.JoystickAxis` | class | TcodJoystickAxisEvent |
| [x] | [ ] | `tcod.event.JoystickAxis.axis` | property | TcodJoystickAxisEvent.axis |
| [x] | [ ] | `tcod.event.JoystickAxis.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickAxis.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickAxis.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickAxis.value` | property | TcodJoystickAxisEvent.value |
| [x] | [ ] | `tcod.event.JoystickAxis.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickBall` | class | TcodJoystickBallEvent |
| [x] | [ ] | `tcod.event.JoystickBall.ball` | property | TcodJoystickBallEvent.ball |
| [x] | [ ] | `tcod.event.JoystickBall.dx` | property | TcodJoystickBallEvent.deltaX |
| [x] | [ ] | `tcod.event.JoystickBall.dy` | property | TcodJoystickBallEvent.deltaY |
| [x] | [ ] | `tcod.event.JoystickBall.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickBall.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickBall.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickBall.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickButton` | class | TcodJoystickButtonEvent |
| [x] | [ ] | `tcod.event.JoystickButton.button` | property | TcodJoystickButtonEvent.button |
| [x] | [ ] | `tcod.event.JoystickButton.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickButton.pressed` | property | TcodJoystickButtonEvent.isDown |
| [x] | [ ] | `tcod.event.JoystickButton.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickButton.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickButton.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickDevice` | class | TcodJoystickDeviceEvent |
| [x] | [ ] | `tcod.event.JoystickDevice.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickDevice.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickDevice.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickDevice.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickEvent` | class | TcodJoystickEvent |
| [x] | [ ] | `tcod.event.JoystickEvent.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickEvent.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickEvent.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickEvent.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickHat` | class | TcodJoystickHatEvent |
| [x] | [ ] | `tcod.event.JoystickHat.joystick` | property | TcodJoystickEvent.joystickId |
| [x] | [ ] | `tcod.event.JoystickHat.timestamp` | property | TcodJoystickEvent.timestamp |
| [x] | [ ] | `tcod.event.JoystickHat.timestamp_ns` | property | TcodJoystickEvent.timestampNs |
| [x] | [ ] | `tcod.event.JoystickHat.which` | property | TcodJoystickEvent.which |
| [x] | [ ] | `tcod.event.JoystickHat.x` | property | TcodJoystickHatEvent.x |
| [x] | [ ] | `tcod.event.JoystickHat.y` | property | TcodJoystickHatEvent.y |
| [x] | [ ] | `tcod.event.KeyboardEvent` | class | TcodKeyboardEvent |
| [x] | [ ] | `tcod.event.KeyboardEvent.mod` | property | TcodKeyboardEvent.modifiers / hasModifier(...) |
| [x] | [ ] | `tcod.event.KeyboardEvent.pressed` | property | TcodKeyboardEvent.isDown |
| [x] | [ ] | `tcod.event.KeyboardEvent.repeat` | property | TcodKeyboardEvent.isRepeat |
| [x] | [ ] | `tcod.event.KeyboardEvent.scancode` | property | TcodKeyboardEvent.scancode / scancodeValue |
| [x] | [ ] | `tcod.event.KeyboardEvent.sym` | property | TcodKeyboardEvent.keycode |
| [x] | [ ] | `tcod.event.KeyboardEvent.timestamp` | property | TcodKeyboardEvent.timestamp |
| [x] | [ ] | `tcod.event.KeyboardEvent.timestamp_ns` | property | TcodKeyboardEvent.timestampNs |
| [x] | [ ] | `tcod.event.KeyboardEvent.which` | property | TcodKeyboardEvent.which |
| [x] | [ ] | `tcod.event.KeyboardEvent.window_id` | property | TcodKeyboardEvent.windowId |
| [x] | [ ] | `tcod.event.KeyDown` | class | TcodKeyboardEvent.isDown == true |
| [x] | [ ] | `tcod.event.KeyDown.mod` | property | TcodKeyboardEvent.modifiers where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.pressed` | property | TcodKeyboardEvent.isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.repeat` | property | TcodKeyboardEvent.isRepeat where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.scancode` | property | TcodKeyboardEvent.scancode / scancodeValue where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.sym` | property | TcodKeyboardEvent.keycode where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.timestamp` | property | TcodKeyboardEvent.timestamp where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.timestamp_ns` | property | TcodKeyboardEvent.timestampNs where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.which` | property | TcodKeyboardEvent.which where isDown == true. |
| [x] | [ ] | `tcod.event.KeyDown.window_id` | property | TcodKeyboardEvent.windowId where isDown == true. |
| [ ] | [ ] | `tcod.event.KeySym` | enum | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| [ ] | [ ] | `tcod.event.KeySym.keysym` | property | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| [ ] | [ ] | `tcod.event.KeySym.label` | property | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| [ ] | [ ] | `tcod.event.KeySym.scancode` | property | Dart currently exposes raw keycode plus TcodScancode, not KeySym. |
| [x] | [ ] | `tcod.event.KeyUp` | class | TcodKeyboardEvent.isDown == false |
| [x] | [ ] | `tcod.event.KeyUp.mod` | property | TcodKeyboardEvent.modifiers where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.pressed` | property | TcodKeyboardEvent.isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.repeat` | property | TcodKeyboardEvent.isRepeat where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.scancode` | property | TcodKeyboardEvent.scancode / scancodeValue where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.sym` | property | TcodKeyboardEvent.keycode where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.timestamp` | property | TcodKeyboardEvent.timestamp where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.timestamp_ns` | property | TcodKeyboardEvent.timestampNs where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.which` | property | TcodKeyboardEvent.which where isDown == false. |
| [x] | [ ] | `tcod.event.KeyUp.window_id` | property | TcodKeyboardEvent.windowId where isDown == false. |
| [x] | [ ] | `tcod.event.Modifier` | enum | TcodKeyModifier |
| [x] | [ ] | `tcod.event.Modifier.ALT` | constant | TcodKeyModifier.alt |
| [x] | [ ] | `tcod.event.Modifier.CAPS` | constant | TcodKeyModifier.capsLock |
| [x] | [ ] | `tcod.event.Modifier.CTRL` | constant | TcodKeyModifier.ctrl |
| [x] | [ ] | `tcod.event.Modifier.GUI` | constant | TcodKeyModifier.gui |
| [x] | [ ] | `tcod.event.Modifier.LALT` | constant | TcodKeyModifier.leftAlt |
| [x] | [ ] | `tcod.event.Modifier.LCTRL` | constant | TcodKeyModifier.leftCtrl |
| [x] | [ ] | `tcod.event.Modifier.LGUI` | constant | TcodKeyModifier.leftGui |
| [x] | [ ] | `tcod.event.Modifier.LSHIFT` | constant | TcodKeyModifier.leftShift |
| [x] | [ ] | `tcod.event.Modifier.MODE` | constant | TcodKeyModifier.mode |
| [x] | [ ] | `tcod.event.Modifier.NONE` | constant | TcodKeyModifier.none |
| [x] | [ ] | `tcod.event.Modifier.NUM` | constant | TcodKeyModifier.numLock |
| [x] | [ ] | `tcod.event.Modifier.RALT` | constant | TcodKeyModifier.rightAlt |
| [x] | [ ] | `tcod.event.Modifier.RCTRL` | constant | TcodKeyModifier.rightCtrl |
| [x] | [ ] | `tcod.event.Modifier.RGUI` | constant | TcodKeyModifier.rightGui |
| [x] | [ ] | `tcod.event.Modifier.RSHIFT` | constant | TcodKeyModifier.rightShift |
| [x] | [ ] | `tcod.event.Modifier.SHIFT` | constant | TcodKeyModifier.shift |
| [x] | [ ] | `tcod.event.MouseButton` | enum | TcodMouseButton |
| [x] | [ ] | `tcod.event.MouseButton.LEFT` | constant | TcodMouseButton.left |
| [x] | [ ] | `tcod.event.MouseButton.MIDDLE` | constant | TcodMouseButton.middle |
| [x] | [ ] | `tcod.event.MouseButton.RIGHT` | constant | TcodMouseButton.right |
| [x] | [ ] | `tcod.event.MouseButton.X1` | constant | TcodMouseButton.x1 |
| [x] | [ ] | `tcod.event.MouseButton.X2` | constant | TcodMouseButton.x2 |
| [x] | [ ] | `tcod.event.MouseButtonDown` | class | TcodMouseButtonEvent.isDown == true |
| [x] | [ ] | `tcod.event.MouseButtonDown.button` | property | TcodMouseButtonEvent.button where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.integer_position` | property | TcodMouseButtonEvent.integerPosition where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.position` | property | TcodMouseButtonEvent.mouseX / mouseY where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.timestamp` | property | TcodMouseButtonEvent.timestamp where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.timestamp_ns` | property | TcodMouseButtonEvent.timestampNs where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.which` | property | TcodMouseButtonEvent.which where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonDown.window_id` | property | TcodMouseButtonEvent.windowId where isDown == true. |
| [x] | [ ] | `tcod.event.MouseButtonEvent` | class | TcodMouseButtonEvent |
| [x] | [ ] | `tcod.event.MouseButtonEvent.button` | property | TcodMouseButtonEvent.button / buttonValue |
| [x] | [ ] | `tcod.event.MouseButtonEvent.integer_position` | property | TcodMouseButtonEvent.integerPosition |
| [x] | [ ] | `tcod.event.MouseButtonEvent.position` | property | TcodMouseButtonEvent.x / y |
| [x] | [ ] | `tcod.event.MouseButtonEvent.timestamp` | property | TcodMouseButtonEvent.timestamp |
| [x] | [ ] | `tcod.event.MouseButtonEvent.timestamp_ns` | property | TcodMouseButtonEvent.timestampNs |
| [x] | [ ] | `tcod.event.MouseButtonEvent.which` | property | TcodMouseButtonEvent.which |
| [x] | [ ] | `tcod.event.MouseButtonEvent.window_id` | property | TcodMouseButtonEvent.windowId |
| [x] | [ ] | `tcod.event.MouseButtonMask` | enum | Dart exposes button masks through TcodMouseMotionEvent.buttonMask / hasButton(...). |
| [x] | [ ] | `tcod.event.MouseButtonMask.LEFT` | constant | Use TcodMouseMotionEvent.hasButton(TcodMouseButton.left). |
| [x] | [ ] | `tcod.event.MouseButtonMask.MIDDLE` | constant | Use TcodMouseMotionEvent.hasButton(TcodMouseButton.middle). |
| [x] | [ ] | `tcod.event.MouseButtonMask.RIGHT` | constant | Use TcodMouseMotionEvent.hasButton(TcodMouseButton.right). |
| [x] | [ ] | `tcod.event.MouseButtonMask.X1` | constant | Use TcodMouseMotionEvent.hasButton(TcodMouseButton.x1). |
| [x] | [ ] | `tcod.event.MouseButtonMask.X2` | constant | Use TcodMouseMotionEvent.hasButton(TcodMouseButton.x2). |
| [x] | [ ] | `tcod.event.MouseButtonUp` | class | TcodMouseButtonEvent.isDown == false |
| [x] | [ ] | `tcod.event.MouseButtonUp.button` | property | TcodMouseButtonEvent.button where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.integer_position` | property | TcodMouseButtonEvent.integerPosition where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.position` | property | TcodMouseButtonEvent.mouseX / mouseY where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.timestamp` | property | TcodMouseButtonEvent.timestamp where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.timestamp_ns` | property | TcodMouseButtonEvent.timestampNs where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.which` | property | TcodMouseButtonEvent.which where isDown == false. |
| [x] | [ ] | `tcod.event.MouseButtonUp.window_id` | property | TcodMouseButtonEvent.windowId where isDown == false. |
| [x] | [ ] | `tcod.event.MouseMotion` | class | TcodMouseMotionEvent |
| [x] | [ ] | `tcod.event.MouseMotion.integer_motion` | property | TcodMouseMotionEvent.integerMotion |
| [x] | [ ] | `tcod.event.MouseMotion.integer_position` | property | TcodMouseMotionEvent.integerPosition |
| [x] | [ ] | `tcod.event.MouseMotion.motion` | property | TcodMouseMotionEvent.deltaX / deltaY |
| [x] | [ ] | `tcod.event.MouseMotion.position` | property | TcodMouseMotionEvent.x / y |
| [x] | [ ] | `tcod.event.MouseMotion.state` | property | TcodMouseMotionEvent.buttonMask / hasButton(...) |
| [x] | [ ] | `tcod.event.MouseMotion.timestamp` | property | TcodMouseMotionEvent.timestamp |
| [x] | [ ] | `tcod.event.MouseMotion.timestamp_ns` | property | TcodMouseMotionEvent.timestampNs |
| [x] | [ ] | `tcod.event.MouseMotion.which` | property | TcodMouseMotionEvent.which |
| [x] | [ ] | `tcod.event.MouseMotion.window_id` | property | TcodMouseMotionEvent.windowId |
| [x] | [ ] | `tcod.event.MouseState` | class | TcodMouseState |
| [x] | [ ] | `tcod.event.MouseState.integer_position` | property | TcodMouseState.integerPosition |
| [x] | [ ] | `tcod.event.MouseState.position` | property | TcodMouseState.position |
| [x] | [ ] | `tcod.event.MouseState.state` | property | TcodMouseState.state / hasButton(...) |
| [x] | [ ] | `tcod.event.MouseState.timestamp` | property | TcodMouseState.timestamp |
| [x] | [ ] | `tcod.event.MouseState.timestamp_ns` | property | TcodMouseState.timestampNs |
| [x] | [ ] | `tcod.event.MouseState.which` | property | TcodMouseState.which defaults to 0 because SDL_GetMouseState does not report a mouse id. |
| [x] | [ ] | `tcod.event.MouseState.window_id` | property | TcodMouseState.windowId defaults to 0 because SDL_GetMouseState does not report a window id. |
| [x] | [ ] | `tcod.event.MouseWheel` | class | TcodMouseWheelEvent |
| [x] | [ ] | `tcod.event.MouseWheel.flipped` | property | TcodMouseWheelEvent.isFlipped |
| [x] | [ ] | `tcod.event.MouseWheel.integer_position` | property | TcodMouseWheelEvent.integerPosition |
| [x] | [ ] | `tcod.event.MouseWheel.position` | property | TcodMouseWheelEvent.mouseX / mouseY |
| [x] | [ ] | `tcod.event.MouseWheel.timestamp` | property | TcodMouseWheelEvent.timestamp |
| [x] | [ ] | `tcod.event.MouseWheel.timestamp_ns` | property | TcodMouseWheelEvent.timestampNs |
| [x] | [ ] | `tcod.event.MouseWheel.which` | property | TcodMouseWheelEvent.which |
| [x] | [ ] | `tcod.event.MouseWheel.window_id` | property | TcodMouseWheelEvent.windowId |
| [x] | [ ] | `tcod.event.MouseWheel.x` | property | TcodMouseWheelEvent.deltaX / integerDeltaX |
| [x] | [ ] | `tcod.event.MouseWheel.y` | property | TcodMouseWheelEvent.deltaY / integerDeltaY |
| [ ] | [ ] | `tcod.event.Point` | class |  |
| [ ] | [ ] | `tcod.event.Point.x` | property |  |
| [ ] | [ ] | `tcod.event.Point.y` | property |  |
| [x] | [ ] | `tcod.event.Quit` | class | TcodQuitEvent |
| [x] | [ ] | `tcod.event.Quit.timestamp` | property | TcodQuitEvent.timestamp |
| [x] | [ ] | `tcod.event.Quit.timestamp_ns` | property | TcodQuitEvent.timestampNs |
| [ ] | [ ] | `tcod.event.remove_watch` | function |  |
| [x] | [ ] | `tcod.event.Scancode` | enum | TcodScancode |
| [ ] | [ ] | `tcod.event.Scancode.keysym` | property |  |
| [ ] | [ ] | `tcod.event.Scancode.label` | property |  |
| [ ] | [ ] | `tcod.event.Scancode.scancode` | property |  |
| [x] | [ ] | `tcod.event.TextInput` | class | TcodTextInputEvent |
| [x] | [ ] | `tcod.event.TextInput.text` | property | TcodTextInputEvent.text |
| [x] | [ ] | `tcod.event.TextInput.timestamp` | property | TcodTextInputEvent.timestamp |
| [x] | [ ] | `tcod.event.TextInput.timestamp_ns` | property | TcodTextInputEvent.timestampNs |
| [ ] | [ ] | `tcod.event.time` | function |  |
| [ ] | [ ] | `tcod.event.time_ns` | function |  |
| [ ] | [ ] | `tcod.event.Undefined` | class |  |
| [ ] | [ ] | `tcod.event.Undefined.timestamp` | property |  |
| [ ] | [ ] | `tcod.event.Undefined.timestamp_ns` | property |  |
| [x] | [ ] | `tcod.event.wait` | function | TcodContext.waitForEvent(...) |
| [x] | [ ] | `tcod.event.WindowEvent` | class | TcodWindowEvent |
| [x] | [ ] | `tcod.event.WindowEvent.data` | property | TcodWindowEvent.data1 / data2 |
| [x] | [ ] | `tcod.event.WindowEvent.timestamp` | property | TcodWindowEvent.timestamp |
| [x] | [ ] | `tcod.event.WindowEvent.timestamp_ns` | property | TcodWindowEvent.timestampNs |
| [x] | [ ] | `tcod.event.WindowEvent.type` | property | TcodWindowEvent.kind / type |
| [x] | [ ] | `tcod.event.WindowEvent.window_id` | property | TcodWindowEvent.windowId |
| [x] | [ ] | `tcod.event.WindowMoved` | class | TcodWindowEvent.kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.data` | property | TcodWindowEvent.data1 / data2 where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.timestamp` | property | TcodWindowEvent.timestamp where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.timestamp_ns` | property | TcodWindowEvent.timestampNs where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.type` | property | TcodWindowEvent.kind / type where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.window_id` | property | TcodWindowEvent.windowId where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.x` | property | TcodWindowEvent.data1 where kind == moved. |
| [x] | [ ] | `tcod.event.WindowMoved.y` | property | TcodWindowEvent.data2 where kind == moved. |
| [x] | [ ] | `tcod.event.WindowResized` | class | TcodWindowEvent.kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.data` | property | TcodWindowEvent.data1 / data2 where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.height` | property | TcodWindowEvent.data2 where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.timestamp` | property | TcodWindowEvent.timestamp where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.timestamp_ns` | property | TcodWindowEvent.timestampNs where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.type` | property | TcodWindowEvent.kind / type where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.width` | property | TcodWindowEvent.data1 where kind == resized. |
| [x] | [ ] | `tcod.event.WindowResized.window_id` | property | TcodWindowEvent.windowId where kind == resized. |

## tcod.image

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.image.Image` | class | TcodImage.create(...) / TcodImage.load(...) |
| [x] | [ ] | `tcod.image.Image.blit` | method | TcodImage.blit(...) |
| [x] | [ ] | `tcod.image.Image.blit_2x` | method | TcodImage.blit2x(...) |
| [x] | [ ] | `tcod.image.Image.blit_rect` | method | TcodImage.blitRect(...) |
| [x] | [ ] | `tcod.image.Image.clear` | method | TcodImage.clear(...) |
| [x] | [ ] | `tcod.image.Image.from_array` | method | TcodImage.fromRgbPixels(...) / TcodImage.fromRgbRows(...) |
| [x] | [ ] | `tcod.image.Image.from_file` | method | TcodImage.load(...) |
| [x] | [ ] | `tcod.image.Image.get_alpha` | method | TcodImage.getAlpha(...) |
| [x] | [ ] | `tcod.image.Image.get_mipmap_pixel` | method | TcodImage.getMipmapPixel(...) |
| [x] | [ ] | `tcod.image.Image.get_pixel` | method | TcodImage.getPixel(...) |
| [x] | [ ] | `tcod.image.Image.height` | property | TcodImage.size.height |
| [x] | [ ] | `tcod.image.Image.hflip` | method | TcodImage.flipHorizontal() |
| [x] | [ ] | `tcod.image.Image.invert` | method | TcodImage.invert() |
| [x] | [ ] | `tcod.image.Image.put_pixel` | method | TcodImage.putPixel(...) |
| [x] | [ ] | `tcod.image.Image.refresh_console` | method | TcodImage.refreshFromConsole(...) |
| [x] | [ ] | `tcod.image.Image.rotate90` | method | TcodImage.rotate90(...) |
| [x] | [ ] | `tcod.image.Image.save_as` | method | TcodImage.save(...) |
| [x] | [ ] | `tcod.image.Image.scale` | method | TcodImage.scale(...) |
| [x] | [ ] | `tcod.image.Image.set_key_color` | method | TcodImage.setKeyColor(...) |
| [x] | [ ] | `tcod.image.Image.vflip` | method | TcodImage.flipVertical() |
| [x] | [ ] | `tcod.image.Image.width` | property | TcodImage.size.width |
| [x] | [ ] | `tcod.image.load` | function | TcodImage.load(...) |

## tcod.los

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.los.bresenham` | function | TcodLine.bresenham(...) |

## tcod.map

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.map.compute_fov` | function | `computeFov(transparency, (x: x, y: y))` takes and returns grids indexed as `[x][y]`. |

## tcod.noise

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.noise.Algorithm` | enum | `TcodNoiseAlgorithm` |
| [x] | [ ] | `tcod.noise.Algorithm.PERLIN` | constant | `TcodNoiseAlgorithm.perlin` |
| [x] | [ ] | `tcod.noise.Algorithm.SIMPLEX` | constant | `TcodNoiseAlgorithm.simplex` |
| [x] | [ ] | `tcod.noise.Algorithm.WAVELET` | constant | `TcodNoiseAlgorithm.wavelet` |
| [ ] | [x] | `tcod.noise.grid` | function | Partial 2D grid coverage via `TcodNoise.sampleGrid2D(...)`. |
| [x] | [ ] | `tcod.noise.Implementation` | enum | `TcodNoiseImplementation` |
| [x] | [ ] | `tcod.noise.Implementation.FBM` | constant | `TcodNoiseImplementation.fbm` |
| [x] | [ ] | `tcod.noise.Implementation.SIMPLE` | constant | `TcodNoiseImplementation.simple` |
| [x] | [ ] | `tcod.noise.Implementation.TURBULENCE` | constant | `TcodNoiseImplementation.turbulence` |
| [x] | [ ] | `tcod.noise.Noise` | class | `TcodNoise.create(...)` |
| [x] | [ ] | `tcod.noise.Noise.algorithm` | property | `TcodNoise.algorithm` |
| [x] | [ ] | `tcod.noise.Noise.dimensions` | property | `TcodNoise.dimensions` |
| [x] | [ ] | `tcod.noise.Noise.get_point` | method | `TcodNoise.getPoint(...)` |
| [x] | [ ] | `tcod.noise.Noise.hurst` | property | `TcodNoise.hurst` |
| [x] | [ ] | `tcod.noise.Noise.implementation` | property | `TcodNoise.implementation` |
| [x] | [ ] | `tcod.noise.Noise.lacunarity` | property | `TcodNoise.lacunarity` |
| [ ] | [ ] | `tcod.noise.Noise.noise_c` | property | Raw native pointer is not public. |
| [x] | [ ] | `tcod.noise.Noise.octaves` | property | `TcodNoise.octaves` |
| [ ] | [x] | `tcod.noise.Noise.sample_mgrid` | method | Partial 2D grid coverage via `TcodNoise.sampleGrid2D(...)`; no NumPy-style mgrid API. |
| [ ] | [x] | `tcod.noise.Noise.sample_ogrid` | method | Partial 2D grid coverage via `TcodNoise.sampleGrid2D(...)`; no NumPy-style ogrid API. |

## tcod.path

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [ ] | [x] | `tcod.path.AStar` | class | TcodPath.createFromMap(...) covers map-backed A* paths. |
| [ ] | [x] | `tcod.path.AStar.get_path` | method | Use TcodPath.compute(...), get(...), size, and walk(...). |
| [ ] | [ ] | `tcod.path.CustomGraph` | class |  |
| [ ] | [ ] | `tcod.path.CustomGraph.add_edge` | method |  |
| [ ] | [ ] | `tcod.path.CustomGraph.add_edges` | method |  |
| [ ] | [ ] | `tcod.path.CustomGraph.ndim` | property |  |
| [ ] | [ ] | `tcod.path.CustomGraph.set_heuristic` | method |  |
| [ ] | [ ] | `tcod.path.CustomGraph.shape` | property |  |
| [x] | [ ] | `tcod.path.Dijkstra` | class | TcodDijkstra.create(...) |
| [x] | [ ] | `tcod.path.Dijkstra.get_path` | method | Use TcodDijkstra.setPath(...), get(...), size, and walk(). |
| [x] | [ ] | `tcod.path.Dijkstra.set_goal` | method | Use TcodDijkstra.compute(rootX, rootY), then setPath(...) for a target. |
| [ ] | [ ] | `tcod.path.dijkstra2d` | function |  |
| [ ] | [ ] | `tcod.path.EdgeCostCallback` | type alias |  |
| [ ] | [ ] | `tcod.path.hillclimb2d` | function |  |
| [ ] | [ ] | `tcod.path.maxarray` | function |  |
| [ ] | [ ] | `tcod.path.NodeCostArray` | type alias |  |
| [ ] | [x] | `tcod.path.path2d` | function | `TcodPathfinder.path2d(...)` handles one start and multiple goals. |
| [ ] | [x] | `tcod.path.Pathfinder` | class | `TcodPathfinder(TcodSimpleGraph(...))` supports weighted 2D grids. |
| [x] | [ ] | `tcod.path.Pathfinder.add_root` | method | `TcodPathfinder.addRoot((x: x, y: y), distance: value)`. |
| [x] | [ ] | `tcod.path.Pathfinder.clear` | method | TcodPathfinder.clear(). |
| [ ] | [x] | `tcod.path.Pathfinder.distance` | property | `TcodPathfinder.distance` returns a snapshot indexed as `[x][y]`. Read a single value with `distanceAt(x, y)`. |
| [x] | [ ] | `tcod.path.Pathfinder.path_from` | method | `TcodPathfinder.pathFrom((x: x, y: y))`. |
| [x] | [ ] | `tcod.path.Pathfinder.path_to` | method | `TcodPathfinder.pathTo((x: x, y: y))`. |
| [x] | [ ] | `tcod.path.Pathfinder.rebuild_frontier` | method | TcodPathfinder.rebuildFrontier(). |
| [ ] | [x] | `tcod.path.Pathfinder.resolve` | method | `TcodPathfinder.resolve(goal: ...)` runs Dijkstra to the goal or computes the full field. `computeStep()` expands one cell. |
| [ ] | [x] | `tcod.path.Pathfinder.traversal` | property | `TcodPathfinder.traversal` returns a snapshot of predecessors indexed as `[x][y]`. |
| [ ] | [x] | `tcod.path.SimpleGraph` | class | `TcodSimpleGraph(cost: ..., cardinal: ..., diagonal: ...)` copies a weighted grid indexed as `[x][y]`. |
| [ ] | [x] | `tcod.path.SimpleGraph.ndim` | property | `TcodSimpleGraph` is always two-dimensional. |
| [ ] | [ ] | `tcod.path.SimpleGraph.set_heuristic` | method |  |
| [ ] | [x] | `tcod.path.SimpleGraph.shape` | property | Use `TcodSimpleGraph.width` and `height`. |

## tcod.random

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.random.Random` | class | TcodRandom.create(...) |
| [ ] | [x] | `tcod.random.Random.gauss` | method | Use TcodRandomDistribution.gaussian with nextDouble(...). |
| [ ] | [x] | `tcod.random.Random.inverse_gauss` | method | Use gaussian inverse distributions with nextDouble(...). |
| [x] | [ ] | `tcod.random.Random.randint` | method | TcodRandom.nextInt(...) |
| [ ] | [ ] | `tcod.random.Random.random_c` | property |  |
| [x] | [ ] | `tcod.random.Random.uniform` | method | TcodRandom.nextDouble(...) |

## tcod.render

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [ ] | [ ] | `tcod.render.SDLConsoleRender` | class |  |
| [ ] | [ ] | `tcod.render.SDLConsoleRender.atlas` | property |  |
| [ ] | [ ] | `tcod.render.SDLConsoleRender.render` | method |  |
| [ ] | [ ] | `tcod.render.SDLTilesetAtlas` | class |  |
| [ ] | [ ] | `tcod.render.SDLTilesetAtlas.tileset` | property |  |

## tcod.tileset

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [x] | [ ] | `tcod.tileset.CHARMAP_CP437` | constant | TcodTilesetCharmap.cp437 |
| [x] | [ ] | `tcod.tileset.CHARMAP_TCOD` | constant | TcodTilesetCharmap.tcod |
| [x] | [ ] | `tcod.tileset.load_bdf` | function | `TcodTileset.loadBdf(path: ...)`. Dart also supports `loadBdfFromMemory(bytes: ...)`. |
| [x] | [ ] | `tcod.tileset.load_tilesheet` | function | TcodTileset.loadTilesheet(...) |
| [x] | [ ] | `tcod.tileset.load_truetype_font` | function | TcodTileset.loadTrueType(...) |
| [ ] | [ ] | `tcod.tileset.procedural_block_elements` | function |  |
| [x] | [ ] | `tcod.tileset.Tileset` | class | TcodTileset.loadTilesheet(...) |
| [x] | [ ] | `tcod.tileset.Tileset.get_tile` | method | TcodTileset.getTile(...) / getTileInto(...) |
| [ ] | [x] | `tcod.tileset.Tileset.remap` | method | TcodTileset.assignTile(...) remaps one tile/codepoint pair. |
| [ ] | [ ] | `tcod.tileset.Tileset.render` | method |  |
| [x] | [ ] | `tcod.tileset.Tileset.tile_height` | property | TcodTileset.tileHeight |
| [x] | [ ] | `tcod.tileset.Tileset.tile_shape` | property | TcodTileset.tileWidth / tileHeight |
| [x] | [ ] | `tcod.tileset.Tileset.tile_width` | property | TcodTileset.tileWidth |

## Newly listed methods and properties

These entries were missing from the previous inventory. The event classes
below document the native SDL event pointer as an inherited attribute.
See the [Python event reference](https://python-tcod.readthedocs.io/en/latest/tcod/event.html#tcod.event.Event.sdl_event).

| Implemented | Partial | Python API | Kind | Dart API / Note |
| --- | --- | --- | --- | --- |
| [ ] | [ ] | `tcod.event.ControllerAxis.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.ControllerButton.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.ControllerDevice.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.ControllerEvent.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.Event.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickAxis.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickBall.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickButton.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickDevice.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickEvent.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.JoystickHat.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.KeyDown.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.KeyUp.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.KeyboardEvent.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseButtonDown.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseButtonEvent.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseButtonUp.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseMotion.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseState.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.MouseWheel.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.Quit.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.TextInput.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.Undefined.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.WindowEvent.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.WindowMoved.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
| [ ] | [ ] | `tcod.event.WindowResized.sdl_event` | attribute | The SDL event pointer is internal in Dart. |
