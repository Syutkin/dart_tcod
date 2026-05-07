import 'dart:ffi' as ffi;

import '../../bindings/tcod.g.dart' as bindings;
import '../../runtime/src/tcod_library.dart';
import 'native_allocation_scope.dart';

/// Internal low-level marshalling layer for libtcod color calls.
final class TcodColorNativeCalls {
  TcodColorNativeCalls(this._bindingsLibrary);

  factory TcodColorNativeCalls.forDefaultRuntime() {
    return TcodColorNativeCalls(tcodDefaultBindings());
  }

  factory TcodColorNativeCalls.fromLibrary(TcodLibrary library) {
    return TcodColorNativeCalls(tcodBindingsForLibrary(library));
  }

  final bindings.TcodBindings _bindingsLibrary;

  int fromHsv({
    required double hue,
    required double saturation,
    required double value,
  }) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_HSV(hue, saturation, value),
    );
  }

  int add(int left, int right) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_add(
        _toNativeColor(left),
        _toNativeColor(right),
      ),
    );
  }

  int subtract(int left, int right) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_subtract(
        _toNativeColor(left),
        _toNativeColor(right),
      ),
    );
  }

  int multiply(int left, int right) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_multiply(
        _toNativeColor(left),
        _toNativeColor(right),
      ),
    );
  }

  int multiplyScalar(int color, double value) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_multiply_scalar(_toNativeColor(color), value),
    );
  }

  int lerp(int left, int right, double coefficient) {
    return _fromNativeColor(
      _bindingsLibrary.TCOD_color_lerp(
        _toNativeColor(left),
        _toNativeColor(right),
        coefficient,
      ),
    );
  }

  ({double hue, double saturation, double value}) hsvValues(int color) {
    return withNativeAllocationScope((scope) {
      final hue = scope.allocate<ffi.Float>();
      final saturation = scope.allocate<ffi.Float>();
      final value = scope.allocate<ffi.Float>();

      _bindingsLibrary.TCOD_color_get_HSV(
        _toNativeColor(color),
        hue,
        saturation,
        value,
      );
      return (hue: hue.value, saturation: saturation.value, value: value.value);
    });
  }

  double hue(int color) {
    return _bindingsLibrary.TCOD_color_get_hue(_toNativeColor(color));
  }

  double saturation(int color) {
    return _bindingsLibrary.TCOD_color_get_saturation(_toNativeColor(color));
  }

  double value(int color) {
    return _bindingsLibrary.TCOD_color_get_value(_toNativeColor(color));
  }

  int setHsv(
    int color, {
    required double hue,
    required double saturation,
    required double value,
  }) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_set_HSV(pointer, hue, saturation, value);
    });
  }

  int setHue(int color, double hue) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_set_hue(pointer, hue);
    });
  }

  int setSaturation(int color, double saturation) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_set_saturation(pointer, saturation);
    });
  }

  int setValue(int color, double value) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_set_value(pointer, value);
    });
  }

  int shiftHue(int color, double shift) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_shift_hue(pointer, shift);
    });
  }

  int scaleHsv(
    int color, {
    required double saturationCoefficient,
    required double valueCoefficient,
  }) {
    return _mutateColorPointer(color, (pointer) {
      _bindingsLibrary.TCOD_color_scale_HSV(
        pointer,
        saturationCoefficient,
        valueCoefficient,
      );
    });
  }

  ({int r, int g, int b, int a}) alphaBlend({
    required ({int r, int g, int b, int a}) destination,
    required ({int r, int g, int b, int a}) source,
  }) {
    return withNativeAllocationScope((scope) {
      final destinationPointer = scope.allocate<bindings.TCOD_ColorRGBA>();
      final sourcePointer = scope.allocate<bindings.TCOD_ColorRGBA>();
      _writeNativeRgba(destinationPointer.ref, destination);
      _writeNativeRgba(sourcePointer.ref, source);

      _bindingsLibrary.TCOD_color_alpha_blend(
        destinationPointer,
        sourcePointer,
      );
      return _fromNativeRgba(destinationPointer.ref);
    });
  }

  List<int> generateMap({
    required List<int> colors,
    required List<int> indexes,
  }) {
    return withNativeAllocationScope((scope) {
      final mapPointer = scope.allocateArray<bindings.TCOD_ColorRGB>(
        indexes.last + 1,
      );
      final colorPointer = scope.allocateArray<bindings.TCOD_ColorRGB>(
        colors.length,
      );
      final indexPointer = scope.allocateArray<ffi.Int>(indexes.length);

      for (var i = 0; i < colors.length; i++) {
        (colorPointer + i).ref = _toNativeColor(colors[i]);
        indexPointer[i] = indexes[i];
      }

      _bindingsLibrary.TCOD_color_gen_map(
        mapPointer,
        colors.length,
        colorPointer,
        indexPointer,
      );

      return List<int>.generate(
        indexes.last + 1,
        (index) => _fromNativeColor((mapPointer + index).ref),
        growable: false,
      );
    });
  }

  int _mutateColorPointer(
    int color,
    void Function(ffi.Pointer<bindings.TCOD_ColorRGB> pointer) mutate,
  ) {
    return withNativeAllocationScope((scope) {
      final pointer = scope.allocate<bindings.TCOD_ColorRGB>();
      pointer.ref = _toNativeColor(color);
      mutate(pointer);
      return _fromNativeColor(pointer.ref);
    });
  }
}

bindings.TCOD_color_t _toNativeColor(int color) {
  return ffi.Struct.create<bindings.TCOD_ColorRGB>()
    ..r = (color >> 16) & 0xff
    ..g = (color >> 8) & 0xff
    ..b = color & 0xff;
}

int _fromNativeColor(bindings.TCOD_color_t color) {
  return (color.r << 16) | (color.g << 8) | color.b;
}

void _writeNativeRgba(
  bindings.TCOD_ColorRGBA nativeColor,
  ({int r, int g, int b, int a}) color,
) {
  nativeColor
    ..r = color.r
    ..g = color.g
    ..b = color.b
    ..a = color.a;
}

({int r, int g, int b, int a}) _fromNativeRgba(bindings.TCOD_ColorRGBA color) {
  return (r: color.r, g: color.g, b: color.b, a: color.a);
}
