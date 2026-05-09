/// Base exception type for `dart_tcod`.
class TcodException implements Exception {
  /// Create a base package exception with a human-readable [message].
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
  /// Create an exception describing a native library load failure.
  const TcodLoadException(
    super.message, {
    super.cause,
    super.attemptedSources,
    this.attemptedSourceDescriptions = const <String>[],
    this.attemptedFailureDescriptions = const <String>[],
  });

  /// Human-readable descriptions for [attemptedSources].
  ///
  /// These descriptions include the loader stage that produced each attempted
  /// source, such as a bundled asset or system fallback name.
  final List<String> attemptedSourceDescriptions;

  /// Human-readable failure details for each failed source attempt.
  ///
  /// These descriptions preserve OS loader messages for earlier attempts even
  /// when a later fallback attempt produces the final [cause].
  final List<String> attemptedFailureDescriptions;

  @override
  String toString() {
    final buffer = StringBuffer('TcodLoadException: $message');

    if (attemptedSourceDescriptions.isNotEmpty) {
      buffer.write(' Attempted: ${attemptedSourceDescriptions.join(', ')}.');
    } else if (attemptedSources.isNotEmpty) {
      buffer.write(' Attempted: ${attemptedSources.join(', ')}.');
    }
    if (attemptedFailureDescriptions.isNotEmpty) {
      buffer.write(' Failures: ${attemptedFailureDescriptions.join(' | ')}.');
    }
    if (cause != null) {
      buffer.write(' Cause: $cause.');
    }

    return buffer.toString();
  }
}

/// Exception thrown when a wrapper is used after it has been disposed.
final class TcodDisposedException extends TcodException {
  /// Create an exception for a disposed [resourceType].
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

/// Exception thrown when a native libtcod call reports a runtime failure.
final class TcodNativeException extends TcodException {
  /// Create an exception describing a failed native libtcod call.
  TcodNativeException({
    required this.operation,
    required this.nativeSymbol,
    this.errorCode,
    this.nativeMessage,
    String? fallbackMessage,
  }) : super(
         _buildMessage(
           operation: operation,
           nativeSymbol: nativeSymbol,
           errorCode: errorCode,
           nativeMessage: nativeMessage,
           fallbackMessage: fallbackMessage,
         ),
       );

  final String operation;
  final String nativeSymbol;
  final int? errorCode;
  final String? nativeMessage;

  static String _buildMessage({
    required String operation,
    required String nativeSymbol,
    required int? errorCode,
    required String? nativeMessage,
    required String? fallbackMessage,
  }) {
    final buffer = StringBuffer(
      'Native libtcod call failed during $operation ($nativeSymbol)',
    );
    if (errorCode != null) {
      buffer.write(' with error code $errorCode');
    }
    buffer.write('.');

    final normalizedMessage = nativeMessage?.trim();
    if (normalizedMessage != null && normalizedMessage.isNotEmpty) {
      buffer.write(' $normalizedMessage');
      return buffer.toString();
    }

    final normalizedFallback = fallbackMessage?.trim();
    if (normalizedFallback != null && normalizedFallback.isNotEmpty) {
      buffer.write(' $normalizedFallback');
    }
    return buffer.toString();
  }

  @override
  String toString() => 'TcodNativeException: $message';
}
