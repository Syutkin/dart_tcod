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
