import 'package:dart_tcod/src/bindings/tcod.g.dart' as bindings;
import 'package:dart_tcod/src/console/src/tcod_console_options.dart';
import 'package:test/test.dart';

void main() {
  group('console option enums', () {
    test('TcodTextAlignment maps 1:1 to libtcod alignment values', () {
      expect(TcodTextAlignment.left.value, 0);
      expect(TcodTextAlignment.right.value, 1);
      expect(TcodTextAlignment.center.value, 2);
      expect(
        TcodTextAlignment.left.nativeValue,
        bindings.TCOD_alignment_t.TCOD_LEFT,
      );
      expect(
        TcodTextAlignment.right.nativeValue,
        bindings.TCOD_alignment_t.TCOD_RIGHT,
      );
      expect(
        TcodTextAlignment.center.nativeValue,
        bindings.TCOD_alignment_t.TCOD_CENTER,
      );
    });

    test('TcodBackgroundFlag maps 1:1 to libtcod background flags', () {
      expect(TcodBackgroundFlag.none.value, 0);
      expect(TcodBackgroundFlag.set.value, 1);
      expect(TcodBackgroundFlag.overlay.value, 11);
      expect(TcodBackgroundFlag.alpha.value, 12);
      expect(TcodBackgroundFlag.defaultFlag.value, 13);
      expect(
        TcodBackgroundFlag.overlay.nativeValue,
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_OVERLAY,
      );
      expect(
        TcodBackgroundFlag.defaultFlag.nativeValue,
        bindings.TCOD_bkgnd_flag_t.TCOD_BKGND_DEFAULT,
      );
    });
  });
}
