import 'package:test/test.dart';

import '../../bin/main.dart' as app;

void main() {
  test('tileset relative path resolves to the repo-local PNG path', () {
    final path = Uri.parse(
      'file:///workspace/dart-tcod/example/bin/main.dart',
    ).resolve(app.tilesetRelativePath).toFilePath();

    expect(
      path,
      '/workspace/dart-tcod/libtcod/data/fonts/terminal8x8_gs_ro.png',
    );
  });
}
