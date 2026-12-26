import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/installer_system.dart';
import 'package:terminasks/domain/version/published_version.dart';

import '../../support/version/outside_addresses.dart';
import '../../support/version/sample_answer.dart';

/// Where the answer with these [files] sends [system].
String? _addressIn(List<String> files, InstallerSystem? system) {
  return PublishedVersion.fromAnswer(sampleAnswer(files: files))
      ?.addressFor(system);
}

void main() {
  group('addressFor', () {
    for (final (system, installer) in [
      (InstallerSystem.windows, windowsInstaller),
      (InstallerSystem.linux, linuxInstaller),
      (InstallerSystem.macos, macosInstaller),
    ]) {
      test('gives the installer of ${system.name}', () {
        final files = [windowsInstaller, linuxInstaller, macosInstaller];

        expect(_addressIn(files, system), installer);
      });

      test('gives the page when ${system.name} has no installer', () {
        final others = [windowsInstaller, linuxInstaller, macosInstaller]
          ..remove(installer);

        expect(_addressIn(others, system), samplePage);
      });
    }

    test('gives the page to a system without installers', () {
      expect(_addressIn([windowsInstaller], null), samplePage);
    });

    test('does not take a file that only has the ending in the middle', () {
      final files = [sampleFile('a-windows-x64-setup.exe.sha256')];

      expect(_addressIn(files, InstallerSystem.windows), samplePage);
    });

    for (final address in outsideAddresses) {
      final outside = '$address/app-windows-x64-setup.exe';

      test('skips "${outside.replaceAll('\n', r'\n')}"', () {
        expect(_addressIn([outside], InstallerSystem.windows), samplePage);
        expect(
          _addressIn([outside, windowsInstaller], InstallerSystem.windows),
          windowsInstaller,
        );
      });
    }
  });
}
