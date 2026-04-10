extension SingleCharCodePoint on String {
  int get codePoint {
    if (runes.length != 1) {
      throw ArgumentError.value(this, 'this', 'Expected a single character.');
    }

    return runes.single;
  }
}
