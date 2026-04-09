import 'tcod_renderer_type.dart';

/// Immutable public configuration for creating a libtcod rendering context.
final class TcodContextOptions {
  /// Create rendering options for a console grid of [columns] by [rows].
  TcodContextOptions({
    required this.columns,
    required this.rows,
    this.windowTitle = 'dart_tcod',
    this.vsync = true,
    this.renderer = TcodRendererType.sdl2,
    this.windowPosition,
    this.pixelSize,
  }) {
    _requirePositive(columns, 'columns');
    _requirePositive(rows, 'rows');
  }

  static const Object _unset = Object();

  final int columns;
  final int rows;
  final String windowTitle;
  final bool vsync;
  final TcodRendererType renderer;
  final ({int x, int y})? windowPosition;
  final ({int width, int height})? pixelSize;

  /// Return a copy of these options with selected values replaced.
  TcodContextOptions copyWith({
    int? columns,
    int? rows,
    String? windowTitle,
    bool? vsync,
    TcodRendererType? renderer,
    Object? windowPosition = _unset,
    Object? pixelSize = _unset,
  }) {
    return TcodContextOptions(
      columns: columns ?? this.columns,
      rows: rows ?? this.rows,
      windowTitle: windowTitle ?? this.windowTitle,
      vsync: vsync ?? this.vsync,
      renderer: renderer ?? this.renderer,
      windowPosition: identical(windowPosition, _unset)
          ? this.windowPosition
          : windowPosition as ({int x, int y})?,
      pixelSize: identical(pixelSize, _unset)
          ? this.pixelSize
          : pixelSize as ({int width, int height})?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TcodContextOptions &&
            other.columns == columns &&
            other.rows == rows &&
            other.windowTitle == windowTitle &&
            other.vsync == vsync &&
            other.renderer == renderer &&
            other.windowPosition == windowPosition &&
            other.pixelSize == pixelSize;
  }

  @override
  int get hashCode => Object.hash(
    columns,
    rows,
    windowTitle,
    vsync,
    renderer,
    windowPosition,
    pixelSize,
  );

  @override
  String toString() {
    return 'TcodContextOptions('
        'columns: $columns, '
        'rows: $rows, '
        'windowTitle: $windowTitle, '
        'vsync: $vsync, '
        'renderer: $renderer, '
        'windowPosition: $windowPosition, '
        'pixelSize: $pixelSize'
        ')';
  }
}

void _requirePositive(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}
