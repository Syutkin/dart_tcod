import '../../wrapper/src/color_native_calls.dart';

/// Immutable RGB color value used by the first public draw API.
final class TcodColor {
  /// Create an RGB color value from 8-bit [r], [g], and [b] channels.
  const TcodColor({required this.r, required this.g, required this.b})
    : assert(r >= _minChannel && r <= _maxChannel),
      assert(g >= _minChannel && g <= _maxChannel),
      assert(b >= _minChannel && b <= _maxChannel);

  const TcodColor._unchecked({
    required this.r,
    required this.g,
    required this.b,
  });

  /// Create an RGB color from a packed `0xRRGGBB` integer.
  factory TcodColor.fromHex(int value) => _tcodColorFromHex(value);

  /// Create an RGB color from HSV components.
  factory TcodColor.fromHsv({
    required double hue,
    required double saturation,
    required double value,
  }) {
    _requireFinite(hue, 'hue');
    _requireFinite(saturation, 'saturation');
    _requireFinite(value, 'value');
    return TcodColor.fromHex(
      _colorNativeCalls().fromHsv(
        hue: hue,
        saturation: saturation,
        value: value,
      ),
    );
  }

  // libtcod color palette values from libtcod_int.h.
  static const black = TcodColor(r: 0, g: 0, b: 0);
  static const darkestGrey = TcodColor(r: 31, g: 31, b: 31);
  static const darkerGrey = TcodColor(r: 63, g: 63, b: 63);
  static const darkGrey = TcodColor(r: 95, g: 95, b: 95);
  static const grey = TcodColor(r: 127, g: 127, b: 127);
  static const lightGrey = TcodColor(r: 159, g: 159, b: 159);
  static const lighterGrey = TcodColor(r: 191, g: 191, b: 191);
  static const lightestGrey = TcodColor(r: 223, g: 223, b: 223);
  static const white = TcodColor(r: 255, g: 255, b: 255);

  static const darkestSepia = TcodColor(r: 31, g: 24, b: 15);
  static const darkerSepia = TcodColor(r: 63, g: 50, b: 31);
  static const darkSepia = TcodColor(r: 94, g: 75, b: 47);
  static const sepia = TcodColor(r: 127, g: 101, b: 63);
  static const lightSepia = TcodColor(r: 158, g: 134, b: 100);
  static const lighterSepia = TcodColor(r: 191, g: 171, b: 143);
  static const lightestSepia = TcodColor(r: 222, g: 211, b: 195);

  static const desaturatedRed = TcodColor(r: 127, g: 63, b: 63);
  static const desaturatedFlame = TcodColor(r: 127, g: 79, b: 63);
  static const desaturatedOrange = TcodColor(r: 127, g: 95, b: 63);
  static const desaturatedAmber = TcodColor(r: 127, g: 111, b: 63);
  static const desaturatedYellow = TcodColor(r: 127, g: 127, b: 63);
  static const desaturatedLime = TcodColor(r: 111, g: 127, b: 63);
  static const desaturatedChartreuse = TcodColor(r: 95, g: 127, b: 63);
  static const desaturatedGreen = TcodColor(r: 63, g: 127, b: 63);
  static const desaturatedSea = TcodColor(r: 63, g: 127, b: 95);
  static const desaturatedTurquoise = TcodColor(r: 63, g: 127, b: 111);
  static const desaturatedCyan = TcodColor(r: 63, g: 127, b: 127);
  static const desaturatedSky = TcodColor(r: 63, g: 111, b: 127);
  static const desaturatedAzure = TcodColor(r: 63, g: 95, b: 127);
  static const desaturatedBlue = TcodColor(r: 63, g: 63, b: 127);
  static const desaturatedHan = TcodColor(r: 79, g: 63, b: 127);
  static const desaturatedViolet = TcodColor(r: 95, g: 63, b: 127);
  static const desaturatedPurple = TcodColor(r: 111, g: 63, b: 127);
  static const desaturatedFuchsia = TcodColor(r: 127, g: 63, b: 127);
  static const desaturatedMagenta = TcodColor(r: 127, g: 63, b: 111);
  static const desaturatedPink = TcodColor(r: 127, g: 63, b: 95);
  static const desaturatedCrimson = TcodColor(r: 127, g: 63, b: 79);

