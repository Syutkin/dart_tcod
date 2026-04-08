/// Immutable RGB color value used by the first public draw API.
final class TcodColor {
  const TcodColor({required this.r, required this.g, required this.b});

  final int r;
  final int g;
  final int b;

  @override
  bool operator ==(Object other) {
    return other is TcodColor && other.r == r && other.g == g && other.b == b;
  }

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => 'TcodColor(r: $r, g: $g, b: $b)';
}
