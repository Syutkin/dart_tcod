import 'dart:ffi' as ffi;

import 'package:dart_tcod/dart_tcod.dart';
import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/color/src/tcod_color.dart' as color_internal;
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
typedef _ColorGenMapNative =
    ffi.Void Function(
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Int,
      ffi.Pointer<bindings.TCOD_color_t>,
      ffi.Pointer<ffi.Int>,
    );

void main() {
  setUp(() {
    color_internal.debugSetTcodColorNativeCallsFactoryForTest(
      () => TcodColorNativeCalls(_fakeColorBindings),
    );
  });

  tearDown(color_internal.debugResetTcodColorNativeCallsFactoryForTest);

  group('TcodColor', () {
    test('is available from the public package entrypoint', () {
      const color = TcodColor(r: 1, g: 2, b: 3);

      expect(color.r, 1);
      expect(color.g, 2);
      expect(color.b, 3);
    });

    test('round-trips packed RGB and RGBA values', () {
      const color = TcodColor(r: 1, g: 2, b: 3, a: 4);
      expect(TcodColor.white.a, 255);
      expect(TcodColor.black.withAlpha(0), TcodColor.transparent);
      expect(color.hexValue, 0x010203);
      expect(color.hexRgbaValue, 0x01020304);
      expect(TcodColor.fromHexRgba(color.hexRgbaValue), color);
      expect(TcodColor.fromHex(0x010203, a: 4), color);
      expect(() => color.withAlpha(-1), throwsRangeError);
      expect(() => TcodColor.fromHex(0, a: 256), throwsRangeError);
      expect(() => TcodColor.fromHexRgba(0x100000000), throwsRangeError);
    });

    test('preserves alpha for RGB operations and interpolates gradients', () {
      final color = TcodColor.black.withAlpha(42);
      expect(color.add(TcodColor.white).a, 42);
      expect(color.shiftHue(30).a, 42);
      expect(color.lerp(TcodColor.white, 0.5).a, 149);
      final gradient = TcodColor.generateMap(
        colors: [TcodColor.transparent, color, TcodColor.white],
        indexes: [0, 2, 4],
      );
      expect(gradient.map((c) => c.a), [0, 21, 42, 149, 255]);
    });

    test('exposes the libtcod palette from the public package entrypoint', () {
      const colors = <({TcodColor color, int r, int g, int b, int hex})>[
        (color: TcodColor.black, r: 0, g: 0, b: 0, hex: 0x000000),
        (color: TcodColor.darkestGrey, r: 31, g: 31, b: 31, hex: 0x1F1F1F),
        (color: TcodColor.white, r: 255, g: 255, b: 255, hex: 0xFFFFFF),
        (color: TcodColor.darkSepia, r: 94, g: 75, b: 47, hex: 0x5E4B2F),
        (color: TcodColor.lightestSepia, r: 222, g: 211, b: 195, hex: 0xDED3C3),
        (color: TcodColor.desaturatedRed, r: 127, g: 63, b: 63, hex: 0x7F3F3F),
        (
          color: TcodColor.desaturatedCyan,
          r: 63,
          g: 127,
          b: 127,
          hex: 0x3F7F7F,
        ),
        (
          color: TcodColor.desaturatedCrimson,
          r: 127,
          g: 63,
          b: 79,
          hex: 0x7F3F4F,
        ),
        (color: TcodColor.lightestBlue, r: 191, g: 191, b: 255, hex: 0xBFBFFF),
        (color: TcodColor.lighterOrange, r: 255, g: 191, b: 127, hex: 0xFFBF7F),
        (color: TcodColor.lightGreen, r: 63, g: 255, b: 63, hex: 0x3FFF3F),
        (color: TcodColor.red, r: 255, g: 0, b: 0, hex: 0xFF0000),
        (color: TcodColor.darkAzure, r: 0, g: 95, b: 191, hex: 0x005FBF),
        (color: TcodColor.darkerPurple, r: 95, g: 0, b: 127, hex: 0x5F007F),
        (color: TcodColor.darkestFlame, r: 63, g: 15, b: 0, hex: 0x3F0F00),
        (color: TcodColor.gold, r: 229, g: 191, b: 0, hex: 0xE5BF00),
        (color: TcodColor.silver, r: 203, g: 203, b: 203, hex: 0xCBCBCB),
        (color: TcodColor.celadon, r: 172, g: 255, b: 175, hex: 0xACFFAF),
        (color: TcodColor.peach, r: 255, g: 159, b: 127, hex: 0xFF9F7F),
      ];

      for (final (:color, :r, :g, :b, :hex) in colors) {
        expect(color.r, r);
        expect(color.g, g);
        expect(color.b, b);
        expect(color.hexValue, hex);
      }
    });

    test('supports value equality and hashCode', () {
      const left = TcodColor(r: 10, g: 20, b: 30);
      const right = TcodColor(r: 10, g: 20, b: 30);
      const different = TcodColor(r: 30, g: 20, b: 10);

      expect(left, right);
      expect(left.hashCode, right.hashCode);
      expect(left, isNot(different));
    });

    test('supports packed RGB hex round-tripping', () {
      final color = TcodColor.fromHex(0x123456);

      expect(color.r, 0x12);
      expect(color.g, 0x34);
      expect(color.b, 0x56);
      expect(color.hexValue, 0x123456);
    });

    test('fromHex rejects values outside 0x000000..0xFFFFFF', () {
      expect(
        () => TcodColor.fromHex(-1),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'value'),
        ),
      );
      expect(
        () => TcodColor.fromHex(0x1000000),
        throwsA(
          isA<RangeError>().having((error) => error.name, 'name', 'value'),
        ),
      );
    });

    test('constructor asserts when RGB channels are outside byte range', () {
      expect(
        () => TcodColor(r: -1, g: 2, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 256, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 2, b: -1),
        throwsA(isA<AssertionError>()),
      );
    });

    test('toString includes RGB channels', () {
      const color = TcodColor(r: 7, g: 8, b: 9);

      expect(color.toString(), 'TcodColor(r: 7, g: 8, b: 9)');
    });

    test('creates colors from HSV values', () {
      final color = TcodColor.fromHsv(hue: 12, saturation: 0.34, value: 0.56);

      expect(color, const TcodColor(r: 12, g: 34, b: 56));
    });

    test('supports native RGB color arithmetic', () {
      const color = TcodColor(r: 100, g: 150, b: 200);
      const other = TcodColor(r: 80, g: 100, b: 120);

      expect(color.add(other), const TcodColor(r: 180, g: 250, b: 255));
      expect(color.subtract(other), const TcodColor(r: 20, g: 50, b: 80));
      expect(color.multiply(other), const TcodColor(r: 31, g: 58, b: 94));
      expect(color.multiplyScalar(0.5), const TcodColor(r: 50, g: 75, b: 100));
      expect(color.lerp(other, 0.25), const TcodColor(r: 95, g: 137, b: 180));
    });

    test('exposes HSV getters', () {
      const color = TcodColor(r: 90, g: 128, b: 192);
      final hsvValues = color.hsvValues;

      expect(hsvValues.hue, 90);
      expect(hsvValues.saturation, closeTo(128 / 255, 0.000001));
      expect(hsvValues.value, closeTo(192 / 255, 0.000001));
      expect(color.hue, 90);
      expect(color.saturation, closeTo(128 / 255, 0.000001));
      expect(color.value, closeTo(192 / 255, 0.000001));
    });

    test('HSV setters return new colors and leave the original unchanged', () {
      const color = TcodColor(r: 10, g: 20, b: 30);

      expect(
        color.setHsv(hue: 40, saturation: 0.5, value: 0.75),
        const TcodColor(r: 40, g: 50, b: 75),
      );
      expect(color.setHue(80), const TcodColor(r: 80, g: 20, b: 30));
      expect(color.setSaturation(0.9), const TcodColor(r: 10, g: 90, b: 30));
      expect(color.setValue(0.4), const TcodColor(r: 10, g: 20, b: 40));
      expect(color.shiftHue(15), const TcodColor(r: 25, g: 20, b: 30));
      expect(
        color.scaleHsv(saturationCoefficient: 2, valueCoefficient: 3),
        const TcodColor(r: 10, g: 40, b: 90),
      );
      expect(color, const TcodColor(r: 10, g: 20, b: 30));
    });

    test('generateMap returns the initialized gradient range', () {
      final gradient = TcodColor.generateMap(
        colors: const [
          TcodColor(r: 0, g: 0, b: 0),
          TcodColor(r: 100, g: 50, b: 200),
        ],
        indexes: const [0, 2],
      );

      expect(gradient, const [
        TcodColor(r: 0, g: 0, b: 0),
        TcodColor(r: 50, g: 25, b: 100),
        TcodColor(r: 100, g: 50, b: 200),
      ]);
    });

    test('native-backed methods validate finite and range inputs', () {
      const color = TcodColor(r: 1, g: 2, b: 3);

      expect(
        () => TcodColor.fromHsv(hue: double.nan, saturation: 1, value: 1),
        throwsA(isA<ArgumentError>()),
      );
      expect(() => color.multiplyScalar(double.infinity), throwsArgumentError);
      expect(() => color.lerp(TcodColor.white, -0.1), throwsRangeError);
      expect(() => color.setHue(double.nan), throwsArgumentError);
    });

    test('generateMap validates keys', () {
      expect(
        () => TcodColor.generateMap(
          colors: const [TcodColor.black],
          indexes: const [0],
        ),
        throwsRangeError,
      );
      expect(
        () => TcodColor.generateMap(
          colors: const [TcodColor.black, TcodColor.white],
          indexes: const [0],
        ),
        throwsArgumentError,
      );
      expect(
        () => TcodColor.generateMap(
          colors: const [TcodColor.black, TcodColor.white],
          indexes: const [1, 2],
        ),
        throwsRangeError,
      );
      expect(
        () => TcodColor.generateMap(
          colors: const [TcodColor.black, TcodColor.white],
          indexes: const [0, 0],
        ),
        throwsRangeError,
      );
    });
  });

  group('TcodColor alpha', () {
    test('withAlpha changes only the alpha channel', () {
      const color = TcodColor(r: 10, g: 20, b: 30);
      expect(
        color.withAlpha(128),
        const TcodColor(r: 10, g: 20, b: 30, a: 128),
      );
      expect(color.a, 255);
    });

    test('supports value equality and hashCode', () {
      const left = TcodColor(r: 10, g: 20, b: 30, a: 40);
      const right = TcodColor(r: 10, g: 20, b: 30, a: 40);
      const different = TcodColor(r: 10, g: 20, b: 30, a: 41);

      expect(left, right);
      expect(left.hashCode, right.hashCode);
      expect(left, isNot(different));
    });

    test('constructor asserts when RGBA channels are outside byte range', () {
      expect(
        () => TcodColor(r: -1, g: 2, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 256, b: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => TcodColor(r: 1, g: 2, b: 3, a: 256),
        throwsA(isA<AssertionError>()),
      );
    });

    test('toString includes RGBA channels', () {
      const color = TcodColor(r: 7, g: 8, b: 9, a: 10);

      expect(color.toString(), 'TcodColor(r: 7, g: 8, b: 9, a: 10)');
    });

    test('alphaBlend returns blended RGBA color', () {
      const destination = TcodColor(r: 100, g: 150, b: 200, a: 255);
      const source = TcodColor(r: 200, g: 50, b: 100, a: 128);

      expect(
        destination.alphaBlend(source),
        const TcodColor(r: 150, g: 99, b: 149, a: 255),
      );
    });

    test('alphaBlend handles transparent colors without native lookup', () {
      const transparent = TcodColor(r: 10, g: 20, b: 30, a: 0);
      const source = TcodColor(r: 200, g: 50, b: 100, a: 0);

      expect(
        transparent.alphaBlend(source),
        const TcodColor(r: 0, g: 0, b: 0, a: 0),
      );
    });
  });
}

