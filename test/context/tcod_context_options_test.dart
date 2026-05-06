import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('TcodContextOptions', () {
    test('supports construction with safe defaults', () {
      final options = TcodContextOptions(columns: 80, rows: 25);

      expect(options.columns, 80);
      expect(options.rows, 25);
      expect(options.windowTitle, 'dart_tcod');
      expect(options.vsync, isTrue);
      expect(options.renderer, TcodRendererType.sdl);
      expect(options.windowPosition, isNull);
      expect(options.pixelSize, isNull);
      expect(options.resizable, isFalse);
      expect(options.fullscreen, isFalse);
    });

    test('rejects non-positive columns', () {
      expect(
        () => TcodContextOptions(columns: 0, rows: 25),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'columns')
              .having((error) => error.invalidValue, 'value', 0),
        ),
      );
      expect(
        () => TcodContextOptions(columns: -1, rows: 25),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'columns')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );
    });

    test('rejects non-positive rows', () {
      expect(
        () => TcodContextOptions(columns: 80, rows: 0),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'rows')
              .having((error) => error.invalidValue, 'value', 0),
        ),
      );
      expect(
        () => TcodContextOptions(columns: 80, rows: -1),
        throwsA(
          isA<RangeError>()
              .having((error) => error.name, 'name', 'rows')
              .having((error) => error.invalidValue, 'value', -1),
        ),
      );
    });

    test('stores explicit custom values', () {
      final options = TcodContextOptions(
        columns: 100,
        rows: 40,
        windowTitle: 'Phase 5',
        vsync: false,
        renderer: TcodRendererType.glsl,
        windowPosition: (x: 11, y: 22),
        pixelSize: (width: 800, height: 600),
        resizable: true,
        fullscreen: true,
      );

      expect(options.columns, 100);
      expect(options.rows, 40);
      expect(options.windowTitle, 'Phase 5');
      expect(options.vsync, isFalse);
      expect(options.renderer, TcodRendererType.glsl);
      expect(options.windowPosition, (x: 11, y: 22));
      expect(options.pixelSize, (width: 800, height: 600));
      expect(options.resizable, isTrue);
      expect(options.fullscreen, isTrue);
    });

    test('implements value equality and hashCode', () {
      final first = TcodContextOptions(
        columns: 80,
        rows: 25,
        windowTitle: 'Equal',
        renderer: TcodRendererType.sdl,
        windowPosition: (x: 1, y: 2),
        pixelSize: (width: 640, height: 480),
        resizable: true,
        fullscreen: true,
      );
      final second = TcodContextOptions(
        columns: 80,
        rows: 25,
        windowTitle: 'Equal',
        renderer: TcodRendererType.sdl,
        windowPosition: (x: 1, y: 2),
        pixelSize: (width: 640, height: 480),
        resizable: true,
        fullscreen: true,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('copyWith updates fields and can clear nullable records', () {
      final base = TcodContextOptions(
        columns: 80,
        rows: 25,
        windowTitle: 'Base',
        windowPosition: (x: 10, y: 20),
        pixelSize: (width: 640, height: 480),
      );

      final updated = base.copyWith(
        columns: 120,
        rows: 50,
        windowTitle: 'Updated',
        vsync: false,
        renderer: TcodRendererType.xterm,
        windowPosition: (x: 30, y: 40),
        pixelSize: (width: 1280, height: 720),
        resizable: true,
        fullscreen: true,
      );

      expect(updated.columns, 120);
      expect(updated.rows, 50);
      expect(updated.windowTitle, 'Updated');
      expect(updated.vsync, isFalse);
      expect(updated.renderer, TcodRendererType.xterm);
      expect(updated.windowPosition, (x: 30, y: 40));
      expect(updated.pixelSize, (width: 1280, height: 720));
      expect(updated.resizable, isTrue);
      expect(updated.fullscreen, isTrue);

      final cleared = updated.copyWith(
        windowPosition: null,
        pixelSize: null,
        resizable: false,
        fullscreen: false,
      );

      expect(cleared.windowPosition, isNull);
      expect(cleared.pixelSize, isNull);
      expect(cleared.resizable, isFalse);
      expect(cleared.fullscreen, isFalse);
    });

    test('is available from the public package entrypoint', () {
      final options = TcodContextOptions(columns: 90, rows: 30);

      expect(options, isA<TcodContextOptions>());
      expect(
        TcodRendererType.values,
        equals(<TcodRendererType>[
          TcodRendererType.glsl,
          TcodRendererType.sdl,
          TcodRendererType.xterm,
        ]),
      );
    });
  });
}
