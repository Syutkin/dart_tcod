# SDL Event Type Inventory

This document tracks the `SDL_EventType` values currently present in the
generated bindings and whether each event is mapped by the safe
`TcodContext` event API.

Inventory rules:

- Source enum: `lib/src/bindings/tcod.g.dart` `SDL_EventType`.
- Implemented means `mapContextEventFromSdl` returns a public
  `TcodContextEvent` for this SDL event type.
- Skipped means the event can be read from SDL, but the current safe queue API
  logs it as unsupported and continues to the next event.
- Python analog means `.agents/docs/python_tcod_public_api.md` lists a specific
  `tcod.event` event class or dispatch hook for the same event kind;
  generic fallback events such as `tcod.event.Undefined` are not counted.

| Implemented | Python analog | Value | SDL event type | Dart event | Python API |
| --- | --- | ---: | --- | --- | --- |
| [ ] | [ ] | 0 | `SDL_EVENT_FIRST` | Skipped | None documented |
| [x] | [x] | 256 | `SDL_EVENT_QUIT` | `TcodQuitEvent` | `tcod.event.Quit` |
| [ ] | [ ] | 257 | `SDL_EVENT_TERMINATING` | Skipped | None documented |
| [ ] | [ ] | 258 | `SDL_EVENT_LOW_MEMORY` | Skipped | None documented |
| [ ] | [ ] | 259 | `SDL_EVENT_WILL_ENTER_BACKGROUND` | Skipped | None documented |
| [ ] | [ ] | 260 | `SDL_EVENT_DID_ENTER_BACKGROUND` | Skipped | None documented |
| [ ] | [ ] | 261 | `SDL_EVENT_WILL_ENTER_FOREGROUND` | Skipped | None documented |
| [ ] | [ ] | 262 | `SDL_EVENT_DID_ENTER_FOREGROUND` | Skipped | None documented |
| [ ] | [ ] | 263 | `SDL_EVENT_LOCALE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 264 | `SDL_EVENT_SYSTEM_THEME_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 337 | `SDL_EVENT_DISPLAY_ORIENTATION` | Skipped | None documented |
| [ ] | [ ] | 338 | `SDL_EVENT_DISPLAY_ADDED` | Skipped | None documented |
| [ ] | [ ] | 339 | `SDL_EVENT_DISPLAY_REMOVED` | Skipped | None documented |
| [ ] | [ ] | 340 | `SDL_EVENT_DISPLAY_MOVED` | Skipped | None documented |
| [ ] | [ ] | 341 | `SDL_EVENT_DISPLAY_DESKTOP_MODE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 342 | `SDL_EVENT_DISPLAY_CURRENT_MODE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 343 | `SDL_EVENT_DISPLAY_CONTENT_SCALE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 344 | `SDL_EVENT_DISPLAY_USABLE_BOUNDS_CHANGED` | Skipped | None documented |
| [x] | [x] | 514 | `SDL_EVENT_WINDOW_SHOWN` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowshown` |
| [x] | [x] | 515 | `SDL_EVENT_WINDOW_HIDDEN` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowhidden` |
| [x] | [x] | 516 | `SDL_EVENT_WINDOW_EXPOSED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowexposed` |
| [x] | [x] | 517 | `SDL_EVENT_WINDOW_MOVED` | `TcodWindowEvent` | `tcod.event.WindowMoved` |
| [x] | [x] | 518 | `SDL_EVENT_WINDOW_RESIZED` | `TcodWindowEvent` | `tcod.event.WindowResized` |
| [ ] | [ ] | 519 | `SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 520 | `SDL_EVENT_WINDOW_METAL_VIEW_RESIZED` | Skipped | None documented |
| [x] | [x] | 521 | `SDL_EVENT_WINDOW_MINIMIZED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowminimized` |
| [x] | [x] | 522 | `SDL_EVENT_WINDOW_MAXIMIZED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowmaximized` |
| [x] | [x] | 523 | `SDL_EVENT_WINDOW_RESTORED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowrestored` |
| [x] | [x] | 524 | `SDL_EVENT_WINDOW_MOUSE_ENTER` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowenter` |
| [x] | [x] | 525 | `SDL_EVENT_WINDOW_MOUSE_LEAVE` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowleave` |
| [x] | [x] | 526 | `SDL_EVENT_WINDOW_FOCUS_GAINED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowfocusgained` |
| [x] | [x] | 527 | `SDL_EVENT_WINDOW_FOCUS_LOST` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowfocuslost` |
| [x] | [x] | 528 | `SDL_EVENT_WINDOW_CLOSE_REQUESTED` | `TcodWindowEvent` | `tcod.event.WindowEvent` / `ev_windowclose` |
| [ ] | [ ] | 529 | `SDL_EVENT_WINDOW_HIT_TEST` | Skipped | None documented |
| [ ] | [ ] | 530 | `SDL_EVENT_WINDOW_ICCPROF_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 531 | `SDL_EVENT_WINDOW_DISPLAY_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 532 | `SDL_EVENT_WINDOW_DISPLAY_SCALE_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 533 | `SDL_EVENT_WINDOW_SAFE_AREA_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 534 | `SDL_EVENT_WINDOW_OCCLUDED` | Skipped | None documented |
| [ ] | [ ] | 535 | `SDL_EVENT_WINDOW_ENTER_FULLSCREEN` | Skipped | None documented |
| [ ] | [ ] | 536 | `SDL_EVENT_WINDOW_LEAVE_FULLSCREEN` | Skipped | None documented |
| [ ] | [ ] | 537 | `SDL_EVENT_WINDOW_DESTROYED` | Skipped | None documented |
| [ ] | [ ] | 538 | `SDL_EVENT_WINDOW_HDR_STATE_CHANGED` | Skipped | None documented |
| [x] | [x] | 768 | `SDL_EVENT_KEY_DOWN` | `TcodKeyboardEvent` | `tcod.event.KeyDown` |
| [x] | [x] | 769 | `SDL_EVENT_KEY_UP` | `TcodKeyboardEvent` | `tcod.event.KeyUp` |
| [ ] | [ ] | 770 | `SDL_EVENT_TEXT_EDITING` | Skipped | None documented |
| [x] | [x] | 771 | `SDL_EVENT_TEXT_INPUT` | `TcodTextInputEvent` | `tcod.event.TextInput` |
| [ ] | [ ] | 772 | `SDL_EVENT_KEYMAP_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 773 | `SDL_EVENT_KEYBOARD_ADDED` | Skipped | None documented |
| [ ] | [ ] | 774 | `SDL_EVENT_KEYBOARD_REMOVED` | Skipped | None documented |
| [ ] | [ ] | 775 | `SDL_EVENT_TEXT_EDITING_CANDIDATES` | Skipped | None documented |
| [ ] | [ ] | 776 | `SDL_EVENT_SCREEN_KEYBOARD_SHOWN` | Skipped | None documented |
| [ ] | [ ] | 777 | `SDL_EVENT_SCREEN_KEYBOARD_HIDDEN` | Skipped | None documented |
| [x] | [x] | 1024 | `SDL_EVENT_MOUSE_MOTION` | `TcodMouseMotionEvent` | `tcod.event.MouseMotion` |
| [x] | [x] | 1025 | `SDL_EVENT_MOUSE_BUTTON_DOWN` | `TcodMouseButtonEvent` | `tcod.event.MouseButtonDown` |
| [x] | [x] | 1026 | `SDL_EVENT_MOUSE_BUTTON_UP` | `TcodMouseButtonEvent` | `tcod.event.MouseButtonUp` |
| [x] | [x] | 1027 | `SDL_EVENT_MOUSE_WHEEL` | `TcodMouseWheelEvent` | `tcod.event.MouseWheel` |
| [ ] | [ ] | 1028 | `SDL_EVENT_MOUSE_ADDED` | Skipped | None documented |
| [ ] | [ ] | 1029 | `SDL_EVENT_MOUSE_REMOVED` | Skipped | None documented |
| [x] | [x] | 1536 | `SDL_EVENT_JOYSTICK_AXIS_MOTION` | `TcodJoystickAxisEvent` | `tcod.event.JoystickAxis` |
| [x] | [x] | 1537 | `SDL_EVENT_JOYSTICK_BALL_MOTION` | `TcodJoystickBallEvent` | `tcod.event.JoystickBall` |
| [x] | [x] | 1538 | `SDL_EVENT_JOYSTICK_HAT_MOTION` | `TcodJoystickHatEvent` | `tcod.event.JoystickHat` |
| [x] | [x] | 1539 | `SDL_EVENT_JOYSTICK_BUTTON_DOWN` | `TcodJoystickButtonEvent` | `tcod.event.JoystickButton` |
| [x] | [x] | 1540 | `SDL_EVENT_JOYSTICK_BUTTON_UP` | `TcodJoystickButtonEvent` | `tcod.event.JoystickButton` |
| [x] | [x] | 1541 | `SDL_EVENT_JOYSTICK_ADDED` | `TcodJoystickDeviceEvent` | `tcod.event.JoystickDevice` |
| [x] | [x] | 1542 | `SDL_EVENT_JOYSTICK_REMOVED` | `TcodJoystickDeviceEvent` | `tcod.event.JoystickDevice` |
| [ ] | [ ] | 1543 | `SDL_EVENT_JOYSTICK_BATTERY_UPDATED` | Skipped | None documented |
| [ ] | [ ] | 1544 | `SDL_EVENT_JOYSTICK_UPDATE_COMPLETE` | Skipped | None documented |
| [x] | [x] | 1616 | `SDL_EVENT_GAMEPAD_AXIS_MOTION` | `TcodGamepadAxisEvent` | `tcod.event.ControllerAxis` |
| [x] | [x] | 1617 | `SDL_EVENT_GAMEPAD_BUTTON_DOWN` | `TcodGamepadButtonEvent` | `tcod.event.ControllerButton` |
| [x] | [x] | 1618 | `SDL_EVENT_GAMEPAD_BUTTON_UP` | `TcodGamepadButtonEvent` | `tcod.event.ControllerButton` |
| [x] | [x] | 1619 | `SDL_EVENT_GAMEPAD_ADDED` | `TcodGamepadDeviceEvent` | `tcod.event.ControllerDevice` |
| [x] | [x] | 1620 | `SDL_EVENT_GAMEPAD_REMOVED` | `TcodGamepadDeviceEvent` | `tcod.event.ControllerDevice` |
| [x] | [x] | 1621 | `SDL_EVENT_GAMEPAD_REMAPPED` | `TcodGamepadDeviceEvent` | `tcod.event.ControllerDevice` / `ev_controllerdeviceremapped` |
| [ ] | [ ] | 1622 | `SDL_EVENT_GAMEPAD_TOUCHPAD_DOWN` | Skipped | None documented |
| [ ] | [ ] | 1623 | `SDL_EVENT_GAMEPAD_TOUCHPAD_MOTION` | Skipped | None documented |
| [ ] | [ ] | 1624 | `SDL_EVENT_GAMEPAD_TOUCHPAD_UP` | Skipped | None documented |
| [ ] | [ ] | 1625 | `SDL_EVENT_GAMEPAD_SENSOR_UPDATE` | Skipped | None documented |
| [ ] | [ ] | 1626 | `SDL_EVENT_GAMEPAD_UPDATE_COMPLETE` | Skipped | None documented |
| [ ] | [ ] | 1627 | `SDL_EVENT_GAMEPAD_STEAM_HANDLE_UPDATED` | Skipped | None documented |
| [ ] | [ ] | 1792 | `SDL_EVENT_FINGER_DOWN` | Skipped | None documented |
| [ ] | [ ] | 1793 | `SDL_EVENT_FINGER_UP` | Skipped | None documented |
| [ ] | [ ] | 1794 | `SDL_EVENT_FINGER_MOTION` | Skipped | None documented |
| [ ] | [ ] | 1795 | `SDL_EVENT_FINGER_CANCELED` | Skipped | None documented |
| [ ] | [ ] | 1808 | `SDL_EVENT_PINCH_BEGIN` | Skipped | None documented |
| [ ] | [ ] | 1809 | `SDL_EVENT_PINCH_UPDATE` | Skipped | None documented |
| [ ] | [ ] | 1810 | `SDL_EVENT_PINCH_END` | Skipped | None documented |
| [ ] | [ ] | 2304 | `SDL_EVENT_CLIPBOARD_UPDATE` | Skipped | None documented |
| [ ] | [ ] | 4096 | `SDL_EVENT_DROP_FILE` | Skipped | None documented |
| [ ] | [ ] | 4097 | `SDL_EVENT_DROP_TEXT` | Skipped | None documented |
| [ ] | [ ] | 4098 | `SDL_EVENT_DROP_BEGIN` | Skipped | None documented |
| [ ] | [ ] | 4099 | `SDL_EVENT_DROP_COMPLETE` | Skipped | None documented |
| [ ] | [ ] | 4100 | `SDL_EVENT_DROP_POSITION` | Skipped | None documented |
| [ ] | [ ] | 4352 | `SDL_EVENT_AUDIO_DEVICE_ADDED` | Skipped | None documented |
| [ ] | [ ] | 4353 | `SDL_EVENT_AUDIO_DEVICE_REMOVED` | Skipped | None documented |
| [ ] | [ ] | 4354 | `SDL_EVENT_AUDIO_DEVICE_FORMAT_CHANGED` | Skipped | None documented |
| [ ] | [ ] | 4608 | `SDL_EVENT_SENSOR_UPDATE` | Skipped | None documented |
| [ ] | [ ] | 4864 | `SDL_EVENT_PEN_PROXIMITY_IN` | Skipped | None documented |
| [ ] | [ ] | 4865 | `SDL_EVENT_PEN_PROXIMITY_OUT` | Skipped | None documented |
| [ ] | [ ] | 4866 | `SDL_EVENT_PEN_DOWN` | Skipped | None documented |
| [ ] | [ ] | 4867 | `SDL_EVENT_PEN_UP` | Skipped | None documented |
| [ ] | [ ] | 4868 | `SDL_EVENT_PEN_BUTTON_DOWN` | Skipped | None documented |
| [ ] | [ ] | 4869 | `SDL_EVENT_PEN_BUTTON_UP` | Skipped | None documented |
| [ ] | [ ] | 4870 | `SDL_EVENT_PEN_MOTION` | Skipped | None documented |
| [ ] | [ ] | 4871 | `SDL_EVENT_PEN_AXIS` | Skipped | None documented |
| [ ] | [ ] | 5120 | `SDL_EVENT_CAMERA_DEVICE_ADDED` | Skipped | None documented |
| [ ] | [ ] | 5121 | `SDL_EVENT_CAMERA_DEVICE_REMOVED` | Skipped | None documented |
| [ ] | [ ] | 5122 | `SDL_EVENT_CAMERA_DEVICE_APPROVED` | Skipped | None documented |
| [ ] | [ ] | 5123 | `SDL_EVENT_CAMERA_DEVICE_DENIED` | Skipped | None documented |
| [ ] | [ ] | 8192 | `SDL_EVENT_RENDER_TARGETS_RESET` | Skipped | None documented |
| [ ] | [ ] | 8193 | `SDL_EVENT_RENDER_DEVICE_RESET` | Skipped | None documented |
| [ ] | [ ] | 8194 | `SDL_EVENT_RENDER_DEVICE_LOST` | Skipped | None documented |
| [ ] | [ ] | 16384 | `SDL_EVENT_PRIVATE0` | Skipped | None documented |
| [ ] | [ ] | 16385 | `SDL_EVENT_PRIVATE1` | Skipped | None documented |
| [ ] | [ ] | 16386 | `SDL_EVENT_PRIVATE2` | Skipped | None documented |
| [ ] | [ ] | 16387 | `SDL_EVENT_PRIVATE3` | Skipped | None documented |
| [ ] | [ ] | 32512 | `SDL_EVENT_POLL_SENTINEL` | Skipped | None documented |
| [ ] | [ ] | 32768 | `SDL_EVENT_USER` | Skipped | None documented |
| [ ] | [ ] | 65535 | `SDL_EVENT_LAST` | Skipped | None documented |
| [ ] | [ ] | 2147483647 | `SDL_EVENT_ENUM_PADDING` | Skipped | None documented |