final bindings.TcodBindings
_fakeColorBindings = bindings.TcodBindings.fromLookup(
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
    'TCOD_color_gen_map' => ffi.Pointer.fromFunction<_ColorGenMapNative>(
      _fakeColorGenMap,
    ).cast<T>(),
    _ => throw UnsupportedError('Unexpected symbol lookup: $symbolName'),
  },
);

bindings.TCOD_color_t _fakeColorHsv(
  double hue,
  double saturation,
  double value,
) {
  return _color(hue.round(), (saturation * 100).round(), (value * 100).round());
}

bindings.TCOD_color_t _fakeColorAdd(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  return _color(
    _clampChannel(left.r + right.r),
    _clampChannel(left.g + right.g),
    _clampChannel(left.b + right.b),
  );
}

bindings.TCOD_color_t _fakeColorSubtract(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  return _color(
    _clampChannel(left.r - right.r),
    _clampChannel(left.g - right.g),
    _clampChannel(left.b - right.b),
  );
}

bindings.TCOD_color_t _fakeColorMultiply(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
) {
  return _color(
    left.r * right.r ~/ 255,
    left.g * right.g ~/ 255,
    left.b * right.b ~/ 255,
  );
}

bindings.TCOD_color_t _fakeColorMultiplyScalar(
  bindings.TCOD_color_t color,
  double value,
) {
  return _color(
    _clampChannel((color.r * value).toInt()),
    _clampChannel((color.g * value).toInt()),
    _clampChannel((color.b * value).toInt()),
  );
}

