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

  final int r;
  final int g;
  final int b;

  /// Return this color as a packed `0xRRGGBB` integer.
  int get hexValue => tcodColorToHex(this);

  @override
  bool operator ==(Object other) {
    return other is TcodColor && other.r == r && other.g == g && other.b == b;
  }

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => 'TcodColor(r: $r, g: $g, b: $b)';
}

const int _minChannel = 0;
const int _maxChannel = 255;
const int _maxHexColor = 0xFFFFFF;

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

TcodColor createUncheckedTcodColorForTest({
  required int r,
  required int g,
  required int b,
}) => TcodColor._unchecked(r: r, g: g, b: b);

void _requireValidChannel(int value, String name) {
  if (value < _minChannel || value > _maxChannel) {
    throw RangeError.range(value, _minChannel, _maxChannel, name);
  }
}
