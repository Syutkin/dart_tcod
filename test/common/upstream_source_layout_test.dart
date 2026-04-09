import 'package:dart_tcod/src/common/common.dart';
import 'package:test/test.dart';

void main() {
  group('upstream source layout', () {
    test('uses the local libtcod checkout for headers and docs', () {
      expect(upstreamSourceRootDirectory, 'libtcod');
      expect(upstreamHeadersRootRelativePath, 'libtcod/src/libtcod');
      expect(upstreamDocsRootRelativePath, 'libtcod/docs');
      expect(
        upstreamUmbrellaHeaderRelativePath,
        'libtcod/src/libtcod/libtcod.h',
      );
      expect(upstreamTopLevelHeaderRelativePath, 'libtcod/src/libtcod.h');
    });
  });
}
