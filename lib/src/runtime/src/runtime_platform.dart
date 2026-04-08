enum DesktopPlatform {
  linux('Linux'),
  macos('macOS'),
  windows('Windows');

  const DesktopPlatform(this.displayName);

  final String displayName;

  String get bundledAssetDirectoryName => switch (this) {
    DesktopPlatform.linux => 'linux',
    DesktopPlatform.macos => 'macos',
    DesktopPlatform.windows => 'windows',
  };

  String get bundledLibraryFileName => switch (this) {
    DesktopPlatform.linux => 'libtcod.so',
    DesktopPlatform.macos => 'libtcod.dylib',
    DesktopPlatform.windows => 'libtcod.dll',
  };

  String get bundledAssetRelativePath =>
      'native/$bundledAssetDirectoryName/$bundledLibraryFileName';
}