  static const lightestRed = TcodColor(r: 255, g: 191, b: 191);
  static const lightestFlame = TcodColor(r: 255, g: 207, b: 191);
  static const lightestOrange = TcodColor(r: 255, g: 223, b: 191);
  static const lightestAmber = TcodColor(r: 255, g: 239, b: 191);
  static const lightestYellow = TcodColor(r: 255, g: 255, b: 191);
  static const lightestLime = TcodColor(r: 239, g: 255, b: 191);
  static const lightestChartreuse = TcodColor(r: 223, g: 255, b: 191);
  static const lightestGreen = TcodColor(r: 191, g: 255, b: 191);
  static const lightestSea = TcodColor(r: 191, g: 255, b: 223);
  static const lightestTurquoise = TcodColor(r: 191, g: 255, b: 239);
  static const lightestCyan = TcodColor(r: 191, g: 255, b: 255);
  static const lightestSky = TcodColor(r: 191, g: 239, b: 255);
  static const lightestAzure = TcodColor(r: 191, g: 223, b: 255);
  static const lightestBlue = TcodColor(r: 191, g: 191, b: 255);
  static const lightestHan = TcodColor(r: 207, g: 191, b: 255);
  static const lightestViolet = TcodColor(r: 223, g: 191, b: 255);
  static const lightestPurple = TcodColor(r: 239, g: 191, b: 255);
  static const lightestFuchsia = TcodColor(r: 255, g: 191, b: 255);
  static const lightestMagenta = TcodColor(r: 255, g: 191, b: 239);
  static const lightestPink = TcodColor(r: 255, g: 191, b: 223);
  static const lightestCrimson = TcodColor(r: 255, g: 191, b: 207);

  static const lighterRed = TcodColor(r: 255, g: 127, b: 127);
  static const lighterFlame = TcodColor(r: 255, g: 159, b: 127);
  static const lighterOrange = TcodColor(r: 255, g: 191, b: 127);
  static const lighterAmber = TcodColor(r: 255, g: 223, b: 127);
  static const lighterYellow = TcodColor(r: 255, g: 255, b: 127);
  static const lighterLime = TcodColor(r: 223, g: 255, b: 127);
  static const lighterChartreuse = TcodColor(r: 191, g: 255, b: 127);
  static const lighterGreen = TcodColor(r: 127, g: 255, b: 127);
  static const lighterSea = TcodColor(r: 127, g: 255, b: 191);
  static const lighterTurquoise = TcodColor(r: 127, g: 255, b: 223);
  static const lighterCyan = TcodColor(r: 127, g: 255, b: 255);
  static const lighterSky = TcodColor(r: 127, g: 223, b: 255);
  static const lighterAzure = TcodColor(r: 127, g: 191, b: 255);
  static const lighterBlue = TcodColor(r: 127, g: 127, b: 255);
  static const lighterHan = TcodColor(r: 159, g: 127, b: 255);
  static const lighterViolet = TcodColor(r: 191, g: 127, b: 255);
  static const lighterPurple = TcodColor(r: 223, g: 127, b: 255);
  static const lighterFuchsia = TcodColor(r: 255, g: 127, b: 255);
  static const lighterMagenta = TcodColor(r: 255, g: 127, b: 223);
  static const lighterPink = TcodColor(r: 255, g: 127, b: 191);
  static const lighterCrimson = TcodColor(r: 255, g: 127, b: 159);

