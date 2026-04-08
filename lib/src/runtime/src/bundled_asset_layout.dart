import 'dart:io';

import 'runtime_platform.dart';

const String bundledAssetsRootDirectory = 'native';
const String bundledAssetName = 'libtcod';

final class BundledAssetResolver {
  BundledAssetResolver({
    required String currentDirectoryPath,
    required String executableDirectoryPath,
    required bool Function(String path) fileExists,
  })  : _currentDirectoryPath = currentDirectoryPath,
        _executableDirectoryPath = executableDirectoryPath,
        _fileExists = fileExists;

  factory BundledAssetResolver.system() {
    return BundledAssetResolver(
      currentDirectoryPath: Directory.current.path,
      executableDirectoryPath: File(Platform.resolvedExecutable).parent.path,
      fileExists: (path) => File(path).existsSync(),
    );
  }

  final String _currentDirectoryPath;
  final String _executableDirectoryPath;
  final bool Function(String path) _fileExists;

  String? resolve(DesktopPlatform platform) {
    for (final path in _candidatePaths(platform)) {
      if (_fileExists(path)) {
        return path;
      }
    }
    return null;
  }

  List<String> _candidatePaths(DesktopPlatform platform) {
    final relativePath = platform.bundledAssetRelativePath;

    return <String>[
      _resolvePath(_currentDirectoryPath, relativePath, platform: platform),
      _resolvePath(_executableDirectoryPath, relativePath, platform: platform),
    ];
  }

  String _resolvePath(
    String baseDirectory,
    String relativePath, {
    required DesktopPlatform platform,
  }) {
    final windows = platform == DesktopPlatform.windows;
    return Uri.directory(baseDirectory, windows: windows)
        .resolve(relativePath)
        .toFilePath(windows: windows);
  }
}