bindings.TCOD_color_t _fakeColorLerp(
  bindings.TCOD_color_t left,
  bindings.TCOD_color_t right,
  double coefficient,
) {
  return _color(
    (left.r + (right.r - left.r) * coefficient).toInt(),
    (left.g + (right.g - left.g) * coefficient).toInt(),
    (left.b + (right.b - left.b) * coefficient).toInt(),
  );
}

void _fakeColorGetHsv(
  bindings.TCOD_color_t color,
  ffi.Pointer<ffi.Float> hue,
  ffi.Pointer<ffi.Float> saturation,
  ffi.Pointer<ffi.Float> value,
) {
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
  color.ref = _color(
    hue.round(),
    (saturation * 100).round(),
    (value * 100).round(),
  );
}

void _fakeColorSetHue(ffi.Pointer<bindings.TCOD_color_t> color, double hue) {
  color.ref.r = hue.round();
}

void _fakeColorSetSaturation(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double saturation,
) {
  color.ref.g = (saturation * 100).round();
}

void _fakeColorSetValue(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double value,
) {
  color.ref.b = (value * 100).round();
}

void _fakeColorShiftHue(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double shift,
) {
  color.ref.r = _clampChannel(color.ref.r + shift.round());
}

void _fakeColorScaleHsv(
  ffi.Pointer<bindings.TCOD_color_t> color,
  double saturationCoefficient,
  double valueCoefficient,
) {
  color.ref.g = _clampChannel((color.ref.g * saturationCoefficient).round());
  color.ref.b = _clampChannel((color.ref.b * valueCoefficient).round());
}

void _fakeColorGenMap(
  ffi.Pointer<bindings.TCOD_color_t> map,
  int count,
  ffi.Pointer<bindings.TCOD_color_t> colors,
  ffi.Pointer<ffi.Int> indexes,
) {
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
    ..r = _clampChannel(r)
    ..g = _clampChannel(g)
    ..b = _clampChannel(b);
}

int _clampChannel(int value) => value.clamp(0, 255).toInt();
