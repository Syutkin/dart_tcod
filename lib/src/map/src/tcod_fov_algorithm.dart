import '../../bindings/tcod.g.dart' as bindings;

/// Public field-of-view algorithms supported by libtcod maps.
enum TcodFovAlgorithm {
  basic(0),
  diamond(1),
  shadow(2),
  permissive0(3),
  permissive1(4),
  permissive2(5),
  permissive3(6),
  permissive4(7),
  permissive5(8),
  permissive6(9),
  permissive7(10),
  permissive8(11),
  restrictive(12),
  symmetricShadowcast(13);

  const TcodFovAlgorithm(this.value);

  final int value;
}

extension TcodFovAlgorithmBindings on TcodFovAlgorithm {
  bindings.TCOD_fov_algorithm_t get nativeValue =>
      bindings.TCOD_fov_algorithm_t.fromValue(value);
}
