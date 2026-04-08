import 'dart:io';

const int exampleConsoleColumns = 16;
const int exampleConsoleRows = 16;
const Duration exampleFramePause = Duration(seconds: 2);
const String exampleTilesetRelativePath =
    '../libtcod/data/fonts/terminal8x8_gs_ro.png';

List<int> buildExampleCharmap() {
  return List<int>.generate(256, (index) => index, growable: false);
}

String resolveExampleTilesetPath(
  Uri scriptUri, {
  bool? windows,
  String relativePath = exampleTilesetRelativePath,
}) {
  return scriptUri
      .resolve(relativePath)
      .toFilePath(windows: windows ?? Platform.isWindows);
}
