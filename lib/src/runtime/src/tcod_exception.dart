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
  const TcodLoadException(super.message, {super.cause, super.attemptedSources});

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

/// Exception thrown when a wrapper is used after it has been disposed.
final class TcodDisposedException extends TcodException {
  TcodDisposedException(this.resourceType, {this.operation})
    : super(_buildMessage(resourceType, operation: operation));

  final String resourceType;
  final String? operation;

  static String _buildMessage(String resourceType, {String? operation}) {
    final normalizedOperation = operation?.trim();
    if (normalizedOperation == null || normalizedOperation.isEmpty) {
      return '$resourceType has already been disposed.';
    }

    return '$resourceType has already been disposed and cannot perform '
        '$normalizedOperation.';
  }

  @override
  String toString() => 'TcodDisposedException: $message';
}
