import '../bin/dart_tcod_example.dart' as example_app;
import 'package:test/test.dart';

void main() {
  test('example tileset relative path resolves to the repo-local PNG path', () {
    final path = Uri.parse(
      'file:///workspace/dart-tcod/example/bin/dart_tcod_example.dart',
    ).resolve(example_app.exampleTilesetRelativePath).toFilePath();

    expect(
      path,
      '/workspace/dart-tcod/libtcod/data/fonts/terminal8x8_gs_ro.png',
    );
  });
}
