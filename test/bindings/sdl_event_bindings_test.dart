import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('P6 SDL event bindings', () {
    test('SDL_Event is a usable union with addressable payload fields', () {
      // SDL_events.h reserves 128 bytes for the union on every target.
      expect(ffi.sizeOf<bindings.SDL_Event>(), 128);

      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));

      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.windowID = 7;
      event.ref.button.which = 9;
      event.ref.button.button = 1;
      event.ref.button.down = true;
      event.ref.button.clicks = 2;
      event.ref.button.x = 13.5;
      event.ref.button.y = 21.25;

      expect(
        event.ref.type,
        bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value,
      );
      expect(
        event.ref.button.type,
        bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN,
      );
      expect(event.ref.button.windowID, 7);
      expect(event.ref.button.which, 9);
      expect(event.ref.button.button, 1);
      expect(event.ref.button.down, isTrue);
      expect(event.ref.button.clicks, 2);
      expect(event.ref.button.x, closeTo(13.5, 0.0001));
      expect(event.ref.button.y, closeTo(21.25, 0.0001));
    });

    test('SDL event Boolean fields match offsets in SDL_events.h', () {
      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));
      final bytes = event.cast<ffi.Uint8>().asTypedList(
        ffi.sizeOf<bindings.SDL_Event>(),
      );

      // Offsets verified with offsetof on the SDL 3.4.22 headers.
      event.ref.button.down = true;
      event.ref.button.clicks = 2;
      expect(bytes.sublist(25, 27), [1, 2]);

      event.ref.key.down = true;
      event.ref.key.repeat = false;
      expect(bytes.sublist(36, 38), [1, 0]);
      event.ref.key.down = false;
      event.ref.key.repeat = true;
      expect(bytes.sublist(36, 38), [0, 1]);
    });

    test('generated bindings keep the Phase 6 SDL input surface narrow', () {
      final generatedBindings = File(
        'lib/src/bindings/tcod.g.dart',
      ).readAsStringSync();

      expect(
        generatedBindings,
        contains('final class SDL_Event extends ffi.Union'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_CommonEvent extends ffi.Struct'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_KeyboardEvent extends ffi.Struct'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_MouseMotionEvent extends ffi.Struct'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_MouseButtonEvent extends ffi.Struct'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_MouseWheelEvent extends ffi.Struct'),
      );
      expect(
        generatedBindings,
        contains('final class SDL_QuitEvent extends ffi.Struct'),
      );
      expect(generatedBindings, contains("late final _SDL_PollEventPtr ="));
      expect(generatedBindings, contains("late final _SDL_WaitEventPtr ="));
      expect(
        generatedBindings,
        contains("late final _SDL_WaitEventTimeoutPtr ="),
      );
      expect(generatedBindings, contains("late final _SDL_PumpEventsPtr ="));
      expect(
        generatedBindings,
        contains("late final _SDL_GetKeyboardStatePtr ="),
      );
      expect(generatedBindings, contains("late final _SDL_GetModStatePtr ="));
      expect(generatedBindings, contains("late final _SDL_GetMouseStatePtr ="));
      expect(generatedBindings, contains("late final _SDL_GetTicksNSPtr ="));
      for (final symbol in const [
        'SDL_PeepEvents',
        'SDL_PushEvent',
        'SDL_RegisterEvents',
        'SDL_AddEventWatch',
        'SDL_RemoveEventWatch',
      ]) {
        expect(
          generatedBindings,
          isNot(contains('late final _${symbol}Ptr =')),
        );
      }
      expect(
        generatedBindings,
        contains('final class SDL_WindowEvent extends ffi.Struct'),
      );
    });
  });
}
