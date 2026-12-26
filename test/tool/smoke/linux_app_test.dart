import 'package:flutter_test/flutter_test.dart';

import '../../support/smoke/run_bash.dart';

/// What the scripts take for the window of process 70, with the title of the app
/// for tests, when [windows] are open.
({int code, String said}) _windowAmong(List<String> windows) {
  return runBash([
    '-uc',
    r'''
. tool/smoke/linux_app.sh
TITLE='terminasks (teste)'
limited() { "$@"; }
wmctrl() { echo "$windows"; }
windows=$1
find_window 70
code=$?
echo "$APP_WINDOW"
exit "$code"
''',
    'windows',
    windows.join('\n'),
  ]);
}

void main() {
  const own = '0x01e00003  0 70     ubuntu terminasks (teste)';
  const ofPublished = '0x01c00003  0 7      ubuntu terminasks';
  const ofAnotherProcess = '0x01a00003  0 700    ubuntu terminasks (teste)';
  const withAnotherTitle = '0x01e00001  0 70     ubuntu terminasks';

  test('finds the window by its process and its whole title', () {
    final found = _windowAmong([
      ofPublished,
      ofAnotherProcess,
      withAnotherTitle,
      own,
    ]);

    expect(found, (code: 0, said: '0x01e00003\n'));
  });

  for (final (name, windows) in [
    ('no window', <String>[]),
    ('the window of the published version', [ofPublished]),
    ('the window of another process', [ofAnotherProcess]),
    ('a window with another title', [withAnotherTitle]),
    ('two windows', [own, own.replaceFirst('3', '4')]),
  ]) {
    test('does not take $name for the one of the app', () {
      expect(_windowAmong(windows).code, 1);
    });
  }

  test('tells where the window is and its size', () {
    final told = runBash([
      '-uc',
      r'''
. tool/smoke/linux_app.sh
limited() { "$@"; }
xwininfo() {
  echo "xwininfo: Window id: $2 \"terminasks\""
  echo '  Absolute upper-left X:  -4'
  echo '  Absolute upper-left Y:  31'
  echo '  Relative upper-left X:  1'
  echo '  Relative upper-left Y:  2'
  echo '  Width: 1024'
  echo '  Height: 737'
  echo '  Border width: 0'
}
APP_WINDOW=0x01e00003
window_place
''',
    ]);

    expect(told, (code: 0, said: '-4,31,1024,737\n'));
  });
}
