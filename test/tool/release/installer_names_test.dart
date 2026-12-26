import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/installer_system.dart';

import '../../support/smoke/names_in.dart';

/// The app finds the installer of its system, among the files of a version, by
/// how the name ends: one that ended in another way would only open the page.
void main() {
  for (final (system, script, pattern) in [
    (
      InstallerSystem.windows,
      'tool/release/windows/terminasks.iss',
      r'^OutputBaseFilename=\{#FileName\}(.+)$',
    ),
    (
      InstallerSystem.linux,
      'tool/release/linux/build_deb.sh',
      r'^readonly DEB=dist/\$FILE_NAME(.+)$',
    ),
    (
      InstallerSystem.macos,
      'tool/release/macos/build_dmg.sh',
      r'^readonly DMG=dist/\$FILE_NAME(.+)$',
    ),
  ]) {
    test('the app knows the installer that $script makes', () {
      // Inno Setup puts the .exe by itself.
      final extension = system == InstallerSystem.windows ? '.exe' : '';

      final [ending] = namesIn(script, pattern);

      expect('$ending$extension', system.fileEnding);
    });
  }

  test('the app knows the installers that the checks publish', () {
    const checks = '.github/workflows/checks.yml';
    final systems = namesIn(checks, r'^ +system: (\w+)$');
    final endings = namesIn(checks, r'^ +installer: (.+)$');

    expect(Map.fromIterables(systems, endings.map((ending) => '-$ending')), {
      for (final system in InstallerSystem.values)
        system.name: system.fileEnding,
    });
  });
}
