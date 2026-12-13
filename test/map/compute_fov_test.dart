import 'package:dart_tcod/dart_tcod.dart';
import 'package:test/test.dart';

void main() {
  test('computeFov rejects empty and ragged transparency grids', () {
    const origin = (x: 0, y: 0);
    expect(() => computeFov([], origin), throwsArgumentError);
    expect(() => computeFov([[]], origin), throwsArgumentError);
    expect(
      () => computeFov([
        [true, false],
        [false],
      ], origin),
      throwsArgumentError,
    );
  });

  test('computeFov validates origin indices and radius', () {
    const transparency = [
      [true],
      [true],
    ];
    expect(
      () => computeFov(transparency, (x: 2, y: 0)),
      throwsA(isA<RangeError>().having((error) => error.name, 'name', 'x')),
    );
    expect(
      () => computeFov(transparency, (x: 0, y: 1)),
      throwsA(isA<RangeError>().having((error) => error.name, 'name', 'y')),
    );
    expect(
      () => computeFov(transparency, (x: 0, y: 0), maxRadius: -1),
      throwsA(
        isA<RangeError>().having((error) => error.name, 'name', 'maxRadius'),
      ),
    );
  });
}
