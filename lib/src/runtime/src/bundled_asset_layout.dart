import 'dart:io';

import '../../bindings/tcod.g.dart' as bindings;
import 'runtime_platform.dart';

const String bundledAssetsRootDirectory = 'tcod';
const String bundledAssetName = 'libtcod';
const String vendoredLibtcodVersion = bindings.TCOD_STRVERSION;
const String vendoredUnixLibraryName =
    '$bundledAssetName.so.$vendoredLibtcodVersion';
const String vendoredMacosLibraryName =
    '$bundledAssetName.$vendoredLibtcodVersion.dylib';

enum VendoredPackage {
  linuxX64(
    platform: DesktopPlatform.linux,
    architecture: DesktopArchitecture.x64,
    targetDirectorySuffix: 'x64-linux',
    bundledLibraryRelativePath: 'lib/$vendoredUnixLibraryName',
  ),
  macosX64(
    platform: DesktopPlatform.macos,
    architecture: DesktopArchitecture.x64,
    targetDirectorySuffix: 'x64-osx',
    bundledLibraryRelativePath: 'lib/$vendoredMacosLibraryName',
  ),
  macosArm64(
    platform: DesktopPlatform.macos,
    architecture: DesktopArchitecture.arm64,
    targetDirectorySuffix: 'arm64-osx',
    bundledLibraryRelativePath: 'lib/$vendoredMacosLibraryName',
  ),
  windowsX64(
    platform: DesktopPlatform.windows,
    architecture: DesktopArchitecture.x64,
    targetDirectorySuffix: 'x64-windows',
    bundledLibraryRelativePath: 'bin/libtcod.dll',
  );

  const VendoredPackage({
    required this.platform,
    required this.architecture,
    required this.targetDirectorySuffix,
    required this.bundledLibraryRelativePath,
  });

  final DesktopPlatform platform;
  final DesktopArchitecture architecture;
  final String targetDirectorySuffix;
  final String bundledLibraryRelativePath;

  String get directoryName =>
      '$bundledAssetName-$vendoredLibtcodVersion-$targetDirectorySuffix';

  String get packageRootRelativePath =>
      '$bundledAssetsRootDirectory/$directoryName';

  String get bundledLibraryPath =>
      '$packageRootRelativePath/$bundledLibraryRelativePath';
}

VendoredPackage? vendoredPackageForTarget(
  DesktopPlatform platform, {
  required DesktopArchitecture? architecture,
}) {
  if (architecture == null) {
    return null;
  }

  return switch ((platform, architecture)) {
    (DesktopPlatform.linux, DesktopArchitecture.x64) =>
      VendoredPackage.linuxX64,
    (DesktopPlatform.macos, DesktopArchitecture.x64) =>
      VendoredPackage.macosX64,
    (DesktopPlatform.macos, DesktopArchitecture.arm64) =>
      VendoredPackage.macosArm64,
    (DesktopPlatform.windows, DesktopArchitecture.x64) =>
      VendoredPackage.windowsX64,
    _ => null,
  };
}

final class BundledAssetResolver {
  BundledAssetResolver({
    required String currentDirectoryPath,
    required String executableDirectoryPath,
    required bool Function(String path) fileExists,
  }) : _currentDirectoryPath = currentDirectoryPath,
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

  String? resolve(
    DesktopPlatform platform, {
    required DesktopArchitecture? architecture,
  }) {
    final vendoredPackage = vendoredPackageForTarget(
      platform,
      architecture: architecture,
    );
    if (vendoredPackage == null) {
      return null;
    }

    for (final path in _candidatePaths(vendoredPackage)) {
      if (_fileExists(path)) {
        return path;
      }
    }
    return null;
  }

  List<String> _candidatePaths(VendoredPackage vendoredPackage) {
    final relativePath = vendoredPackage.bundledLibraryPath;

    return <String>[
      _resolvePath(
        _currentDirectoryPath,
        relativePath,
        platform: vendoredPackage.platform,
      ),
      _resolvePath(
        _executableDirectoryPath,
        relativePath,
        platform: vendoredPackage.platform,
      ),
    ];
  }

  String _resolvePath(
    String baseDirectory,
    String relativePath, {
    required DesktopPlatform platform,
  }) {
    final windows = platform == DesktopPlatform.windows;
    return Uri.directory(
      baseDirectory,
      windows: windows,
    ).resolve(relativePath).toFilePath(windows: windows);
  }
}