  static const lightRed = TcodColor(r: 255, g: 63, b: 63);
  static const lightFlame = TcodColor(r: 255, g: 111, b: 63);
  static const lightOrange = TcodColor(r: 255, g: 159, b: 63);
  static const lightAmber = TcodColor(r: 255, g: 207, b: 63);
  static const lightYellow = TcodColor(r: 255, g: 255, b: 63);
  static const lightLime = TcodColor(r: 207, g: 255, b: 63);
  static const lightChartreuse = TcodColor(r: 159, g: 255, b: 63);
  static const lightGreen = TcodColor(r: 63, g: 255, b: 63);
  static const lightSea = TcodColor(r: 63, g: 255, b: 159);
  static const lightTurquoise = TcodColor(r: 63, g: 255, b: 207);
  static const lightCyan = TcodColor(r: 63, g: 255, b: 255);
  static const lightSky = TcodColor(r: 63, g: 207, b: 255);
  static const lightAzure = TcodColor(r: 63, g: 159, b: 255);
  static const lightBlue = TcodColor(r: 63, g: 63, b: 255);
  static const lightHan = TcodColor(r: 111, g: 63, b: 255);
  static const lightViolet = TcodColor(r: 159, g: 63, b: 255);
  static const lightPurple = TcodColor(r: 207, g: 63, b: 255);
  static const lightFuchsia = TcodColor(r: 255, g: 63, b: 255);
  static const lightMagenta = TcodColor(r: 255, g: 63, b: 207);
  static const lightPink = TcodColor(r: 255, g: 63, b: 159);
  static const lightCrimson = TcodColor(r: 255, g: 63, b: 111);

  static const red = TcodColor(r: 255, g: 0, b: 0);
  static const flame = TcodColor(r: 255, g: 63, b: 0);
  static const orange = TcodColor(r: 255, g: 127, b: 0);
  static const amber = TcodColor(r: 255, g: 191, b: 0);
  static const yellow = TcodColor(r: 255, g: 255, b: 0);
  static const lime = TcodColor(r: 191, g: 255, b: 0);
  static const chartreuse = TcodColor(r: 127, g: 255, b: 0);
  static const green = TcodColor(r: 0, g: 255, b: 0);
  static const sea = TcodColor(r: 0, g: 255, b: 127);
  static const turquoise = TcodColor(r: 0, g: 255, b: 191);
  static const cyan = TcodColor(r: 0, g: 255, b: 255);
  static const sky = TcodColor(r: 0, g: 191, b: 255);
  static const azure = TcodColor(r: 0, g: 127, b: 255);
  static const blue = TcodColor(r: 0, g: 0, b: 255);
  static const han = TcodColor(r: 63, g: 0, b: 255);
  static const violet = TcodColor(r: 127, g: 0, b: 255);
  static const purple = TcodColor(r: 191, g: 0, b: 255);
  static const fuchsia = TcodColor(r: 255, g: 0, b: 255);
  static const magenta = TcodColor(r: 255, g: 0, b: 191);
  static const pink = TcodColor(r: 255, g: 0, b: 127);
  static const crimson = TcodColor(r: 255, g: 0, b: 63);

  static const darkRed = TcodColor(r: 191, g: 0, b: 0);
  static const darkFlame = TcodColor(r: 191, g: 47, b: 0);
  static const darkOrange = TcodColor(r: 191, g: 95, b: 0);
  static const darkAmber = TcodColor(r: 191, g: 143, b: 0);
  static const darkYellow = TcodColor(r: 191, g: 191, b: 0);
  static const darkLime = TcodColor(r: 143, g: 191, b: 0);
  static const darkChartreuse = TcodColor(r: 95, g: 191, b: 0);
  static const darkGreen = TcodColor(r: 0, g: 191, b: 0);
  static const darkSea = TcodColor(r: 0, g: 191, b: 95);
  static const darkTurquoise = TcodColor(r: 0, g: 191, b: 143);
  static const darkCyan = TcodColor(r: 0, g: 191, b: 191);
  static const darkSky = TcodColor(r: 0, g: 143, b: 191);
  static const darkAzure = TcodColor(r: 0, g: 95, b: 191);
  static const darkBlue = TcodColor(r: 0, g: 0, b: 191);
  static const darkHan = TcodColor(r: 47, g: 0, b: 191);
  static const darkViolet = TcodColor(r: 95, g: 0, b: 191);
  static const darkPurple = TcodColor(r: 143, g: 0, b: 191);
  static const darkFuchsia = TcodColor(r: 191, g: 0, b: 191);
  static const darkMagenta = TcodColor(r: 191, g: 0, b: 143);
  static const darkPink = TcodColor(r: 191, g: 0, b: 95);
  static const darkCrimson = TcodColor(r: 191, g: 0, b: 47);

