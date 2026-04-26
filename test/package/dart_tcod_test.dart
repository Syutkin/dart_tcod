import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('dart_tcod package', () {
    test('can be imported', () {
      expect(TcodContext, isNotNull);
      expect(TcodConsole, isNotNull);
      expect(TcodMap, isNotNull);
      expect(TcodFovAlgorithm, isNotNull);
      expect(TcodLine, isNotNull);
      expect(TcodTileset, isNotNull);
    });
  });
}
