import 'tcod_renderer_type.dart';

/// Immutable public configuration for creating a libtcod rendering context.
final class TcodContextOptions {
  /// Create rendering options for a console grid of [columns] by [rows].
  TcodContextOptions({
    required this.columns,
    required this.rows,
    this.windowTitle = 'dart_tcod',
    this.vsync = true,
    this.renderer = TcodRendererType.sdl,
    this.windowPosition,
    this.pixelSize,
    this.resizable = false,
    this.fullscreen = false,
    this.highPixelDensity = false,
    this.borderless = false,
    this.hidden = false,
    this.inputGrabbed = false,
    this.maximized = false,
    this.minimized = false,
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
  final bool resizable;
  final bool fullscreen;
  final bool highPixelDensity;
  final bool borderless;
  final bool hidden;
  final bool inputGrabbed;
  final bool maximized;
  final bool minimized;

  /// Return a copy of these options with selected values replaced.
  TcodContextOptions copyWith({
    int? columns,
    int? rows,
    String? windowTitle,
    bool? vsync,
    TcodRendererType? renderer,
    Object? windowPosition = _unset,
    Object? pixelSize = _unset,
    bool? resizable,
    bool? fullscreen,
    bool? highPixelDensity,
    bool? borderless,
    bool? hidden,
    bool? inputGrabbed,
    bool? maximized,
    bool? minimized,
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
      resizable: resizable ?? this.resizable,
      fullscreen: fullscreen ?? this.fullscreen,
      highPixelDensity: highPixelDensity ?? this.highPixelDensity,
      borderless: borderless ?? this.borderless,
      hidden: hidden ?? this.hidden,
      inputGrabbed: inputGrabbed ?? this.inputGrabbed,
      maximized: maximized ?? this.maximized,
      minimized: minimized ?? this.minimized,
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
            other.pixelSize == pixelSize &&
            other.resizable == resizable &&
            other.fullscreen == fullscreen &&
            other.highPixelDensity == highPixelDensity &&
            other.borderless == borderless &&
            other.hidden == hidden &&
            other.inputGrabbed == inputGrabbed &&
            other.maximized == maximized &&
            other.minimized == minimized;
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
    resizable,
    fullscreen,
    highPixelDensity,
    borderless,
    hidden,
    inputGrabbed,
    maximized,
    minimized,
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
        'pixelSize: $pixelSize, '
        'resizable: $resizable, '
        'fullscreen: $fullscreen, '
        'highPixelDensity: $highPixelDensity, '
        'borderless: $borderless, '
        'hidden: $hidden, '
        'inputGrabbed: $inputGrabbed, '
        'maximized: $maximized, '
        'minimized: $minimized'
        ')';
  }
}

void _requirePositive(int value, String name) {
  if (value <= 0) {
    throw RangeError.range(value, 1, null, name);
  }
}