  static const darkerRed = TcodColor(r: 127, g: 0, b: 0);
  static const darkerFlame = TcodColor(r: 127, g: 31, b: 0);
  static const darkerOrange = TcodColor(r: 127, g: 63, b: 0);
  static const darkerAmber = TcodColor(r: 127, g: 95, b: 0);
  static const darkerYellow = TcodColor(r: 127, g: 127, b: 0);
  static const darkerLime = TcodColor(r: 95, g: 127, b: 0);
  static const darkerChartreuse = TcodColor(r: 63, g: 127, b: 0);
  static const darkerGreen = TcodColor(r: 0, g: 127, b: 0);
  static const darkerSea = TcodColor(r: 0, g: 127, b: 63);
  static const darkerTurquoise = TcodColor(r: 0, g: 127, b: 95);
  static const darkerCyan = TcodColor(r: 0, g: 127, b: 127);
  static const darkerSky = TcodColor(r: 0, g: 95, b: 127);
  static const darkerAzure = TcodColor(r: 0, g: 63, b: 127);
  static const darkerBlue = TcodColor(r: 0, g: 0, b: 127);
  static const darkerHan = TcodColor(r: 31, g: 0, b: 127);
  static const darkerViolet = TcodColor(r: 63, g: 0, b: 127);
  static const darkerPurple = TcodColor(r: 95, g: 0, b: 127);
  static const darkerFuchsia = TcodColor(r: 127, g: 0, b: 127);
  static const darkerMagenta = TcodColor(r: 127, g: 0, b: 95);
  static const darkerPink = TcodColor(r: 127, g: 0, b: 63);
  static const darkerCrimson = TcodColor(r: 127, g: 0, b: 31);

  static const darkestRed = TcodColor(r: 63, g: 0, b: 0);
  static const darkestFlame = TcodColor(r: 63, g: 15, b: 0);
  static const darkestOrange = TcodColor(r: 63, g: 31, b: 0);
  static const darkestAmber = TcodColor(r: 63, g: 47, b: 0);
  static const darkestYellow = TcodColor(r: 63, g: 63, b: 0);
  static const darkestLime = TcodColor(r: 47, g: 63, b: 0);
  static const darkestChartreuse = TcodColor(r: 31, g: 63, b: 0);
  static const darkestGreen = TcodColor(r: 0, g: 63, b: 0);
  static const darkestSea = TcodColor(r: 0, g: 63, b: 31);
  static const darkestTurquoise = TcodColor(r: 0, g: 63, b: 47);
  static const darkestCyan = TcodColor(r: 0, g: 63, b: 63);
  static const darkestSky = TcodColor(r: 0, g: 47, b: 63);
  static const darkestAzure = TcodColor(r: 0, g: 31, b: 63);
  static const darkestBlue = TcodColor(r: 0, g: 0, b: 63);
  static const darkestHan = TcodColor(r: 15, g: 0, b: 63);
  static const darkestViolet = TcodColor(r: 31, g: 0, b: 63);
  static const darkestPurple = TcodColor(r: 47, g: 0, b: 63);
  static const darkestFuchsia = TcodColor(r: 63, g: 0, b: 63);
  static const darkestMagenta = TcodColor(r: 63, g: 0, b: 47);
  static const darkestPink = TcodColor(r: 63, g: 0, b: 31);
  static const darkestCrimson = TcodColor(r: 63, g: 0, b: 15);

