import '../../console/console.dart';

/// Viewport options used when presenting a console to a context.
final class TcodViewportOptions {
  /// Create viewport options for [TcodContext.present].
  const TcodViewportOptions({
    this.keepAspect = false,
    this.integerScaling = false,
    this.clearColor = const TcodColor(r: 0, g: 0, b: 0),
    this.alignX = 0.5,
    this.alignY = 0.5,
  });

  /// Keep tiles square when scaling and letterbox unused screen space.
  final bool keepAspect;

  /// Scale the console by integer increments.
  final bool integerScaling;

  /// Screen clear color used before rendering the console.
  final TcodColor clearColor;

  /// Horizontal alignment when the console is letterboxed.
  final double alignX;

  /// Vertical alignment when the console is letterboxed.
  final double alignY;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TcodViewportOptions &&
            other.keepAspect == keepAspect &&
            other.integerScaling == integerScaling &&
            other.clearColor == clearColor &&
            other.alignX == alignX &&
            other.alignY == alignY;
  }

  @override
  int get hashCode =>
      Object.hash(keepAspect, integerScaling, clearColor, alignX, alignY);

  @override
  String toString() {
    return 'TcodViewportOptions('
        'keepAspect: $keepAspect, '
        'integerScaling: $integerScaling, '
        'clearColor: $clearColor, '
        'alignX: $alignX, '
        'alignY: $alignY'
        ')';
  }
}
