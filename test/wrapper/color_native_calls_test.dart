import 'dart:ffi' as ffi;

import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/wrapper/wrapper.dart';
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
  late TcodColorNativeCalls calls;

  setUp(() {
    _resetCaptures();
    calls = TcodColorNativeCalls(_fakeBindings);
  });

  group('TcodColorNativeCalls', () {
    test('routes HSV construction and RGB arithmetic', () {
      expect(calls.fromHsv(hue: 12, saturation: 0.5, value: 0.75), 0x0c324b);
      expect(_capturedHsv, (hue: 12.0, saturation: 0.5, value: 0.75));

      expect(calls.add(0x010203, 0x040506), 0x050709);
      expect(_capturedBinary, (left: 0x010203, right: 0x040506));

      expect(calls.subtract(0x102030, 0x010203), 0x0f1e2d);
      expect(calls.multiply(0x203040, 0x020304), 0x4090ff);

      expect(calls.multiplyScalar(0x102030, 2), 0x204060);
      expect(_capturedScalar, (color: 0x102030, value: 2.0));

      expect(calls.lerp(0x102030, 0x405060, 0.25), 0x1c2c3c);
      expect(_capturedLerp, (
        left: 0x102030,
        right: 0x405060,
        coefficient: 0.25,
      ));
    });

    test('reads HSV components through out pointers and scalar getters', () {
      final hsvValues = calls.hsvValues(0x123456);
      expect(hsvValues.hue, 18);
      expect(hsvValues.saturation, closeTo(52 / 255, 0.000001));
      expect(hsvValues.value, closeTo(86 / 255, 0.000001));
      expect(_capturedGetHsvColor, 0x123456);

      expect(calls.hue(0x223344), 0x22);
      expect(calls.saturation(0x223344), closeTo(0x33 / 255, 0.000001));
      expect(calls.value(0x223344), closeTo(0x44 / 255, 0.000001));
    });

    test('uses temporary color pointers for native mutation calls', () {
      expect(
        calls.setHsv(0x010203, hue: 9, saturation: 0.8, value: 0.7),
        0x090807,
      );
      expect(_capturedSetHsvInitial, 0x010203);
      expect(_capturedSetHsvArgs?.hue, 9);
      expect(_capturedSetHsvArgs?.saturation, closeTo(0.8, 0.000001));
      expect(_capturedSetHsvArgs?.value, closeTo(0.7, 0.000001));

      expect(calls.setHue(0x102030, 0xaa), 0xaa2030);
      expect(calls.setSaturation(0x102030, 0xbb), 0x10bb30);
      expect(calls.setValue(0x102030, 0xcc), 0x1020cc);
      expect(calls.shiftHue(0x102030, 1), 0x112030);
      expect(
        calls.scaleHsv(0x102030, saturationCoefficient: 2, valueCoefficient: 3),
        0x104090,
      );
    });

    test('marshals RGBA alpha blending', () {
      final blended = calls.alphaBlend(
        destination: (r: 10, g: 20, b: 30, a: 40),
        source: (r: 1, g: 2, b: 3, a: 4),
      );

      expect(_capturedAlphaDestination, (r: 10, g: 20, b: 30, a: 40));
      expect(_capturedAlphaSource, (r: 1, g: 2, b: 3, a: 4));
      expect(blended, (r: 11, g: 22, b: 33, a: 44));
    });

    test('marshals color map inputs and returns generated map', () {
      final map = calls.generateMap(
        colors: const [0x000000, 0x04080c],
        indexes: const [0, 2],
      );

      expect(_capturedMapColors, const [0x000000, 0x04080c]);
      expect(_capturedMapIndexes, const [0, 2]);
      expect(map, const [0x000000, 0x020406, 0x04080c]);
    });
  });
}

