import '../../bindings/tcod.g.dart' as bindings;

/// Public text alignment values supported by libtcod console printing.
enum TcodTextAlignment {
  left(0),
  right(1),
  center(2);

  const TcodTextAlignment(this.value);

  final int value;
}

/// Public background blending flags supported by libtcod console drawing.
enum TcodBackgroundFlag {
  none(0),
  set(1),
  multiply(2),
  lighten(3),
  darken(4),
  screen(5),
  colorDodge(6),
  colorBurn(7),
  add(8),
  addAlpha(9),
  burn(10),
  overlay(11),
  alpha(12),
  defaultFlag(13);

  const TcodBackgroundFlag(this.value);

  final int value;
}

extension TcodTextAlignmentBindings on TcodTextAlignment {
  bindings.TCOD_alignment_t get nativeValue =>
      bindings.TCOD_alignment_t.fromValue(value);
}

extension TcodBackgroundFlagBindings on TcodBackgroundFlag {
  bindings.TCOD_bkgnd_flag_t get nativeValue =>
      bindings.TCOD_bkgnd_flag_t.fromValue(value);
}

/// Unicode codepoints used to draw a decorated console frame.
///
/// Values are stored in the same order as libtcod's `decoration[9]`:
///
/// ```text
/// 0 1 2
/// 3 4 5
/// 6 7 8
/// ```
final class TcodFrameDecoration {
  /// Create a frame decoration from explicit Unicode codepoints.
  TcodFrameDecoration({
    required this.topLeft,
    required this.top,
    required this.topRight,
    required this.left,
    required this.fill,
    required this.right,
    required this.bottomLeft,
    required this.bottom,
    required this.bottomRight,
  }) {
    for (final codePoint in codePoints) {
      _requireNonNegativeCodePoint(codePoint);
    }
  }

  /// Create a frame decoration from 9 Unicode codepoints in libtcod order.
  factory TcodFrameDecoration.fromString(String decoration) {
    final codePoints = decoration.runes.toList(growable: false);
    if (codePoints.length != 9) {
      throw ArgumentError.value(
        decoration,
        'decoration',
        'must contain exactly 9 Unicode codepoints.',
      );
    }
    return TcodFrameDecoration(
      topLeft: codePoints[0],
      top: codePoints[1],
      topRight: codePoints[2],
      left: codePoints[3],
      fill: codePoints[4],
      right: codePoints[5],
      bottomLeft: codePoints[6],
      bottom: codePoints[7],
      bottomRight: codePoints[8],
    );
  }

  const TcodFrameDecoration._unchecked({
    required this.topLeft,
    required this.top,
    required this.topRight,
    required this.left,
    required this.fill,
    required this.right,
    required this.bottomLeft,
    required this.bottom,
    required this.bottomRight,
  });

  /// The single-pipe frame style used by libtcod when decoration is null.
  static const singlePipe = TcodFrameDecoration._unchecked(
    topLeft: 0x250C,
    top: 0x2500,
    topRight: 0x2510,
    left: 0x2502,
    fill: 0x20,
    right: 0x2502,
    bottomLeft: 0x2514,
    bottom: 0x2500,
    bottomRight: 0x2518,
  );

  /// A double-line frame style.
  static const doublePipe = TcodFrameDecoration._unchecked(
    topLeft: 0x2554,
    top: 0x2550,
    topRight: 0x2557,
    left: 0x2551,
    fill: 0x20,
    right: 0x2551,
    bottomLeft: 0x255A,
    bottom: 0x2550,
    bottomRight: 0x255D,
  );

  final int topLeft;
  final int top;
  final int topRight;
  final int left;
  final int fill;
  final int right;
  final int bottomLeft;
  final int bottom;
  final int bottomRight;

  /// Return this decoration in libtcod's native `decoration[9]` order.
  List<int> get codePoints => <int>[
    topLeft,
    top,
    topRight,
    left,
    fill,
    right,
    bottomLeft,
    bottom,
    bottomRight,
  ];
}

void _requireNonNegativeCodePoint(int codePoint) {
  if (codePoint < 0) {
    throw RangeError.range(codePoint, 0, null, 'codePoint');
  }
}
