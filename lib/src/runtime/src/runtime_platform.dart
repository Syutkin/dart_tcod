enum DesktopPlatform {
  linux('Linux'),
  macos('macOS'),
  windows('Windows');

  const DesktopPlatform(this.displayName);

  final String displayName;
}

enum DesktopArchitecture {
  x64('x64'),
  arm64('arm64');

  const DesktopArchitecture(this.displayName);

  final String displayName;
}
