import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_file.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_bash.dart';

/// Where the scripts look for the data with these variables, and where the app
/// keeps it. Outside the Mac, the scripts are the ones of Linux.
({String said, String expected}) _foldersWith(Map<String, String> variables) {
  final done = runBash(
    ['-euc', '. tool/smoke/app_data.sh; data_folder terminasks-teste'],
    environment: variables,
    without: {if (!variables.containsKey('XDG_DATA_HOME')) 'XDG_DATA_HOME'},
  );
  expect(done.code, 0, reason: done.said);
  final file = appDatabaseFile(
    operatingSystem: Platform.isMacOS ? 'macos' : 'linux',
    environment: variables,
    folderName: 'terminasks-teste',
  );
  return (
    said: done.said.trim(),
    expected: file.parent.path.replaceAll(r'\', '/'),
  );
}

/// An error as the app writes it, with a path in the code of 40 steps.
String _errorOf(int hour, String kind) {
  final path = [for (var step = 0; step < 40; step++) '#$step $kind.$step'];
  return '2026-12-26 0$hour:00:00 · 0.0.0 · $kind\n${path.join('\n')}\n\n';
}

void main() {
  for (final (name, variables) in [
    ('the home of the person', {'HOME': '/people/ana'}),
    ('XDG_DATA_HOME', {'HOME': '/people/ana', 'XDG_DATA_HOME': '/data'}),
    ('a relative one', {'HOME': '/people/ana', 'XDG_DATA_HOME': 'data'}),
  ]) {
    test('the scripts and the app agree on the folder, with $name', () {
      final folders = _foldersWith(variables);

      expect(folders.said, folders.expected);
    });
  }

  test('deletes nothing outside GitHub', () {
    final done = runBash(
      ['-euc', '. tool/smoke/app_data.sh; DATA_FOLDER=none; forget_data'],
      without: {'GITHUB_ACTIONS'},
    );

    expect(done.code, isNot(0));
    expect(done.said, contains('only GitHub'));
  });

  test(
    'tells what each of the last errors was, and where the last one was',
    () {
      final folder = newDataFolder().path.replaceAll(r'\', '/');
      File('$folder/erros.log').writeAsStringSync(
        [
          for (final (hour, kind) in ['One', 'Two', 'Three', 'Four'].indexed)
            _errorOf(hour, kind),
        ].join(),
      );

      final done = runBash([
        '-euc',
        r'. tool/smoke/confirm.sh; . tool/smoke/app_data.sh; tell_data "$1"',
        'data',
        folder,
      ]);

      expect(done.code, 0, reason: done.said);
      final [..., two, three, four, first, second, third, end] = done.said
          .split('\n');
      expect(
        [two, three, four],
        [endsWith(' Two'), endsWith(' Three'), endsWith(' Four')],
      );
      expect([first, second, third], ['#0 Four.0', '#1 Four.1', '#2 Four.2']);
      expect(end, isEmpty);
      expect(done.said, isNot(contains('One')));
    },
  );
}
