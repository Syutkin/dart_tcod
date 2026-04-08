import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ConsoleNewNative =
    ffi.Pointer<bindings.TCOD_Console> Function(ffi.Int, ffi.Int);
typedef _ConsoleDeleteNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _ConsoleClearNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_Console>);
typedef _ConsoleSetCharNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
    );
typedef _ConsoleSetCharForegroundNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
    );
typedef _ConsoleSetCharBackgroundNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
      ffi.UnsignedInt,
    );
typedef _ConsolePutCharExNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_Console>,
      ffi.Int,
      ffi.Int,
      ffi.Int,
      bindings.TCOD_color_t,
      bindings.TCOD_color_t,
    );

void main() {
  group('P5-03 console symbol inventory', () {
    test(
      'only the minimal console symbols are needed for create and mutation',
      () {
        final lookedUpSymbols = <String>[];
        final excludedSymbols = <String>[
          'TCOD_console_get_width',
          'TCOD_console_get_height',
          'TCOD_console_set_default_foreground',
          'TCOD_console_set_default_background',
          'TCOD_console_put_char',
          'TCOD_console_get_char',
          'TCOD_console_get_char_foreground',
          'TCOD_console_get_char_background',
          'TCOD_console_get_default_foreground',
          'TCOD_console_get_default_background',
          'TCOD_console_set_background_flag',
          'TCOD_console_get_background_flag',
          'TCOD_console_set_alignment',
          'TCOD_console_get_alignment',
          'TCOD_console_blit',
          'TCOD_console_blit_key_color',
          'TCOD_console_rect',
          'TCOD_console_hline',
          'TCOD_console_vline',
          'TCOD_console_set_default_background_wrapper',
          'TCOD_console_set_default_foreground_wrapper',
          'TCOD_console_set_char_background_wrapper',
          'TCOD_console_set_char_foreground_wrapper',
          'TCOD_console_put_char_ex_wrapper',
        ];
        final bindingsLibrary = bindings.TcodBindings.fromLookup(
          <T extends ffi.NativeType>(String symbolName) {
            lookedUpSymbols.add(symbolName);

            return switch (symbolName) {
              'TCOD_console_new' => ffi.Pointer.fromFunction<_ConsoleNewNative>(
                _fakeConsoleNew,
              ).cast<T>(),
              'TCOD_console_delete' =>
                ffi.Pointer.fromFunction<_ConsoleDeleteNative>(
                  _fakeConsoleDelete,
                ).cast<T>(),
              'TCOD_console_clear' =>
                ffi.Pointer.fromFunction<_ConsoleClearNative>(
                  _fakeConsoleClear,
                ).cast<T>(),
              'TCOD_console_set_char' =>
                ffi.Pointer.fromFunction<_ConsoleSetCharNative>(
                  _fakeConsoleSetChar,
                ).cast<T>(),
              'TCOD_console_set_char_foreground' =>
                ffi.Pointer.fromFunction<_ConsoleSetCharForegroundNative>(
                  _fakeConsoleSetCharForeground,
                ).cast<T>(),
              'TCOD_console_set_char_background' =>
                ffi.Pointer.fromFunction<_ConsoleSetCharBackgroundNative>(
                  _fakeConsoleSetCharBackground,
                ).cast<T>(),
              'TCOD_console_put_char_ex' =>
                ffi.Pointer.fromFunction<_ConsolePutCharExNative>(
                  _fakeConsolePutCharEx,
                ).cast<T>(),
              _ => throw UnsupportedError(
                'Unexpected symbol lookup: $symbolName',
              ),
            };
          },
        );

        final console = bindingsLibrary.TCOD_console_new(80, 25);
        final foreground = _color(255, 240, 200);
        final background = _color(10, 20, 30);

        bindingsLibrary.TCOD_console_clear(console);
        bindingsLibrary.TCOD_console_set_char(console, 1, 2, 64);
        bindingsLibrary.TCOD_console_set_char_foreground(
          console,
          1,
          2,
          foreground,
        );
        bindingsLibrary.TCOD_console_set_char_background(
          console,
          1,
          2,
          background,
          bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_SET,
        );
        bindingsLibrary.TCOD_console_put_char_ex(
          console,
          3,
          4,
          35,
          foreground,
          background,
        );
        bindingsLibrary.TCOD_console_delete(console);

        expect(console.address, 0x303);
        expect(
          lookedUpSymbols,
          equals(<String>[
            'TCOD_console_new',
            'TCOD_console_clear',
            'TCOD_console_set_char',
            'TCOD_console_set_char_foreground',
            'TCOD_console_set_char_background',
            'TCOD_console_put_char_ex',
            'TCOD_console_delete',
          ]),
        );
        expect(lookedUpSymbols.where(excludedSymbols.contains), isEmpty);
      },
    );
  });
}

ffi.Pointer<bindings.TCOD_Console> _fakeConsoleNew(int width, int height) {
  return ffi.Pointer<bindings.TCOD_Console>.fromAddress(0x303);
}

void _fakeConsoleDelete(ffi.Pointer<bindings.TCOD_Console> console) {}

void _fakeConsoleClear(ffi.Pointer<bindings.TCOD_Console> console) {}

void _fakeConsoleSetChar(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int codePoint,
) {}

void _fakeConsoleSetCharForeground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  bindings.TCOD_color_t color,
) {}

void _fakeConsoleSetCharBackground(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  bindings.TCOD_color_t color,
  int flag,
) {}

void _fakeConsolePutCharEx(
  ffi.Pointer<bindings.TCOD_Console> console,
  int x,
  int y,
  int codePoint,
  bindings.TCOD_color_t foreground,
  bindings.TCOD_color_t background,
) {}

bindings.TCOD_color_t _color(int r, int g, int b) {
  final color = pkg_ffi.calloc<bindings.TCOD_ColorRGB>();
  try {
    color.ref
      ..r = r
      ..g = g
      ..b = b;
    return color.ref;
  } finally {
    pkg_ffi.calloc.free(color);
  }
}