  static const brass = TcodColor(r: 191, g: 151, b: 96);
  static const copper = TcodColor(r: 197, g: 136, b: 124);
  static const gold = TcodColor(r: 229, g: 191, b: 0);
  static const silver = TcodColor(r: 203, g: 203, b: 203);

  static const celadon = TcodColor(r: 172, g: 255, b: 175);
  static const peach = TcodColor(r: 255, g: 159, b: 127);

  final int r;
  final int g;
  final int b;

  /// Return this color as a packed `0xRRGGBB` integer.
  int get hexValue => tcodColorToHex(this);

  /// Return this color's HSV components.
  ({double hue, double saturation, double value}) get hsvValues {
    return _colorNativeCalls().hsvValues(hexValue);
  }

  /// Return this color's hue in degrees.
  double get hue => _colorNativeCalls().hue(hexValue);

  /// Return this color's saturation.
  double get saturation => _colorNativeCalls().saturation(hexValue);

  /// Return this color's value.
  double get value => _colorNativeCalls().value(hexValue);

  /// Return the saturated addition of this color and [other].
  TcodColor add(TcodColor other) {
    requireValidTcodColor(other, 'other');
    return TcodColor.fromHex(_colorNativeCalls().add(hexValue, other.hexValue));
  }

  /// Return the saturated subtraction of [other] from this color.
  TcodColor subtract(TcodColor other) {
    requireValidTcodColor(other, 'other');
    return TcodColor.fromHex(
      _colorNativeCalls().subtract(hexValue, other.hexValue),
    );
  }

  /// Return this color multiplied channel-wise by [other].
  TcodColor multiply(TcodColor other) {
    requireValidTcodColor(other, 'other');
    return TcodColor.fromHex(
      _colorNativeCalls().multiply(hexValue, other.hexValue),
    );
  }

  /// Return this color multiplied by scalar [value].
  TcodColor multiplyScalar(double value) {
    _requireFinite(value, 'value');
    return TcodColor.fromHex(
      _colorNativeCalls().multiplyScalar(hexValue, value),
    );
  }

  /// Return a linear interpolation from this color to [other].
  TcodColor lerp(TcodColor other, double coefficient) {
    requireValidTcodColor(other, 'other');
    _requireFinite(coefficient, 'coefficient');
    if (coefficient < 0 || coefficient > 1) {
      throw RangeError.range(coefficient, 0, 1, 'coefficient');
    }
    return TcodColor.fromHex(
      _colorNativeCalls().lerp(hexValue, other.hexValue, coefficient),
    );
  }

  /// Return a new color with HSV components replaced.
  TcodColor setHsv({
    required double hue,
    required double saturation,
    required double value,
  }) {
    _requireFinite(hue, 'hue');
    _requireFinite(saturation, 'saturation');
    _requireFinite(value, 'value');
    return TcodColor.fromHex(
      _colorNativeCalls().setHsv(
        hexValue,
        hue: hue,
        saturation: saturation,
        value: value,
      ),
    );
  }

  /// Return a new color with its hue replaced.
  TcodColor setHue(double hue) {
    _requireFinite(hue, 'hue');
    return TcodColor.fromHex(_colorNativeCalls().setHue(hexValue, hue));
  }

  /// Return a new color with its saturation replaced.
  TcodColor setSaturation(double saturation) {
    _requireFinite(saturation, 'saturation');
    return TcodColor.fromHex(
      _colorNativeCalls().setSaturation(hexValue, saturation),
    );
  }

  /// Return a new color with its value replaced.
  TcodColor setValue(double value) {
    _requireFinite(value, 'value');
    return TcodColor.fromHex(_colorNativeCalls().setValue(hexValue, value));
  }

