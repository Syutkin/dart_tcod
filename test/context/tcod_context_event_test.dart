import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/context/src/tcod_context_event_mapper.dart'
    as internal;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('TcodContextEvent exports', () {
    test('event types are available from the public package entrypoint', () {
      const quit = TcodQuitEvent(timestamp: Duration(microseconds: 1));
      const window = TcodWindowEvent(
        timestamp: Duration(microseconds: 6),
        kind: TcodWindowEventType.moved,
        type: 517,
        windowId: 42,
        data1: 80,
        data2: 25,
      );
      const key = TcodKeyboardEvent(
        timestamp: Duration(microseconds: 2),
        isDown: true,
        isRepeat: false,
        keycode: 97,
        scancode: 4,
        modifiers: 0,
        raw: 30,
      );
      const motion = TcodMouseMotionEvent(
        timestamp: Duration(microseconds: 3),
        x: 4.5,
        y: 5.5,
        deltaX: 1.25,
        deltaY: -0.75,
        buttonMask: 3,
      );
      const button = TcodMouseButtonEvent(
        timestamp: Duration(microseconds: 4),
        isDown: true,
        button: 1,
        clicks: 2,
        x: 6.5,
        y: 7.5,
      );
      const wheel = TcodMouseWheelEvent(
        timestamp: Duration(microseconds: 5),
        deltaX: 1.0,
        deltaY: -2.0,
        mouseX: 8.5,
        mouseY: 9.5,
        integerDeltaX: 1,
        integerDeltaY: -2,
        isFlipped: true,
      );
      const text = TcodTextInputEvent(
        timestamp: Duration(microseconds: 7),
        windowId: 8,
        text: 'a',
      );
      const joystickAxis = TcodJoystickAxisEvent(
        timestamp: Duration(microseconds: 8),
        which: 9,
        axis: 1,
        value: 32767,
      );
      const joystickBall = TcodJoystickBallEvent(
        timestamp: Duration(microseconds: 9),
        which: 10,
        ball: 2,
        deltaX: 3,
        deltaY: -4,
      );
      const joystickHat = TcodJoystickHatEvent(
        timestamp: Duration(microseconds: 10),
        which: 11,
        hat: 0,
        value: 0x03,
      );
      const joystickButton = TcodJoystickButtonEvent(
        timestamp: Duration(microseconds: 11),
        which: 12,
        button: 3,
        isDown: true,
      );
      const joystickDevice = TcodJoystickDeviceEvent(
        timestamp: Duration(microseconds: 12),
        which: 13,
        isAdded: true,
      );
      const gamepadAxis = TcodGamepadAxisEvent(
        timestamp: Duration(microseconds: 13),
        which: 14,
        axis: 1,
        value: 32767,
      );
      const gamepadButton = TcodGamepadButtonEvent(
        timestamp: Duration(microseconds: 14),
        which: 15,
        button: 3,
        isDown: true,
      );
      const gamepadDevice = TcodGamepadDeviceEvent(
        timestamp: Duration(microseconds: 15),
        which: 16,
        isAdded: false,
        isRemoved: false,
        isRemapped: true,
      );

      expect(quit, isA<TcodContextEvent>());
      expect(window, isA<TcodContextEvent>());
      expect(key, isA<TcodContextEvent>());
      expect(motion, isA<TcodContextEvent>());
      expect(button, isA<TcodContextEvent>());
      expect(wheel, isA<TcodContextEvent>());
      expect(text, isA<TcodContextEvent>());
      expect(joystickAxis, isA<TcodJoystickEvent>());
      expect(joystickBall, isA<TcodJoystickEvent>());
      expect(joystickHat, isA<TcodJoystickEvent>());
      expect(joystickButton, isA<TcodJoystickEvent>());
      expect(joystickDevice, isA<TcodJoystickEvent>());
      expect(gamepadAxis, isA<TcodGamepadEvent>());
      expect(gamepadButton, isA<TcodGamepadEvent>());
      expect(gamepadDevice, isA<TcodGamepadEvent>());
    });

    test('event values implement equality and readable toString output', () {
      const first = TcodMouseWheelEvent(
        timestamp: Duration(microseconds: 55),
        deltaX: 1.0,
        deltaY: -2.0,
        mouseX: 3.5,
        mouseY: 4.5,
        integerDeltaX: 1,
        integerDeltaY: -2,
        isFlipped: false,
      );
      const second = TcodMouseWheelEvent(
        timestamp: Duration(microseconds: 55),
        deltaX: 1.0,
        deltaY: -2.0,
        mouseX: 3.5,
        mouseY: 4.5,
        integerDeltaX: 1,
        integerDeltaY: -2,
        isFlipped: false,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.toString(), contains('TcodMouseWheelEvent'));
      expect(first.toString(), contains('integerDeltaY: -2'));
    });

    test('events infer nanosecond timestamps from Duration constructors', () {
      const event = TcodQuitEvent(timestamp: Duration(microseconds: 12));

      expect(event.timestampNs, 12000);
      expect(event.toString(), contains('timestampNs: 12000'));
    });

    test('mouse events expose integer convenience getters', () {
      const motion = TcodMouseMotionEvent(
        timestamp: Duration.zero,
        x: 10.75,
        y: -20.25,
        deltaX: 1.9,
        deltaY: -2.9,
        buttonMask: 0,
      );
      const button = TcodMouseButtonEvent(
        timestamp: Duration.zero,
        isDown: true,
        button: 1,
        clicks: 1,
        x: 33.75,
        y: -44.75,
      );
      const wheel = TcodMouseWheelEvent(
        timestamp: Duration.zero,
        deltaX: 0,
        deltaY: 0,
        mouseX: 18.75,
        mouseY: -27.5,
        integerDeltaX: 0,
        integerDeltaY: 0,
        isFlipped: false,
      );

      expect(motion.integerPosition, (x: 10, y: -20));
      expect(motion.integerMotion, (x: 1, y: -2));
      expect(button.integerPosition, (x: 33, y: -44));
      expect(wheel.integerPosition, (x: 18, y: -27));
    });

    test('window event values expose helpers and readable output', () {
      const first = TcodWindowEvent(
        timestamp: Duration(microseconds: 65),
        kind: TcodWindowEventType.resized,
        type: 518,
        windowId: 123,
        data1: 100,
        data2: 50,
      );
      const second = TcodWindowEvent(
        timestamp: Duration(microseconds: 65),
        kind: TcodWindowEventType.resized,
        type: 518,
        windowId: 123,
        data1: 100,
        data2: 50,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.isResized, isTrue);
      expect(first.isMoved, isFalse);
      expect(first.toString(), contains('TcodWindowEvent'));
      expect(first.toString(), contains('windowId: 123'));
      expect(first.toString(), contains('data2: 50'));
    });

    test('joystick event values expose helpers and readable output', () {
      const first = TcodJoystickHatEvent(
        timestamp: Duration(microseconds: 75),
        timestampNs: 75000,
        which: 123,
        hat: 2,
        value: 0x09,
      );
      const second = TcodJoystickHatEvent(
        timestamp: Duration(microseconds: 75),
        timestampNs: 75000,
        which: 123,
        hat: 2,
        value: 0x09,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.joystickId, 123);
      expect(first.x, -1);
      expect(first.y, -1);
      expect(first.toString(), contains('TcodJoystickHatEvent'));
      expect(first.toString(), contains('which: 123'));
      expect(first.toString(), contains('x: -1'));
      expect(first.toString(), contains('y: -1'));
    });

    test('joystick hat event derives centered and cardinal directions', () {
      const centered = TcodJoystickHatEvent(
        timestamp: Duration.zero,
        which: 1,
        hat: 0,
        value: 0x00,
      );
      const right = TcodJoystickHatEvent(
        timestamp: Duration.zero,
        which: 1,
        hat: 0,
        value: 0x02,
      );
      const down = TcodJoystickHatEvent(
        timestamp: Duration.zero,
        which: 1,
        hat: 0,
        value: 0x04,
      );

      expect(centered.x, 0);
      expect(centered.y, 0);
      expect(right.x, 1);
      expect(right.y, 0);
      expect(down.x, 0);
      expect(down.y, 1);
    });

    test('gamepad event values expose helpers and readable output', () {
      const first = TcodGamepadDeviceEvent(
        timestamp: Duration(microseconds: 85),
        timestampNs: 85000,
        which: 223,
        isAdded: false,
        isRemoved: false,
        isRemapped: true,
      );
      const second = TcodGamepadDeviceEvent(
        timestamp: Duration(microseconds: 85),
        timestampNs: 85000,
        which: 223,
        isAdded: false,
        isRemoved: false,
        isRemapped: true,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.gamepadId, 223);
      expect(first.controllerId, 223);
      expect(first.toString(), contains('TcodGamepadDeviceEvent'));
      expect(first.toString(), contains('which: 223'));
      expect(first.toString(), contains('isRemapped: true'));
    });
  });

  group('mapContextEventFromSdl', () {
    test('maps SDL quit events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
      event.ref.quit.typeAsInt = bindings.SDL_EventType.SDL_EVENT_QUIT.value;
      event.ref.quit.timestamp = 101234;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodQuitEvent(
          timestamp: Duration(microseconds: 101),
          timestampNs: 101234,
        ),
      );
    });

    test('maps supported SDL window events', () {
      for (final entry in _supportedWindowEventTypes.entries) {
        final event = pkg_ffi.calloc<bindings.SDL_Event>();
        addTearDown(() => pkg_ffi.calloc.free(event));
        event.ref.type = entry.key.value;
        event.ref.window.typeAsInt = entry.key.value;
        event.ref.window.timestamp = 1515000;
        event.ref.window.windowID = 77;
        event.ref.window.data1 = 12;
        event.ref.window.data2 = 34;

        final mapped = internal.mapContextEventFromSdl(event);

        expect(
          mapped,
          TcodWindowEvent(
            timestamp: const Duration(microseconds: 1515),
            timestampNs: 1515000,
            kind: entry.value,
            type: entry.key.value,
            windowId: 77,
            data1: 12,
            data2: 34,
          ),
          reason: entry.key.name,
        );
        expect((mapped! as TcodWindowEvent).kind, entry.value);
      }
    });

    test('maps SDL window moved and resized payload data', () {
      final moved = pkg_ffi.calloc<bindings.SDL_Event>();
      final resized = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(moved)
          ..free(resized);
      });
      moved.ref.type = bindings.SDL_EventType.SDL_EVENT_WINDOW_MOVED.value;
      moved.ref.window.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_WINDOW_MOVED.value;
      moved.ref.window.timestamp = 1616000;
      moved.ref.window.windowID = 88;
      moved.ref.window.data1 = 320;
      moved.ref.window.data2 = 240;
      resized.ref.type = bindings.SDL_EventType.SDL_EVENT_WINDOW_RESIZED.value;
      resized.ref.window.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_WINDOW_RESIZED.value;
      resized.ref.window.timestamp = 1717000;
      resized.ref.window.windowID = 99;
      resized.ref.window.data1 = 800;
      resized.ref.window.data2 = 600;

      final mappedMoved = internal.mapContextEventFromSdl(moved);
      final mappedResized = internal.mapContextEventFromSdl(resized);

      expect(
        mappedMoved,
        const TcodWindowEvent(
          timestamp: Duration(microseconds: 1616),
          timestampNs: 1616000,
          kind: TcodWindowEventType.moved,
          type: 517,
          windowId: 88,
          data1: 320,
          data2: 240,
        ),
      );
      expect((mappedMoved! as TcodWindowEvent).isMoved, isTrue);
      expect(
        mappedResized,
        const TcodWindowEvent(
          timestamp: Duration(microseconds: 1717),
          timestampNs: 1717000,
          kind: TcodWindowEventType.resized,
          type: 518,
          windowId: 99,
          data1: 800,
          data2: 600,
        ),
      );
      expect((mappedResized! as TcodWindowEvent).isResized, isTrue);
    });

    test('maps SDL key down events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
      event.ref.key.typeAsInt = bindings.SDL_EventType.SDL_EVENT_KEY_DOWN.value;
      event.ref.key.timestamp = 202000;
      event.ref.key.windowID = 81;
      event.ref.key.which = 82;
      event.ref.key.scancodeAsInt = bindings.SDL_Scancode.SDL_SCANCODE_A.value;
      event.ref.key.key = 97;
      event.ref.key.mod = 3;
      event.ref.key.raw = 30;
      event.ref.key.down = true;
      event.ref.key.repeat = true;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodKeyboardEvent(
          timestamp: Duration(microseconds: 202),
          timestampNs: 202000,
          windowId: 81,
          which: 82,
          isDown: true,
          isRepeat: true,
          keycode: 97,
          scancode: 4,
          modifiers: 3,
          raw: 30,
        ),
      );
    });

    test('maps SDL key up events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_KEY_UP.value;
      event.ref.key.typeAsInt = bindings.SDL_EventType.SDL_EVENT_KEY_UP.value;
      event.ref.key.timestamp = 203000;
      event.ref.key.windowID = 83;
      event.ref.key.which = 84;
      event.ref.key.scancodeAsInt =
          bindings.SDL_Scancode.SDL_SCANCODE_ESCAPE.value;
      event.ref.key.key = 27;
      event.ref.key.mod = 0;
      event.ref.key.raw = 1;
      event.ref.key.down = false;
      event.ref.key.repeat = false;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodKeyboardEvent(
          timestamp: Duration(microseconds: 203),
          timestampNs: 203000,
          windowId: 83,
          which: 84,
          isDown: false,
          isRepeat: false,
          keycode: 27,
          scancode: 41,
          modifiers: 0,
          raw: 1,
        ),
      );
    });

    test('maps SDL mouse motion events without rounding coordinates', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
      event.ref.motion.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_MOTION.value;
      event.ref.motion.timestamp = 303000;
      event.ref.motion.windowID = 85;
      event.ref.motion.which = 86;
      event.ref.motion.state = 7;
      event.ref.motion.x = 10.25;
      event.ref.motion.y = 20.5;
      event.ref.motion.xrel = 1.75;
      event.ref.motion.yrel = -2.5;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodMouseMotionEvent(
          timestamp: Duration(microseconds: 303),
          timestampNs: 303000,
          windowId: 85,
          which: 86,
          x: 10.25,
          y: 20.5,
          deltaX: 1.75,
          deltaY: -2.5,
          buttonMask: 7,
        ),
      );
    });

    test('maps SDL mouse button down events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.timestamp = 404000;
      event.ref.button.windowID = 87;
      event.ref.button.which = 88;
      event.ref.button.button = 1;
      event.ref.button.down = true;
      event.ref.button.clicks = 2;
      event.ref.button.x = 33.25;
      event.ref.button.y = 44.75;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodMouseButtonEvent(
          timestamp: Duration(microseconds: 404),
          timestampNs: 404000,
          windowId: 87,
          which: 88,
          isDown: true,
          button: 1,
          clicks: 2,
          x: 33.25,
          y: 44.75,
        ),
      );
    });

    test('maps SDL mouse button up events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_UP.value;
      event.ref.button.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_UP.value;
      event.ref.button.timestamp = 405000;
      event.ref.button.windowID = 89;
      event.ref.button.which = 90;
      event.ref.button.button = 3;
      event.ref.button.down = false;
      event.ref.button.clicks = 1;
      event.ref.button.x = 12.5;
      event.ref.button.y = 14.25;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodMouseButtonEvent(
          timestamp: Duration(microseconds: 405),
          timestampNs: 405000,
          windowId: 89,
          which: 90,
          isDown: false,
          button: 3,
          clicks: 1,
          x: 12.5,
          y: 14.25,
        ),
      );
    });

    test('maps SDL mouse wheel events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_WHEEL.value;
      event.ref.wheel.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_WHEEL.value;
      event.ref.wheel.timestamp = 505000;
      event.ref.wheel.windowID = 91;
      event.ref.wheel.which = 92;
      event.ref.wheel.x = 2.25;
      event.ref.wheel.y = -3.5;
      event.ref.wheel.mouse_x = 18.75;
      event.ref.wheel.mouse_y = 27.5;
      event.ref.wheel.integer_x = 2;
      event.ref.wheel.integer_y = -3;
      event.ref.wheel.directionAsInt =
          bindings.SDL_MouseWheelDirection.SDL_MOUSEWHEEL_FLIPPED.value;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodMouseWheelEvent(
          timestamp: Duration(microseconds: 505),
          timestampNs: 505000,
          windowId: 91,
          which: 92,
          deltaX: 2.25,
          deltaY: -3.5,
          mouseX: 18.75,
          mouseY: 27.5,
          integerDeltaX: 2,
          integerDeltaY: -3,
          isFlipped: true,
        ),
      );
    });

    test('maps SDL text input events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      final text = 'hé'.toNativeUtf8(allocator: pkg_ffi.calloc);
      addTearDown(() {
        pkg_ffi.calloc
          ..free(event)
          ..free(text);
      });
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
      event.ref.text.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
      event.ref.text.timestamp = 606000;
      event.ref.text.windowID = 93;
      event.ref.text.text = text.cast();

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodTextInputEvent(
          timestamp: Duration(microseconds: 606),
          timestampNs: 606000,
          windowId: 93,
          text: 'hé',
        ),
      );
    });

    test('maps null SDL text input pointers as empty text', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
      event.ref.text.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_TEXT_INPUT.value;
      event.ref.text.timestamp = 607000;
      event.ref.text.windowID = 94;
      event.ref.text.text = ffi.nullptr;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodTextInputEvent(
          timestamp: Duration(microseconds: 607),
          timestampNs: 607000,
          windowId: 94,
          text: '',
        ),
      );
    });

    test('maps SDL joystick axis motion events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_AXIS_MOTION.value;
      event.ref.jaxis.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_AXIS_MOTION.value;
      event.ref.jaxis.timestamp = 701000;
      event.ref.jaxis.which = 31;
      event.ref.jaxis.axis = 2;
      event.ref.jaxis.value = -12345;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodJoystickAxisEvent(
          timestamp: Duration(microseconds: 701),
          timestampNs: 701000,
          which: 31,
          axis: 2,
          value: -12345,
        ),
      );
    });

    test('maps SDL joystick ball motion events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BALL_MOTION.value;
      event.ref.jball.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BALL_MOTION.value;
      event.ref.jball.timestamp = 702000;
      event.ref.jball.which = 32;
      event.ref.jball.ball = 3;
      event.ref.jball.xrel = 4;
      event.ref.jball.yrel = -5;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodJoystickBallEvent(
          timestamp: Duration(microseconds: 702),
          timestampNs: 702000,
          which: 32,
          ball: 3,
          deltaX: 4,
          deltaY: -5,
        ),
      );
    });

    test('maps SDL joystick hat motion events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_HAT_MOTION.value;
      event.ref.jhat.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_HAT_MOTION.value;
      event.ref.jhat.timestamp = 703000;
      event.ref.jhat.which = 33;
      event.ref.jhat.hat = 1;
      event.ref.jhat.value = 0x06;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodJoystickHatEvent(
          timestamp: Duration(microseconds: 703),
          timestampNs: 703000,
          which: 33,
          hat: 1,
          value: 0x06,
        ),
      );
      final hat = mapped! as TcodJoystickHatEvent;
      expect(hat.x, 1);
      expect(hat.y, 1);
    });

    test('maps SDL joystick button down and up events', () {
      final down = pkg_ffi.calloc<bindings.SDL_Event>();
      final up = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(down)
          ..free(up);
      });
      down.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_DOWN.value;
      down.ref.jbutton.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_DOWN.value;
      down.ref.jbutton.timestamp = 704000;
      down.ref.jbutton.which = 34;
      down.ref.jbutton.button = 6;
      down.ref.jbutton.down = true;
      up.ref.type = bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_UP.value;
      up.ref.jbutton.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BUTTON_UP.value;
      up.ref.jbutton.timestamp = 705000;
      up.ref.jbutton.which = 35;
      up.ref.jbutton.button = 7;
      up.ref.jbutton.down = false;

      final mappedDown = internal.mapContextEventFromSdl(down);
      final mappedUp = internal.mapContextEventFromSdl(up);

      expect(
        mappedDown,
        const TcodJoystickButtonEvent(
          timestamp: Duration(microseconds: 704),
          timestampNs: 704000,
          which: 34,
          button: 6,
          isDown: true,
        ),
      );
      expect(
        mappedUp,
        const TcodJoystickButtonEvent(
          timestamp: Duration(microseconds: 705),
          timestampNs: 705000,
          which: 35,
          button: 7,
          isDown: false,
        ),
      );
    });

    test('maps SDL joystick device added and removed events', () {
      final added = pkg_ffi.calloc<bindings.SDL_Event>();
      final removed = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(added)
          ..free(removed);
      });
      added.ref.type = bindings.SDL_EventType.SDL_EVENT_JOYSTICK_ADDED.value;
      added.ref.jdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_ADDED.value;
      added.ref.jdevice.timestamp = 706000;
      added.ref.jdevice.which = 36;
      removed.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_REMOVED.value;
      removed.ref.jdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_REMOVED.value;
      removed.ref.jdevice.timestamp = 707000;
      removed.ref.jdevice.which = 37;

      final mappedAdded = internal.mapContextEventFromSdl(added);
      final mappedRemoved = internal.mapContextEventFromSdl(removed);

      expect(
        mappedAdded,
        const TcodJoystickDeviceEvent(
          timestamp: Duration(microseconds: 706),
          timestampNs: 706000,
          which: 36,
          isAdded: true,
        ),
      );
      expect(
        mappedRemoved,
        const TcodJoystickDeviceEvent(
          timestamp: Duration(microseconds: 707),
          timestampNs: 707000,
          which: 37,
          isAdded: false,
        ),
      );
    });

    test('returns null for unsupported SDL joystick status events', () {
      final battery = pkg_ffi.calloc<bindings.SDL_Event>();
      final updateComplete = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(battery)
          ..free(updateComplete);
      });
      battery.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BATTERY_UPDATED.value;
      battery.ref.jbattery.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_BATTERY_UPDATED.value;
      battery.ref.jbattery.timestamp = 708000;
      updateComplete.ref.type =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_UPDATE_COMPLETE.value;
      updateComplete.ref.jdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_JOYSTICK_UPDATE_COMPLETE.value;
      updateComplete.ref.jdevice.timestamp = 709000;

      expect(internal.mapContextEventFromSdl(battery), isNull);
      expect(internal.mapContextEventFromSdl(updateComplete), isNull);
    });

    test('maps SDL gamepad axis motion events', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_AXIS_MOTION.value;
      event.ref.gaxis.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_AXIS_MOTION.value;
      event.ref.gaxis.timestamp = 801000;
      event.ref.gaxis.which = 41;
      event.ref.gaxis.axis = 4;
      event.ref.gaxis.value = -23456;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(
        mapped,
        const TcodGamepadAxisEvent(
          timestamp: Duration(microseconds: 801),
          timestampNs: 801000,
          which: 41,
          axis: 4,
          value: -23456,
        ),
      );
    });

    test('maps SDL gamepad button down and up events', () {
      final down = pkg_ffi.calloc<bindings.SDL_Event>();
      final up = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(down)
          ..free(up);
      });
      down.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_DOWN.value;
      down.ref.gbutton.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_DOWN.value;
      down.ref.gbutton.timestamp = 802000;
      down.ref.gbutton.which = 42;
      down.ref.gbutton.button = 8;
      down.ref.gbutton.down = true;
      up.ref.type = bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_UP.value;
      up.ref.gbutton.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_BUTTON_UP.value;
      up.ref.gbutton.timestamp = 803000;
      up.ref.gbutton.which = 43;
      up.ref.gbutton.button = 9;
      up.ref.gbutton.down = false;

      final mappedDown = internal.mapContextEventFromSdl(down);
      final mappedUp = internal.mapContextEventFromSdl(up);

      expect(
        mappedDown,
        const TcodGamepadButtonEvent(
          timestamp: Duration(microseconds: 802),
          timestampNs: 802000,
          which: 42,
          button: 8,
          isDown: true,
        ),
      );
      expect(
        mappedUp,
        const TcodGamepadButtonEvent(
          timestamp: Duration(microseconds: 803),
          timestampNs: 803000,
          which: 43,
          button: 9,
          isDown: false,
        ),
      );
    });

    test('maps SDL gamepad device added, removed, and remapped events', () {
      final added = pkg_ffi.calloc<bindings.SDL_Event>();
      final removed = pkg_ffi.calloc<bindings.SDL_Event>();
      final remapped = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(added)
          ..free(removed)
          ..free(remapped);
      });
      added.ref.type = bindings.SDL_EventType.SDL_EVENT_GAMEPAD_ADDED.value;
      added.ref.gdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_ADDED.value;
      added.ref.gdevice.timestamp = 804000;
      added.ref.gdevice.which = 44;
      removed.ref.type = bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMOVED.value;
      removed.ref.gdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMOVED.value;
      removed.ref.gdevice.timestamp = 805000;
      removed.ref.gdevice.which = 45;
      remapped.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMAPPED.value;
      remapped.ref.gdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_REMAPPED.value;
      remapped.ref.gdevice.timestamp = 806000;
      remapped.ref.gdevice.which = 46;

      final mappedAdded = internal.mapContextEventFromSdl(added);
      final mappedRemoved = internal.mapContextEventFromSdl(removed);
      final mappedRemapped = internal.mapContextEventFromSdl(remapped);

      expect(
        mappedAdded,
        const TcodGamepadDeviceEvent(
          timestamp: Duration(microseconds: 804),
          timestampNs: 804000,
          which: 44,
          isAdded: true,
          isRemoved: false,
          isRemapped: false,
        ),
      );
      expect(
        mappedRemoved,
        const TcodGamepadDeviceEvent(
          timestamp: Duration(microseconds: 805),
          timestampNs: 805000,
          which: 45,
          isAdded: false,
          isRemoved: true,
          isRemapped: false,
        ),
      );
      expect(
        mappedRemapped,
        const TcodGamepadDeviceEvent(
          timestamp: Duration(microseconds: 806),
          timestampNs: 806000,
          which: 46,
          isAdded: false,
          isRemoved: false,
          isRemapped: true,
        ),
      );
    });

    test('returns null for unsupported SDL gamepad detail events', () {
      final touchpadDown = pkg_ffi.calloc<bindings.SDL_Event>();
      final touchpadMotion = pkg_ffi.calloc<bindings.SDL_Event>();
      final touchpadUp = pkg_ffi.calloc<bindings.SDL_Event>();
      final sensor = pkg_ffi.calloc<bindings.SDL_Event>();
      final updateComplete = pkg_ffi.calloc<bindings.SDL_Event>();
      final steamHandle = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() {
        pkg_ffi.calloc
          ..free(touchpadDown)
          ..free(touchpadMotion)
          ..free(touchpadUp)
          ..free(sensor)
          ..free(updateComplete)
          ..free(steamHandle);
      });
      touchpadDown.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_DOWN.value;
      touchpadDown.ref.gtouchpad.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_DOWN.value;
      touchpadMotion.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_MOTION.value;
      touchpadMotion.ref.gtouchpad.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_MOTION.value;
      touchpadUp.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_UP.value;
      touchpadUp.ref.gtouchpad.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_TOUCHPAD_UP.value;
      sensor.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_SENSOR_UPDATE.value;
      sensor.ref.gsensor.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_SENSOR_UPDATE.value;
      updateComplete.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_UPDATE_COMPLETE.value;
      updateComplete.ref.gdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_UPDATE_COMPLETE.value;
      steamHandle.ref.type =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_STEAM_HANDLE_UPDATED.value;
      steamHandle.ref.gdevice.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_GAMEPAD_STEAM_HANDLE_UPDATED.value;

      expect(internal.mapContextEventFromSdl(touchpadDown), isNull);
      expect(internal.mapContextEventFromSdl(touchpadMotion), isNull);
      expect(internal.mapContextEventFromSdl(touchpadUp), isNull);
      expect(internal.mapContextEventFromSdl(sensor), isNull);
      expect(internal.mapContextEventFromSdl(updateComplete), isNull);
      expect(internal.mapContextEventFromSdl(steamHandle), isNull);
    });

    test('returns null for unsupported SDL event types', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type = bindings.SDL_EventType.SDL_EVENT_TEXT_EDITING.value;
      event.ref.edit.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_TEXT_EDITING.value;
      event.ref.edit.timestamp = 606000;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(mapped, isNull);
    });

    test('returns null for unsupported SDL window event types', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      event.ref.type =
          bindings.SDL_EventType.SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED.value;
      event.ref.window.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED.value;
      event.ref.window.timestamp = 707;

      final mapped = internal.mapContextEventFromSdl(event);

      expect(mapped, isNull);
    });

    test('rejects a null SDL_Event pointer', () {
      expect(
        () => internal.mapContextEventFromSdl(ffi.nullptr),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

final Map<bindings.SDL_EventType, TcodWindowEventType>
_supportedWindowEventTypes = {
  bindings.SDL_EventType.SDL_EVENT_WINDOW_SHOWN: TcodWindowEventType.shown,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_HIDDEN: TcodWindowEventType.hidden,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_EXPOSED: TcodWindowEventType.exposed,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_MOVED: TcodWindowEventType.moved,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_RESIZED: TcodWindowEventType.resized,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_MINIMIZED:
      TcodWindowEventType.minimized,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_MAXIMIZED:
      TcodWindowEventType.maximized,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_RESTORED:
      TcodWindowEventType.restored,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_MOUSE_ENTER:
      TcodWindowEventType.mouseEnter,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_MOUSE_LEAVE:
      TcodWindowEventType.mouseLeave,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_FOCUS_GAINED:
      TcodWindowEventType.focusGained,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_FOCUS_LOST:
      TcodWindowEventType.focusLost,
  bindings.SDL_EventType.SDL_EVENT_WINDOW_CLOSE_REQUESTED:
      TcodWindowEventType.closeRequested,
};
