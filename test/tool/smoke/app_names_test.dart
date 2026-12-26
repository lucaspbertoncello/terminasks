import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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
}
