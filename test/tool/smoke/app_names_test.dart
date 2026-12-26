import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/version/app_build.dart';

import '../../support/smoke/names_in.dart';
import '../../support/smoke/run_bash.dart';
import '../../support/smoke/run_powershell.dart';

/// The names that the scripts give to the app of [version].
Map<String, Object?> _namesOf(String version) {
  final done = runPowerShell(
    '. ./tool/smoke/app_names.ps1; '
    'Get-AppNames -Version $version | ConvertTo-Json',
  );
  expect(done.code, 0, reason: done.error);
  return jsonDecode(done.said) as Map<String, Object?>;
}

/// The names that the packages of Linux and Mac take for the app of [version].
Map<String, String> _packageNamesOf(String version) {
  const names = ['PACKAGE', 'TITLE', 'DATA_NAME', 'APPLICATION_ID'];
  final done = runBash([
    '-euc',
    '. tool/release/app_names.sh "\$1"; '
        "printf '%s\\n' ${names.map((name) => '"\$$name"').join(' ')}",
    'names',
    version,
  ]);
  expect(done.code, 0, reason: done.said);
  return Map.fromIterables(names, done.said.trim().split('\n'));
}

void main() {
  for (final (version, folder, shortcut) in [
    ('1.2.0', 'terminasks', 'terminasks.lnk'),
    ('0.0.0', 'terminasks-teste', 'terminasks (teste).lnk'),
  ]) {
    test('version $version is installed in a place of its own', () {
      final names = _namesOf(version);

      final local = Platform.environment['LOCALAPPDATA'];
      final roaming = Platform.environment['APPDATA'];
      expect(names['ProgramFolder'], '$local\\Programs\\$folder');
      expect(
        names['Shortcut'],
        '$roaming\\Microsoft\\Windows\\Start Menu\\Programs\\$shortcut',
      );
    }, testOn: 'windows');
  }

  group('the packages of Linux and Mac', () {
    // The files of the app say the names of a build for tests first.
    for (final (version, place) in [('0.0.0', 0), ('1.2.0', 1)]) {
      test('version $version has the names that the app has', () {
        final names = _packageNamesOf(version);

        expect(names['DATA_NAME'], AppBuild.named(version).dataName);
        expect(
          names['TITLE'],
          namesIn(
            'linux/runner/my_application.cc',
            r'kWindowTitle\[\] = "(.+)"',
          )[place],
        );
        expect(
          names['DATA_NAME'],
          namesIn(
            'linux/runner/my_application.cc',
            r'kDataFolder\[\] = "(.+)"',
          )[place],
        );
        const installer = 'tool/release/windows/terminasks.iss';
        expect(
          names['PACKAGE'],
          namesIn(installer, '#define Folder "(.+)"')[place],
        );
        expect(
          names['TITLE'],
          namesIn(installer, '#define Name "(.+)"')[place],
        );
      });
    }

    test('each version has the identifier of its build on Linux', () {
      const build = 'linux/CMakeLists.txt';
      final [identifier] = namesIn(build, r'^set\(APPLICATION_ID "(.+)"\)');
      final [ending] = namesIn(build, r'APPEND APPLICATION_ID "(.+)"\)');

      expect(_packageNamesOf('1.2.0')['APPLICATION_ID'], identifier);
      expect(_packageNamesOf('0.0.0')['APPLICATION_ID'], '$identifier$ending');
    });

    test(
      'the published version has the name and the identifier of the Mac',
      () {
        const project = 'macos/Runner/Configs/AppInfo.xcconfig';
        final [name] = namesIn(project, '^PRODUCT_NAME = (.+)');
        final [identifier] = namesIn(
          project,
          '^PRODUCT_BUNDLE_IDENTIFIER = (.+)',
        );

        final names = _packageNamesOf('1.2.0');
        expect(names['TITLE'], name);
        expect(names['APPLICATION_ID'], identifier);
      },
    );

    test('something after the three numbers changes nothing', () {
      expect(_packageNamesOf('0.0.0+7'), _packageNamesOf('0.0.0'));
      expect(_packageNamesOf('0.0.01'), _packageNamesOf('1.2.0'));
    });

    test('the entry of the menu of Linux takes all its names from them', () {
      final names = _packageNamesOf('0.0.0');
      final entry = File('tool/release/linux/terminasks.desktop')
          .readAsStringSync()
          .replaceAllMapped(RegExp('@([A-Z_]+)@'), (name) => names[name[1]]!);

      expect(
        entry.split('\n'),
        containsAll([
          'Name=terminasks (teste)',
          'Exec=terminasks-teste',
          'Icon=dev.terminasks.terminasks.teste',
          'StartupWMClass=dev.terminasks.terminasks.teste',
        ]),
      );
    });
  });
}
