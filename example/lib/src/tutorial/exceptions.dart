final class Impossible implements Exception {
  const Impossible(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}

final class QuitWithoutSaving implements Exception {
  const QuitWithoutSaving();
}
