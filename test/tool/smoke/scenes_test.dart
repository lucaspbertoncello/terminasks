import 'package:flutter_test/flutter_test.dart';

import '../../support/smoke/run_bash.dart';

/// What `test_whole_life` says of an app that opens in each of [places], in
/// this order, on a system where everything else goes well.
({int code, String said}) _wholeLife(List<String> places) {
  return runBash([
    '-uc',
    r'''
. tool/smoke/confirm.sh
. tool/smoke/app_data.sh
. tool/smoke/scenes.sh
places=("$@")
opened=0
DATABASE='5 categories'
forget_data() { :; }
confirm_installed() { :; }
confirm_data() { :; }
confirm_window() { :; }
confirm_photo() { :; }
install_app() { :; }
uninstall_app() { :; }
open_app() { APP_PID=70 APP_WINDOW=${places[opened]} opened=$((opened + 1)); }
close_app() { :; }
window_place() { echo "$APP_WINDOW"; }
test_whole_life terminasks.dmg 1.2.0 photos
echo "opened $opened times"
''',
    'scene',
    ...places,
  ]);
}

void main() {
  test('an app that opens again where it was is as expected', () {
    final life = _wholeLife(['0,31,1024,674', '0,31,1024,674']);

    expect(life.said, contains('opened 2 times'));
    expect(life.said, isNot(contains('FAILED')));
  });

  test('an app that opens smaller the second time is not', () {
    final life = _wholeLife(['0,63,1024,642', '0,95,1024,610']);

    expect(life.said, contains('FAILED'));
    expect(life.said, contains('expected 0,63,1024,642'));
    expect(life.said, contains('found 0,95,1024,610'));
  });
}
