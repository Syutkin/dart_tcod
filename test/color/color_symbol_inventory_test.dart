import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:ffi/ffi.dart' as pkg_ffi;
import 'package:test/test.dart';

typedef _ColorHsvNative =
    bindings.TCOD_color_t Function(ffi.Float, ffi.Float, ffi.Float);
typedef _ColorBinaryNative =
    bindings.TCOD_color_t Function(
      bindings.TCOD_color_t,
      bindings.TCOD_color_t,
    );
typedef _ColorScalarNative =
    bindings.TCOD_color_t Function(bindings.TCOD_color_t, ffi.Float);
typedef _ColorLerpNative =
    bindings.TCOD_color_t Function(
      bindings.TCOD_color_t,
      bindings.TCOD_color_t,
      ffi.Float,
    );
typedef _ColorGetHsvNative =
    ffi.Void Function(
      bindings.TCOD_color_t,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
      ffi.Pointer<ffi.Float>,
    );
typedef _ColorGetComponentNative = ffi.Float Function(bindings.TCOD_color_t);
typedef _ColorSetHsvNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Float,
      ffi.Float,
      ffi.Float,
    );
typedef _ColorSetComponentNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_color_t>, ffi.Float);
typedef _ColorScaleHsvNative =
    ffi.Void Function(ffi.Pointer<bindings.TCOD_color_t>, ffi.Float, ffi.Float);
typedef _ColorAlphaBlendNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_ColorRGBA>,
      ffi.Pointer<bindings.TCOD_ColorRGBA>,
    );
typedef _ColorGenMapNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Pointer<ffi.Int>,
    );

