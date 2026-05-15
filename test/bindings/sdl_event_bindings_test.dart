import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

void main() {
  group('P6 SDL event bindings', () {
    test('SDL_Event is a usable union with addressable payload fields', () {
      expect(ffi.sizeOf<bindings.SDL_Event>(), greaterThan(0));

      final event = pkg_ffi.calloc<bindings.SDL_Event>();
      addTearDown(() => pkg_ffi.calloc.free(event));

      event.ref.type = bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.typeAsInt =
          bindings.SDL_EventType.SDL_EVENT_MOUSE_BUTTON_DOWN.value;
      event.ref.button.windowID = 7;
      event.ref.button.which = 9;
      event.ref.button.button = 1;
      event.ref.button.down = 1;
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
      expect(event.ref.button.down, 1);
      expect(event.ref.button.clicks, 2);
      expect(event.ref.button.x, closeTo(13.5, 0.0001));
      expect(event.ref.button.y, closeTo(21.25, 0.0001));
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
      expect(generatedBindings, isNot(contains('SDL_PeepEvents')));
      expect(generatedBindings, isNot(contains('SDL_PushEvent')));
      expect(generatedBindings, isNot(contains('SDL_RegisterEvents')));
      expect(generatedBindings, isNot(contains('SDL_AddEventWatch')));
      expect(generatedBindings, isNot(contains('SDL_RemoveEventWatch')));
      expect(
        generatedBindings,
        contains('final class SDL_WindowEvent extends ffi.Struct'),
      );
    });
  });
}
