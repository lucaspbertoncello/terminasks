@TestOn('windows')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_powershell.dart';

/// Lists the program in [folder], runs [change] and says what the check of its
/// files wrote.
String _checkAfter(String change, Directory folder) {
  final done = runPowerShell('''
\$ErrorActionPreference = 'Stop'
\$script:Failures = 0
. ./tool/smoke/confirm.ps1
. ./tool/smoke/installer_api.ps1
\$names = @{ ProgramFolder = '${folder.path}' }
\$files = Get-ProgramFiles \$names.ProgramFolder
$change
Confirm-ProgramFiles 'the other' \$names \$files
''');
  expect(done.error, isEmpty);
  return done.said.trim();
}

void main() {
  late Directory folder;

  setUp(() {
    folder = newDataFolder();
    for (final name in ['app.exe', r'data\one.txt', r'data\two.txt']) {
      File('${folder.path}\\$name')
        ..createSync(recursive: true)
        ..writeAsStringSync(name);
    }
  });

  test('a program with all its files is as expected', () {
    expect(_checkAfter('', folder), isEmpty);
  });

  test('a program that lost a file, with its folder left, is told', () {
    final said = _checkAfter(
      "Remove-Item -LiteralPath '${folder.path}\\data\\two.txt'",
      folder,
    );

    expect(
      said,
      r'::error::the other, missing of its 3 files: '
      r'expected none, found data\two.txt',
    );
  });
}
