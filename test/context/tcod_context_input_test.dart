import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:test/test.dart';

void main() {
  group('Tcod input exports', () {
    test('input helpers are available from the public package entrypoint', () {
      expect(TcodKeyModifier.shift, isA<int>());
      expect(TcodMouseButton.left, isA<TcodMouseButton>());
      expect(TcodScancode.left, isA<TcodScancode>());
    });
  });

  group('TcodKeyModifier', () {
    test('constants match the current SDL modifier bitmasks', () {
      expect(TcodKeyModifier.none, 0x0000);
      expect(TcodKeyModifier.leftShift, 0x0001);
      expect(TcodKeyModifier.rightShift, 0x0002);
      expect(TcodKeyModifier.level5, 0x0004);
      expect(TcodKeyModifier.leftCtrl, 0x0040);
      expect(TcodKeyModifier.rightCtrl, 0x0080);
      expect(TcodKeyModifier.leftAlt, 0x0100);
      expect(TcodKeyModifier.rightAlt, 0x0200);
      expect(TcodKeyModifier.leftGui, 0x0400);
      expect(TcodKeyModifier.rightGui, 0x0800);
      expect(TcodKeyModifier.numLock, 0x1000);
      expect(TcodKeyModifier.capsLock, 0x2000);
      expect(TcodKeyModifier.mode, 0x4000);
      expect(TcodKeyModifier.scrollLock, 0x8000);
      expect(
        TcodKeyModifier.shift,
        TcodKeyModifier.leftShift | TcodKeyModifier.rightShift,
      );
      expect(
        TcodKeyModifier.ctrl,
        TcodKeyModifier.leftCtrl | TcodKeyModifier.rightCtrl,
      );
      expect(
        TcodKeyModifier.alt,
        TcodKeyModifier.leftAlt | TcodKeyModifier.rightAlt,
      );
      expect(
        TcodKeyModifier.gui,
        TcodKeyModifier.leftGui | TcodKeyModifier.rightGui,
      );
    });
  });

  group('TcodMouseButton', () {
    test('values and masks match the current SDL button contract', () {
      expect(TcodMouseButton.left.value, 1);
      expect(TcodMouseButton.left.mask, 1 << 0);
      expect(TcodMouseButton.middle.value, 2);
      expect(TcodMouseButton.middle.mask, 1 << 1);
      expect(TcodMouseButton.right.value, 3);
      expect(TcodMouseButton.right.mask, 1 << 2);
      expect(TcodMouseButton.x1.value, 4);
      expect(TcodMouseButton.x1.mask, 1 << 3);
      expect(TcodMouseButton.x2.value, 5);
      expect(TcodMouseButton.x2.mask, 1 << 4);
      expect(TcodMouseButton.fromValue(1), TcodMouseButton.left);
      expect(TcodMouseButton.fromValue(5), TcodMouseButton.x2);
      expect(TcodMouseButton.fromValue(0), isNull);
    });
  });

  group('TcodScancode', () {
    test('mirrors the generated SDL scancode surface', () {
      expect(TcodScancode.values.length, bindings.SDL_Scancode.values.length);
      expect(TcodScancode.a.value, bindings.SDL_Scancode.SDL_SCANCODE_A.value);
      expect(
        TcodScancode.escape.value,
        bindings.SDL_Scancode.SDL_SCANCODE_ESCAPE.value,
      );
      expect(
        TcodScancode.returnKey.value,
        bindings.SDL_Scancode.SDL_SCANCODE_RETURN.value,
      );
      expect(
        TcodScancode.space.value,
        bindings.SDL_Scancode.SDL_SCANCODE_SPACE.value,
      );
      expect(
        TcodScancode.left.value,
        bindings.SDL_Scancode.SDL_SCANCODE_LEFT.value,
      );
      expect(
        TcodScancode.up.value,
        bindings.SDL_Scancode.SDL_SCANCODE_UP.value,
      );
      expect(
        TcodScancode.keypad1.value,
        bindings.SDL_Scancode.SDL_SCANCODE_KP_1.value,
      );
      expect(
        TcodScancode.keypadEnter.value,
        bindings.SDL_Scancode.SDL_SCANCODE_KP_ENTER.value,
      );
      expect(
        TcodScancode.acBack.value,
        bindings.SDL_Scancode.SDL_SCANCODE_AC_BACK.value,
      );
      expect(
        TcodScancode.count.value,
        bindings.SDL_Scancode.SDL_SCANCODE_COUNT.value,
      );
      expect(
        TcodScancode.fromValue(bindings.SDL_Scancode.SDL_SCANCODE_LEFT.value),
        TcodScancode.left,
      );
      expect(TcodScancode.fromValue(-1), isNull);
      expect(TcodScancode.fromValue(999999), isNull);
    });
  });

  group('Event input helpers', () {
    test('keyboard helpers expose modifier and scancode lookups', () {
      const event = TcodKeyboardEvent(
        timestamp: Duration(microseconds: 1),
        isDown: true,
        isRepeat: false,
        keycode: 0,
        scancode: 80,
        modifiers: TcodKeyModifier.leftShift | TcodKeyModifier.rightCtrl,
        raw: 0,
      );

      expect(event.hasModifier(TcodKeyModifier.leftShift), isTrue);
      expect(event.hasModifier(TcodKeyModifier.shift), isTrue);
      expect(event.hasModifier(TcodKeyModifier.ctrl), isTrue);
      expect(event.hasShift, isTrue);
      expect(event.hasCtrl, isTrue);
      expect(event.hasAlt, isFalse);
      expect(event.hasGui, isFalse);
      expect(event.scancodeValue, TcodScancode.left);
    });

    test('keyboard convenience getters detect grouped modifiers', () {
      const event = TcodKeyboardEvent(
        timestamp: Duration(microseconds: 2),
        isDown: true,
        isRepeat: false,
        keycode: 0,
        scancode: 82,
        modifiers:
            TcodKeyModifier.leftShift |
            TcodKeyModifier.rightShift |
            TcodKeyModifier.leftCtrl |
            TcodKeyModifier.leftAlt |
            TcodKeyModifier.rightGui,
        raw: 0,
      );

      expect(event.hasShift, isTrue);
      expect(event.hasCtrl, isTrue);
      expect(event.hasAlt, isTrue);
      expect(event.hasGui, isTrue);
      expect(event.scancodeValue, TcodScancode.up);
    });

    test('unknown keyboard scancodes return null', () {
      const event = TcodKeyboardEvent(
        timestamp: Duration.zero,
        isDown: false,
        isRepeat: false,
        keycode: 0,
        scancode: -1,
        modifiers: 0,
        raw: 0,
      );

      expect(event.scancodeValue, isNull);
    });

    test('mouse button events expose typed button lookups', () {
      const event = TcodMouseButtonEvent(
        timestamp: Duration.zero,
        isDown: true,
        button: 4,
        clicks: 1,
        x: 3,
        y: 4,
      );

      expect(event.buttonValue, TcodMouseButton.x1);
    });

    test('unknown mouse button values return null', () {
      const event = TcodMouseButtonEvent(
        timestamp: Duration.zero,
        isDown: false,
        button: 99,
        clicks: 0,
        x: 0,
        y: 0,
      );

      expect(event.buttonValue, isNull);
    });

    test('mouse motion helpers expose pressed button masks', () {
      const event = TcodMouseMotionEvent(
        timestamp: Duration.zero,
        x: 1,
        y: 2,
        deltaX: 0.5,
        deltaY: -0.5,
        buttonMask: (1 << 0) | (1 << 2),
      );

      expect(event.hasButton(TcodMouseButton.left), isTrue);
      expect(event.hasButton(TcodMouseButton.middle), isFalse);
      expect(event.hasButton(TcodMouseButton.right), isTrue);
      expect(event.isLeftButtonDown, isTrue);
      expect(event.isMiddleButtonDown, isFalse);
      expect(event.isRightButtonDown, isTrue);
    });
  });
}