final bindings.TcodBindings _fakeBindings = bindings.TcodBindings.fromLookup(
  <T extends ffi.NativeType>(String symbolName) => switch (symbolName) {
    'TCOD_color_HSV' => ffi.Pointer.fromFunction<_ColorHsvNative>(
      _fakeColorHsv,
    ).cast<T>(),
    'TCOD_color_add' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
      _fakeColorAdd,
    ).cast<T>(),
    'TCOD_color_subtract' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
      _fakeColorSubtract,
    ).cast<T>(),
    'TCOD_color_multiply' => ffi.Pointer.fromFunction<_ColorBinaryNative>(
      _fakeColorMultiply,
    ).cast<T>(),
    'TCOD_color_multiply_scalar' =>
      ffi.Pointer.fromFunction<_ColorScalarNative>(
        _fakeColorMultiplyScalar,
      ).cast<T>(),
    'TCOD_color_lerp' => ffi.Pointer.fromFunction<_ColorLerpNative>(
      _fakeColorLerp,
    ).cast<T>(),
    'TCOD_color_get_HSV' => ffi.Pointer.fromFunction<_ColorGetHsvNative>(
      _fakeColorGetHsv,
    ).cast<T>(),
    'TCOD_color_get_hue' => ffi.Pointer.fromFunction<_ColorGetComponentNative>(
      _fakeColorGetHue,
      0.0,
    ).cast<T>(),
    'TCOD_color_get_saturation' =>
      ffi.Pointer.fromFunction<_ColorGetComponentNative>(
        _fakeColorGetSaturation,
        0.0,
      ).cast<T>(),
    'TCOD_color_get_value' =>
      ffi.Pointer.fromFunction<_ColorGetComponentNative>(
        _fakeColorGetValue,
        0.0,
      ).cast<T>(),
    'TCOD_color_set_HSV' => ffi.Pointer.fromFunction<_ColorSetHsvNative>(
      _fakeColorSetHsv,
    ).cast<T>(),
    'TCOD_color_set_hue' => ffi.Pointer.fromFunction<_ColorSetComponentNative>(
      _fakeColorSetHue,
    ).cast<T>(),
    'TCOD_color_set_saturation' =>
      ffi.Pointer.fromFunction<_ColorSetComponentNative>(
        _fakeColorSetSaturation,
      ).cast<T>(),
    'TCOD_color_set_value' =>
      ffi.Pointer.fromFunction<_ColorSetComponentNative>(
        _fakeColorSetValue,
      ).cast<T>(),
    'TCOD_color_shift_hue' =>
      ffi.Pointer.fromFunction<_ColorSetComponentNative>(
        _fakeColorShiftHue,
      ).cast<T>(),
    'TCOD_color_scale_HSV' => ffi.Pointer.fromFunction<_ColorScaleHsvNative>(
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
  },
);

({double hue, double saturation, double value})? _capturedHsv;
({int left, int right})? _capturedBinary;
({int color, double value})? _capturedScalar;
({int left, int right, double coefficient})? _capturedLerp;
int? _capturedGetHsvColor;
int? _capturedSetHsvInitial;
({double hue, double saturation, double value})? _capturedSetHsvArgs;
({int r, int g, int b, int a})? _capturedAlphaDestination;
({int r, int g, int b, int a})? _capturedAlphaSource;
List<int>? _capturedMapColors;
List<int>? _capturedMapIndexes;

void _resetCaptures() {
  _capturedHsv = null;
  _capturedBinary = null;
  _capturedScalar = null;
  _capturedLerp = null;
  _capturedGetHsvColor = null;
  _capturedSetHsvInitial = null;
  _capturedSetHsvArgs = null;
  _capturedAlphaDestination = null;
  _capturedAlphaSource = null;
  _capturedMapColors = null;
  _capturedMapIndexes = null;
}

bindings.TCOD_color_t _fakeColorHsv(
  double hue,
  double saturation,
  double value,
) {
  _capturedHsv = (hue: hue, saturation: saturation, value: value);
  return _color(hue.round(), (saturation * 100).round(), (value * 100).round());
}

bindings.TCOD_color_t _fakeColorAdd(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  _capturedBinary = (left: _hex(left), right: _hex(right));
  return _color(left.r + right.r, left.g + right.g, left.b + right.b);
}

bindings.TCOD_color_t _fakeColorSubtract(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  return _color(left.r - right.r, left.g - right.g, left.b - right.b);
}

bindings.TCOD_color_t _fakeColorMultiply(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  return _color(left.r * right.r, left.g * right.g, left.b * right.b);
}

bindings.TCOD_color_t _fakeColorMultiplyScalar(
  bindings.TCOD_color_t color,
  double value,
) {
  _capturedScalar = (color: _hex(color), value: value);
  return _color(
    (color.r * value).round(),
    (color.g * value).round(),
    (color.b * value).round(),
  );
}