  /// Return a new color with hue shifted by [shift] degrees.
  TcodColor shiftHue(double shift) {
    _requireFinite(shift, 'shift');
    return TcodColor.fromHex(_colorNativeCalls().shiftHue(hexValue, shift));
  }

  /// Return a new color with saturation and value scaled.
  TcodColor scaleHsv({
    required double saturationCoefficient,
    required double valueCoefficient,
  }) {
    _requireFinite(saturationCoefficient, 'saturationCoefficient');
    _requireFinite(valueCoefficient, 'valueCoefficient');
    return TcodColor.fromHex(
      _colorNativeCalls().scaleHsv(
        hexValue,
        saturationCoefficient: saturationCoefficient,
        valueCoefficient: valueCoefficient,
      ),
    );
  }

  /// Generate an interpolated gradient from keyed [colors] and [indexes].
  static List<TcodColor> generateMap({
    required List<TcodColor> colors,
    required List<int> indexes,
  }) {
    _requireValidColorMapInputs(colors: colors, indexes: indexes);
    final hexColors = <int>[
      for (final color in colors) tcodColorToHex(color, name: 'colors'),
    ];
    return _colorNativeCalls()
        .generateMap(colors: hexColors, indexes: indexes)
        .map(TcodColor.fromHex)
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) {
    return other is TcodColor && other.r == r && other.g == g && other.b == b;
  }

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => 'TcodColor(r: $r, g: $g, b: $b)';
}

/// Immutable RGBA color value used by native pixel APIs.
final class TcodRgbaColor {
  /// Create an RGBA color value from 8-bit channels.
  const TcodRgbaColor({
    required this.r,
    required this.g,
    required this.b,
    this.a = _maxChannel,
  }) : assert(r >= _minChannel && r <= _maxChannel),
       assert(g >= _minChannel && g <= _maxChannel),
       assert(b >= _minChannel && b <= _maxChannel),
       assert(a >= _minChannel && a <= _maxChannel);

  const TcodRgbaColor._unchecked({
    required this.r,
    required this.g,
    required this.b,
    required this.a,
  });

  /// Create an RGBA color from an RGB [color] and optional alpha [a].
  factory TcodRgbaColor.fromColor(TcodColor color, {int a = _maxChannel}) {
    requireValidTcodColor(color, 'color');
    _requireValidChannel(a, 'a');
    return TcodRgbaColor._unchecked(r: color.r, g: color.g, b: color.b, a: a);
  }

  final int r;
  final int g;
  final int b;
  final int a;

