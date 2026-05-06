import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  group('TcodViewportOptions', () {
    test('defaults match libtcod viewport defaults used by the wrapper', () {
      const options = TcodViewportOptions();

      expect(options.keepAspect, isFalse);
      expect(options.integerScaling, isFalse);
      expect(options.clearColor, const TcodColor(r: 0, g: 0, b: 0));
      expect(options.alignX, 0.5);
      expect(options.alignY, 0.5);
    });

    test('custom values are preserved', () {
      const options = TcodViewportOptions(
        keepAspect: true,
        integerScaling: true,
        clearColor: TcodColor(r: 12, g: 34, b: 56),
        alignX: 0,
        alignY: 1,
      );

      expect(options.keepAspect, isTrue);
      expect(options.integerScaling, isTrue);
      expect(options.clearColor, const TcodColor(r: 12, g: 34, b: 56));
      expect(options.alignX, 0);
      expect(options.alignY, 1);
    });

    test('equality, hashCode, and toString include all fields', () {
      const first = TcodViewportOptions(
        keepAspect: true,
        integerScaling: true,
        clearColor: TcodColor(r: 1, g: 2, b: 3),
        alignX: 0.25,
        alignY: 0.75,
      );
      const second = TcodViewportOptions(
        keepAspect: true,
        integerScaling: true,
        clearColor: TcodColor(r: 1, g: 2, b: 3),
        alignX: 0.25,
        alignY: 0.75,
      );
      const changed = TcodViewportOptions(
        keepAspect: true,
        integerScaling: false,
        clearColor: TcodColor(r: 1, g: 2, b: 3),
        alignX: 0.25,
        alignY: 0.75,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(changed));
      expect(first.toString(), contains('integerScaling: true'));
      expect(first.toString(), contains('alignY: 0.75'));
    });
  });
}
