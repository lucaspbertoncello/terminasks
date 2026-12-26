import 'package:flutter_test/flutter_test.dart';

import '../../support/smoke/run_bash.dart';

/// Runs [scene] with what macos.sh has, but for the Mac itself.
({int code, String said}) _play(String scene, List<String> arguments) {
  return runBash([
    '-uc',
    '''
. tool/smoke/confirm.sh
. tool/smoke/macos_app.sh
$scene
''',
    'scene',
    ...arguments,
  ]);
}

/// What the scripts say of a photo with these colors near the top, in the middle
/// and near the foot.
String _saidOfPhoto(String colors) {
  return _play(
    r'''
run() { :; }
limited() { "$@"; }
python3() { echo "$told"; }
told=$1 WORK=none APP_PID=70 APP_WINDOW=0,25,1024,743
confirm_photo terminasks photo.png
''',
    [colors],
  ).said;
}

void main() {
  group('a color', () {
    for (final (name, color, code) in [
      ('is near itself', '#262624', 0),
      ('is near one as far as a screen takes it', '#3E0E3C', 0),
      ('is far from one with more red', '#3F2624', 1),
      ('is far from one with less green', '#260D24', 1),
      ('is far from one with more blue', '#26263D', 1),
    ]) {
      test(name, () {
        final done = _play(r'is_near "$1" "#262624"', [color]);

        expect(done.code, code, reason: done.said);
      });
    }
  });

  group('a photo', () {
    test(
      'with the ground in the middle and the bar at the foot is the app',
      () {
        expect(
          _saidOfPhoto('#FFFFFF #201F1E #272725'),
          isNot(contains('FAILED')),
        );
      },
    );

    for (final (name, colors) in [
      ('of a single color', '#262624 #262624 #262624'),
      ('of something else in the middle', '#262624 #FFFFFF #262624'),
      ('of something else at the foot', '#262624 #1F1E1D #FFFFFF'),
    ]) {
      test('$name is not', () {
        final [_, middle, foot] = colors.split(' ');

        final said = _saidOfPhoto(colors);

        expect(said, contains('FAILED'));
        expect(said, contains('found $middle and $foot'));
      });
    }
  });

  for (final (answer, code, place) in [
    ('1 0,25,1024,743', 0, '0,25,1024,743'),
    ('2 0,25,1024,743', 1, null),
    ('0 windows', 1, null),
  ]) {
    test('the answer "$answer" ${code == 0 ? 'has' : 'does not have'} the only '
        'window of the app', () {
      final done = _play(
        r'''
ask_window() { echo "$answer"; }
answer=$1
find_window 70
code=$?
echo "$APP_WINDOW"
exit "$code"
''',
        [answer],
      );

      expect(done.code, code, reason: done.said);
      if (place != null) {
        expect(done.said.trim(), place);
      }
    });
  }
}
