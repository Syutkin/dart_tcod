enum DesktopPlatform {
  linux('Linux'),
  macos('macOS'),
  windows('Windows');

  const DesktopPlatform(this.displayName);

  final String displayName;
}
