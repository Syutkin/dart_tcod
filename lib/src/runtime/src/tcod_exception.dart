/// Base exception type for `dart_tcod`.
class TcodException implements Exception {
  const TcodException(
    this.message, {
    this.cause,
    this.attemptedSources = const <String>[],
  });

  final String message;
  final Object? cause;
  final List<String> attemptedSources;

  @override
  String toString() {
    final buffer = StringBuffer('TcodException: $message');

    if (attemptedSources.isNotEmpty) {
      buffer.write(' Attempted: ${attemptedSources.join(', ')}.');
    }
    if (cause != null) {
      buffer.write(' Cause: $cause.');
    }

    return buffer.toString();
  }
}

/// Exception thrown when the native `libtcod` library could not be loaded.
final class TcodLoadException extends TcodException {
  const TcodLoadException(
    super.message, {
    super.cause,
    super.attemptedSources,
  });

  @override
  String toString() {
    final buffer = StringBuffer('TcodLoadException: $message');

    if (attemptedSources.isNotEmpty) {
      buffer.write(' Attempted: ${attemptedSources.join(', ')}.');
    }
    if (cause != null) {
      buffer.write(' Cause: $cause.');
    }

    return buffer.toString();
  }
}
