import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/data_folder.dart';
import '../../support/smoke/run_bash.dart';

/// Programs that never answer. On Linux, a second passes for each limit that the
/// script asks for; on the Mac, the time is already up.
const Map<String, String> _computers = {
  'linux': r'''
. tool/smoke/linux_app.sh
sudo() { "$@"; }
timeout() { command timeout --kill-after=1 1 sleep 60; }
''',
  'macos': r'''
. tool/smoke/macos_window.sh
. tool/smoke/macos_app.sh
perl() { bash -c 'kill -ALRM $$'; }
''',
};

/// How a script of [system] ends when the programs of [scene] never answer, and
/// what it says.
({int code, String said}) _endOf(String system, String scene) {
  return runBash([
    '-c',
    '''
set -euo pipefail
# In the checks, what goes wrong comes in its place among the rest.
exec 2>&1
. tool/smoke/confirm.sh
. tool/smoke/app_data.sh
. tool/smoke/scenes.sh
${_computers[system]}
TITLE=terminasks PACKAGE=terminasks APPLICATION_ID=terminasks
APP_WINDOW=0,25,1024,743 WORK=\$1 photos=none DATA_FOLDER=none
clean_up() { echo cleaned; }
touch "\$WORK/app.log"
bring_to_front() { :; }
watch_the_end
$scene
see after
''',
    'scene',
    newDataFolder().path.replaceAll(r'\', '/'),
  ]);
}

void main() {
  for (final (system, name, scene, told) in [
    (
      'linux',
      'the installing',
      'install_app none.deb',
      'installing none.deb: it failed with\napt-get: no answer within 180 s',
    ),
    (
      'linux',
      'the uninstalling',
      'uninstall_app',
      'uninstalling terminasks: it failed with\n'
          'apt-get: no answer within 180 s',
    ),
    (
      'linux',
      'the photo',
      'confirm_photo terminasks none.png',
      'photo of terminasks: it failed with\nimport: no answer within 15 s',
    ),
    (
      'linux',
      'the closing',
      'ask_to_close 70 0x01',
      'asking window 0x01 to close: it failed with\n'
          'wmctrl: no answer within 15 s',
    ),
    (
      'linux',
      'the search for the window',
      r'find_window 70 || stop "found $WINDOWS"',
      'found wmctrl: no answer within 15 s',
    ),
    (
      'linux',
      'the reading of the database',
      r'read_database; stop "found $DATABASE"',
      'found python3: no answer within 15 s',
    ),
    (
      'macos',
      'the photo',
      'confirm_photo terminasks none.png',
      'screencapture: no answer within 60 s',
    ),
  ]) {
    test(
      '$name on $system ends when nothing answers, and tells what did not',
      () {
        final end = _endOf(system, scene);

        expect(end.code, 1, reason: end.said);
        expect(end.said, contains('what there is in the computer'));
        expect(end.said, contains('\ncleaned\n'));
        expect(end.said, isNot(contains('after\n')));
        expect(end.said, isNot(contains('::notice::')));
        expect(end.said.trim(), endsWith(told));
      },
      // The Mac has no timeout.
      testOn: system == 'linux' ? '!mac-os' : null,
    );
  }

  test('the look at the window on linux tells what did not answer', () {
    final end = _endOf('linux', 'confirm_window terminasks');

    expect(end.code, 1, reason: end.said);
    expect(end.said, contains('found xwininfo: no answer within 15 s'));
    expect(end.said, contains('found xprop: no answer within 15 s'));
  }, testOn: '!mac-os');
}