  /// Return [source] blended onto this destination color.
  TcodRgbaColor alphaBlend(TcodRgbaColor source) {
    requireValidTcodRgbaColor(this, 'destination');
    requireValidTcodRgbaColor(source, 'source');
    final blended = _alphaBlend(
      destination: (r: r, g: g, b: b, a: a),
      source: (r: source.r, g: source.g, b: source.b, a: source.a),
    );
    return TcodRgbaColor._unchecked(
      r: blended.r,
      g: blended.g,
      b: blended.b,
      a: blended.a,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TcodRgbaColor &&
        other.r == r &&
        other.g == g &&
        other.b == b &&
        other.a == a;
  }

  @override
  int get hashCode => Object.hash(r, g, b, a);

  @override
  String toString() => 'TcodRgbaColor(r: $r, g: $g, b: $b, a: $a)';
}

({int r, int g, int b, int a}) _alphaBlend({
  required ({int r, int g, int b, int a}) destination,
  required ({int r, int g, int b, int a}) source,
}) {
  final outA = source.a + destination.a * (255 - source.a) ~/ 255;
  if (outA == 0) {
    return (r: 0, g: 0, b: 0, a: 0);
  }

  return (
    r: _alphaBlendChannel(
      destination.r,
      destination.a,
      source.r,
      source.a,
      outA,
    ),
    g: _alphaBlendChannel(
      destination.g,
      destination.a,
      source.g,
      source.a,
      outA,
    ),
    b: _alphaBlendChannel(
      destination.b,
      destination.a,
      source.b,
      source.a,
      outA,
    ),
    a: outA,
  );
}

int _alphaBlendChannel(
  int destinationChannel,
  int destinationAlpha,
  int sourceChannel,
  int sourceAlpha,
  int outAlpha,
) {
  return (sourceChannel * sourceAlpha +
          destinationChannel * destinationAlpha * (255 - sourceAlpha) ~/ 255) ~/
      outAlpha;
}

const int _minChannel = 0;
const int _maxChannel = 255;
const int _maxHexColor = 0xFFFFFF;

TcodColorNativeCalls Function() _colorNativeCallsFactory =
    TcodColorNativeCalls.forDefaultRuntime;

TcodColorNativeCalls _colorNativeCalls() => _colorNativeCallsFactory();

TcodColor _tcodColorFromHex(int value) {
  if (value < 0 || value > _maxHexColor) {
    throw RangeError.range(value, 0x000000, _maxHexColor, 'value');
  }

  return TcodColor._unchecked(
    r: (value >> 16) & _maxChannel,
    g: (value >> 8) & _maxChannel,
    b: value & _maxChannel,
  );
}

int tcodColorToHex(TcodColor color, {String name = 'color'}) {
  requireValidTcodColor(color, name);
  return (color.r << 16) | (color.g << 8) | color.b;
}

void requireValidTcodColor(TcodColor color, String name) {
  _requireValidChannel(color.r, '$name.r');
  _requireValidChannel(color.g, '$name.g');
  _requireValidChannel(color.b, '$name.b');
}

void requireValidOptionalTcodColor(TcodColor? color, String name) {
  if (color == null) {
    return;
  }

  requireValidTcodColor(color, name);
}

void requireValidTcodRgbaColor(TcodRgbaColor color, String name) {
  _requireValidChannel(color.r, '$name.r');
  _requireValidChannel(color.g, '$name.g');
  _requireValidChannel(color.b, '$name.b');
  _requireValidChannel(color.a, '$name.a');
}

TcodColor createUncheckedTcodColorForTest({
  required int r,
  required int g,
  required int b,
}) => TcodColor._unchecked(r: r, g: g, b: b);

TcodRgbaColor createUncheckedTcodRgbaColorForTest({
  required int r,
  required int g,
  required int b,
  required int a,
}) => TcodRgbaColor._unchecked(r: r, g: g, b: b, a: a);

void _requireValidChannel(int value, String name) {
  if (value < _minChannel || value > _maxChannel) {
    throw RangeError.range(value, _minChannel, _maxChannel, name);
  }
}

void _requireFinite(double value, String name) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, name, 'must be finite');
  }
}

void _requireValidColorMapInputs({
  required List<TcodColor> colors,
  required List<int> indexes,
}) {
  if (colors.length < 2) {
    throw RangeError.range(colors.length, 2, null, 'colors.length');
  }
  if (colors.length != indexes.length) {
    throw ArgumentError.value(
      indexes.length,
      'indexes.length',
      'must match colors.length',
    );
  }
  if (indexes.first != 0) {
    throw RangeError.range(indexes.first, 0, 0, 'indexes.first');
  }
  var previous = indexes.first;
  for (var i = 1; i < indexes.length; i++) {
    final index = indexes[i];
    if (index <= previous) {
      throw RangeError.range(index, previous + 1, null, 'indexes[$i]');
    }
    previous = index;
  }
  for (var i = 0; i < colors.length; i++) {
    requireValidTcodColor(colors[i], 'colors[$i]');
  }
}

void debugSetTcodColorNativeCallsFactoryForTest(
  TcodColorNativeCalls Function() factory,
) {
  _colorNativeCallsFactory = factory;
}

void debugResetTcodColorNativeCallsFactoryForTest() {
  _colorNativeCallsFactory = TcodColorNativeCalls.forDefaultRuntime;
}
