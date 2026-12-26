/// The systems that have an installer.
enum InstallerSystem {
  /// Windows.
  windows('-windows-x64-setup.exe'),

  /// Linux.
  linux('-linux-amd64.deb'),

  /// macOS.
  macos('-macos-universal.dmg');

  const InstallerSystem(this.fileEnding);

  /// How the name of its installer ends.
  final String fileEnding;
}
