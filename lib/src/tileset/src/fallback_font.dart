import 'dart:io';

import '../../runtime/src/tcod_exception.dart';
import 'platform/fallback_font_linux.dart' as linux;
import 'platform/fallback_font_macos.dart' as macos;
import 'platform/fallback_font_windows.dart' as windows;

/// Resolve each candidate only if the previous font could not be loaded.
Iterable<String> fallbackFontPaths({
  String? family,
  String? path,
  String? Function(String?) lookup = _systemFont,
}) sync* {
  final name = family?.trim() ?? 'monospace';
  if (name.isEmpty || name.contains('\x00')) {
    throw ArgumentError.value(family, 'family', 'Expected a font family.');
  }
  if (path != null) {
    if (path.trim().isEmpty || path.contains('\x00')) {
      throw ArgumentError.value(path, 'path', 'Expected a font file path.');
    }
    yield path;
  }

  String? matched;
  for (final request in [if (name.toLowerCase() != 'monospace') name, null]) {
    final String? file;
    try {
      file = lookup(request);
    } on TcodException {
      // A failed family lookup still permits the platform default.
      continue;
    }
    if (file == null || file == path || file == matched) continue;
    matched = file;
    yield file;
  }
}

String? _systemFont(String? family) => switch (Platform.operatingSystem) {
  'linux' => linux.resolve(family),
  'macos' => macos.resolve(family),
  'windows' => windows.resolve(family),
  _ => null,
};
