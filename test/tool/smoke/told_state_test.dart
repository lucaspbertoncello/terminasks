import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_bash.dart';

/// Programs of the computer that answer with what a scene has open.
const Map<String, String> _computers = {
  'linux': '''
limited() { "\$@"; }
ps() {
  echo '60 14 bash tool/smoke/linux.sh dist/terminasks-teste-linux-amd64.deb'
  echo '70 12 /usr/bin/terminasks-teste'
}
wmctrl() { echo '0x01e00003 0 70 ubuntu the only window'; }
import() { :; }
''',
  'macos': '''
ps() { echo '70 00:12 /Users/runner/Applications/terminasks.app/Contents/MacOS/terminasks'; }
list_windows() { echo '70 terminasks: the only window, front: true'; }
limited() { :; }
''',
};

/// What the checks show without a login when the two versions are open, a script
/// of [system] stops, and all the programs wrote more than what fits.
String _annotationOf(String system) {
  final folder = newDataFolder();
  final work = folder.path.replaceAll(r'\', '/');
  File('$work/app.log').writeAsStringSync('${'x' * 300}\n' * 50);
  for (final name in ['Published', 'Testing']) {
    final path = [for (var step = 0; step < 40; step++) '#$step ${'y' * 200}']
        .join('\n');
    File('$work/$name/erros.log')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        [
          for (final error in ['First', 'Second', 'Last'])
            '2026-12-26 05:00:00 · 0.0.0 · $name$error ${'z' * 100}\n$path\n\n',
        ].join(),
      );
  }
  final done = runBash(
    [
      'tool/ci/report.sh',
      'installing',
      'bash',
      '-c',
      '''
set -euo pipefail
. tool/smoke/confirm.sh
. tool/smoke/app_data.sh
. tool/smoke/scenes.sh
. tool/smoke/${system}_app.sh
${_computers[system]}
clean_up() { :; }
WORK=\$1 photos=\$1
data_folders=("\$1/Published" "\$1/Testing")
watch_the_end
stop "opening: \$(printf 'w%.0s' {1..300})"
''',
      'scene',
      work,
    ],
    environment: {'HOME': work},
  );
  expect(done.code, 1, reason: done.said);
  return done.said.split('::error title=installing::').last;
}

void main() {
  for (final system in _computers.keys) {
    test('a failure on $system tells what there was, without a login', () {
      final told = _annotationOf(system);

      expect(told, contains('processes:%0A70 '));
      expect(told, contains('the only window'));
      for (final name in ['Published', 'Testing']) {
        expect(told, contains('${name}First'));
        expect(told, contains('${name}Last'));
      }
      expect(told, contains('NOT AS EXPECTED%0Aopening: www'));
    });
  }
}