bindings.TCOD_color_t _fakeColorLerp(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
  double coefficient,
) {
  _capturedLerp = (
    left: _hex(left),
    right: _hex(right),
    coefficient: coefficient,
  );
  return _color(
    (left.r + (right.r - left.r) * coefficient).round(),
    (left.g + (right.g - left.g) * coefficient).round(),
    (left.b + (right.b - left.b) * coefficient).round(),
  );
}

void _fakeColorGetHsv(
  bindings.TCOD_color_t color,
  ffi.Pointer<ffi.Float> hue,
  ffi.Pointer<ffi.Float> saturation,
  ffi.Pointer<ffi.Float> value,
) {
  _capturedGetHsvColor = _hex(color);
  hue.value = color.r.toDouble();
  saturation.value = color.g / 255;
  value.value = color.b / 255;
}

double _fakeColorGetHue(bindings.TCOD_color_t color) => color.r.toDouble();

double _fakeColorGetSaturation(bindings.TCOD_color_t color) => color.g / 255;

double _fakeColorGetValue(bindings.TCOD_color_t color) => color.b / 255;

void _fakeColorSetHsv(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double hue,
  double saturation,
  double value,
) {
  _capturedSetHsvInitial = _hex(color.ref);
  _capturedSetHsvArgs = (hue: hue, saturation: saturation, value: value);
  color.ref = _color(
    hue.round(),
    (saturation * 10).round(),
    (value * 10).round(),
  );
}

void _fakeColorSetHue(ffi.Pointer<bindings.TCOD_color_t> color, double hue) {
  color.ref.r = hue.round();
}

void _fakeColorSetSaturation(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double saturation,
) {
  color.ref.g = saturation.round();
}

void _fakeColorSetValue(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double value,
) {
  color.ref.b = value.round();
}

void _fakeColorShiftHue(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double shift,
) {
  color.ref.r = _clamp(color.ref.r + shift.round());
}

void _fakeColorScaleHsv(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double saturationCoefficient,
  double valueCoefficient,
) {
  color.ref.g = _clamp((color.ref.g * saturationCoefficient).round());
  color.ref.b = _clamp((color.ref.b * valueCoefficient).round());
}

void _fakeColorAlphaBlend(
  ffi.Pointer<bindings.TCOD_ColorRGBA> destination,
  ffi.Pointer<bindings.TCOD_ColorRGBA> source,
) {
  _capturedAlphaDestination = _rgba(destination.ref);
  _capturedAlphaSource = _rgba(source.ref);
  destination.ref
    ..r = _clamp(destination.ref.r + source.ref.r)
    ..g = _clamp(destination.ref.g + source.ref.g)
    ..b = _clamp(destination.ref.b + source.ref.b)
    ..a = _clamp(destination.ref.a + source.ref.a);
}

void _fakeColorGenMap(
  ffi.Pointer<bindings.TCOD_color_t> map,
  int count,
  ffi.Pointer<bindings.TCOD_color_t> colors,
  ffi.Pointer<ffi.Int> indexes,
) {
  _capturedMapColors = List<int>.generate(
    count,
    (index) => _hex((colors + index).ref),
    growable: false,
  );
  _capturedMapIndexes = List<int>.generate(
    count,
    (index) => indexes[index],
    growable: false,
  );
  for (var segment = 0; segment < count - 1; segment++) {
    final start = indexes[segment];
    final end = indexes[segment + 1];
    for (var index = start; index <= end; index++) {
      final coefficient = (index - start) / (end - start);
      (map + index).ref = _fakeColorLerp(
        (colors + segment).ref,
        (colors + segment + 1).ref,
        coefficient,
      );
    }
  }
}

bindings.TCOD_color_t _color(int r, int g, int b) {
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = _clamp(r)
    ..g = _clamp(g)
    ..b = _clamp(b);
}

int _hex(bindings.TCOD_color_t color) {
  return (color.r << 16) | (color.g << 8) | color.b;
}

({int r, int g, int b, int a}) _rgba(bindings.TCOD_ColorRGBA color) {
  return (r: color.r, g: color.g, b: color.b, a: color.a);
}

int _clamp(int value) => value.clamp(0, 255).toInt();