void main() {
  group('Color symbol inventory', () {
    test('safe-core color symbols are available', () {
      final lookedUpSymbols = <String>[];
      final bindingsLibrary = bindings.TcodBindings.fromLookup(<
        T extends ffi.NativeType
      >(String symbolName) {
        lookedUpSymbols.add(symbolName);
        return switch (symbolName) {
          'TCOD_color_HSV' => ffi.Pointer.fromFunction<_ColorHsvNative>(
            _fakeColorHsv,
          ).cast<T>(),
          'TCOD_color_add' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
            _fakeColorBinary,
          ).cast<T>(),
          'TCOD_color_subtract' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
            _fakeColorBinary,
          ).cast<T>(),
          'TCOD_color_multiply' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
            _fakeColorBinary,
          ).cast<T>(),
          'TCOD_color_multiply_scalar' =>
            ffi.Pointer.fromFunction<_ColorScalarNative>(
              _fakeColorScalar,
            ).cast<T>(),
          'TCOD_color_lerp' => ffi.Pointer.fromFunction<_ColorLerpNative>(
            _fakeColorLerp,
          ).cast<T>(),
          'TCOD_color_get_HSV' => ffi.Pointer.fromFunction<_ColorGetHsvNative>(
            _fakeColorGetHsv,
          ).cast<T>(),
          'TCOD_color_get_hue' =>
            ffi.Pointer.fromFunction<_ColorGetComponentNative>(
              _fakeColorGetComponent,
              0.0,
            ).cast<T>(),
          'TCOD_color_get_saturation' =>
            ffi.Pointer.fromFunction<_ColorGetComponentNative>(
              _fakeColorGetComponent,
              0.0,
            ).cast<T>(),
          'TCOD_color_get_value' =>
            ffi.Pointer.fromFunction<_ColorGetComponentNative>(
              _fakeColorGetComponent,
              0.0,
            ).cast<T>(),
          'TCOD_color_set_HSV' => ffi.Pointer.fromFunction<_ColorSetHsvNative>(
            _fakeColorSetHsv,
          ).cast<T>(),
          'TCOD_color_set_hue' =>
            ffi.Pointer.fromFunction<_ColorSetComponentNative>(
              _fakeColorSetComponent,
            ).cast<T>(),
          'TCOD_color_set_saturation' =>
            ffi.Pointer.fromFunction<_ColorSetComponentNative>(
              _fakeColorSetComponent,
            ).cast<T>(),
          'TCOD_color_set_value' =>
            ffi.Pointer.fromFunction<_ColorSetComponentNative>(
              _fakeColorSetComponent,
            ).cast<T>(),
          'TCOD_color_shift_hue' =>
            ffi.Pointer.fromFunction<_ColorSetComponentNative>(
              _fakeColorSetComponent,
            ).cast<T>(),
          'TCOD_color_scale_HSV' =>
            ffi.Pointer.fromFunction<_ColorScaleHsvNative>(
              _fakeColorScaleHsv,
            ).cast<T>(),
          'TCOD_color_alpha_blend' =>
            ffi.Pointer.fromFunction<_ColorAlphaBlendNative>(
              _fakeColorAlphaBlend,
            ).cast<T>(),
          'TCOD_color_gen_map' => ffi.Pointer.fromFunction<_ColorGenMapNative>(
            _fakeColorGenMap,
          ).cast<T>(),
          _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
        };
      });

      final color = _color(1, 2, 3);
      final other = _color(4, 5, 6);
      final colorPointer = pkg_ffi.calloc<bindings.TCOD_ColorRGB>();
      final rgbaPointer = pkg_ffi.calloc<bindings.TCOD_ColorRGBA>();
      final otherRgbaPointer = pkg_ffi.calloc<bindings.TCOD_ColorRGBA>();
      final hue = pkg_ffi.calloc<ffi.Float>();
      final saturation = pkg_ffi.calloc<ffi.Float>();
      final value = pkg_ffi.calloc<ffi.Float>();
      final map = pkg_ffi.calloc<bindings.TCOD_ColorRGB>(2);
      final colors = pkg_ffi.calloc<bindings.TCOD_ColorRGB>(2);
      final indexes = pkg_ffi.calloc<ffi.Int>(2);
      addTearDown(() {
        pkg_ffi.calloc.free(colorPointer);
        pkg_ffi.calloc.free(rgbaPointer);
        pkg_ffi.calloc.free(otherRgbaPointer);
        pkg_ffi.calloc.free(hue);
        pkg_ffi.calloc.free(saturation);
        pkg_ffi.calloc.free(value);
        pkg_ffi.calloc.free(map);
        pkg_ffi.calloc.free(colors);
        pkg_ffi.calloc.free(indexes);
      });
      colorPointer.ref = color;
      (colors + 0).ref = color;
      (colors + 1).ref = other;
      indexes[0] = 0;
      indexes[1] = 1;

      bindingsLibrary.TCOD_color_HSV(1, 0.5, 0.75);
      bindingsLibrary.TCOD_color_add(color, other);
      bindingsLibrary.TCOD_color_subtract(color, other);
      bindingsLibrary.TCOD_color_multiply(color, other);
      bindingsLibrary.TCOD_color_multiply_scalar(color, 2);
      bindingsLibrary.TCOD_color_lerp(color, other, 0.5);
      bindingsLibrary.TCOD_color_get_HSV(color, hue, saturation, value);
      bindingsLibrary.TCOD_color_get_hue(color);
      bindingsLibrary.TCOD_color_get_saturation(color);
      bindingsLibrary.TCOD_color_get_value(color);
      bindingsLibrary.TCOD_color_set_HSV(colorPointer, 1, 0.5, 0.75);
      bindingsLibrary.TCOD_color_set_hue(colorPointer, 1);
      bindingsLibrary.TCOD_color_set_saturation(colorPointer, 0.5);
      bindingsLibrary.TCOD_color_set_value(colorPointer, 0.75);
      bindingsLibrary.TCOD_color_shift_hue(colorPointer, 2);
      bindingsLibrary.TCOD_color_scale_HSV(colorPointer, 2, 3);
      bindingsLibrary.TCOD_color_alpha_blend(rgbaPointer, otherRgbaPointer);
      bindingsLibrary.TCOD_color_gen_map(map, 2, colors, indexes);

      expect(
        lookedUpSymbols,
        containsAll(<String>[
          'TCOD_color_HSV',
          'TCOD_color_add',
          'TCOD_color_subtract',
          'TCOD_color_multiply',
          'TCOD_color_multiply_scalar',
          'TCOD_color_lerp',
          'TCOD_color_get_HSV',
          'TCOD_color_get_hue',
          'TCOD_color_get_saturation',
          'TCOD_color_get_value',
          'TCOD_color_set_HSV',
          'TCOD_color_set_hue',
          'TCOD_color_set_saturation',
          'TCOD_color_set_value',
          'TCOD_color_shift_hue',
          'TCOD_color_scale_HSV',
          'TCOD_color_alpha_blend',
          'TCOD_color_gen_map',
        ]),
      );
    });
  });
}

bindings.TCOD_color_t _fakeColorHsv(
  double hue,
  double saturation,
  double value,
) => _color(1, 2, 3);

bindings.TCOD_color_t _fakeColorBinary(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) => _color(1, 2, 3);

bindings.TCOD_color_t _fakeColorScalar(
  bindings.TCOD_color_t color,
  double value,
) => _color(1, 2, 3);

bindings.TCOD_color_t _fakeColorLerp(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
  double coefficient,
) => _color(1, 2, 3);

void _fakeColorGetHsv(
  bindings.TCOD_color_t color,
  ffi.Pointer<ffi.Float> hue,
  ffi.Pointer<ffi.Float> saturation,
  ffi.Pointer<ffi.Float> value,
) {}

double _fakeColorGetComponent(bindings.TCOD_color_t color) => 0;

void _fakeColorSetHsv(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double hue,
  double saturation,
  double value,
) {}

void _fakeColorSetComponent(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double value,
) {}

void _fakeColorScaleHsv(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double saturation,
  double value,
) {}

void _fakeColorAlphaBlend(
  ffi.Pointer<bindings.TCOD_ColorRGBA> destination,
  ffi.Pointer<bindings.TCOD_ColorRGBA> source,
) {}

void _fakeColorGenMap(
  ffi.Pointer<bindings.TCOD_color_t> map,
  int count,
  ffi.Pointer<bindings.TCOD_color_t> colors,
  ffi.Pointer<ffi.Int> indexes,
) {}

bindings.TCOD_color_t _color(int r, int g, int b) {
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = r
    ..g = g
    ..b = b;
}
