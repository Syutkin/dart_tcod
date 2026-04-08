import 'dart:ffi';

import 'package:dart_tcod/src/bindings/tcod.g.dart';
import 'package:test/test.dart';

void main() {
  group('raw bindings', () {
    test('generated raw namespace can be imported internally', () {
      final bindings = TcodBindings.fromLookup(
        <T extends NativeType>(_) => throw UnsupportedError('lookup not used'),
      );

      expect(bindings, isA<TcodBindings>());
      expect(TCOD_Error.TCOD_E_OK.value, 0);
      expect(TCOD_Error.fromValue(1), TCOD_Error.TCOD_E_WARN);
    });
  });
}
