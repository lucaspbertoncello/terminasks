import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../tool/ci/check_sounds.dart';

/// Where the executable and the sounds are in the built app of each system,
/// as Flutter puts them.
const Map<String, ({String executable, String sounds})> _apps = {
  'linux': (
    executable: 'bundle/terminasks',
    sounds: 'bundle/data/flutter_assets/assets/sounds',
  ),
  'macos': (
    executable: 'terminasks.app/Contents/MacOS/terminasks',
    sounds:
        'terminasks.app/Contents/Frameworks/App.framework/Resources/'
        'flutter_assets/assets/sounds',
  ),
};

void main() {
  for (final MapEntry(key: system, value: app) in _apps.entries) {
    group('in the app of $system', () {
      late Directory root;

      List<String> missing() {
        return missingSounds(
          operatingSystem: system,
          executable: '${root.path}/${app.executable}',
        );
      }

      /// The exit code, and what the step of the checks shows.
      (int, String) check() {
        final output = StringBuffer();
        final code = checkSounds(
          operatingSystem: system,
          executable: '${root.path}/${app.executable}',
          output: output,
        );
        return (code, output.toString());
      }

      setUp(() {
        root = Directory.systemTemp.createTempSync('terminasks-sounds-');
        addTearDown(() => root.deleteSync(recursive: true));
        for (final path in [
          app.executable,
          for (final sound in AppSound.values)
            '${app.sounds}/${sound.fileName}.wav',
        ]) {
          File('${root.path}/$path').createSync(recursive: true);
        }
      });

      test('no sound is missing', () {
        expect(missing(), isEmpty);
      });

      test('the one that is missing is told', () {
        File('${root.path}/${app.sounds}/pick_up.wav').deleteSync();

        expect(missing(), [endsWith('/pick_up.wav')]);
      });

      test('the check passes with all of them', () {
        expect(check(), (0, 'All the 18 sounds are there\n'));
      });

      test('the check fails without one, and tells which', () {
        File('${root.path}/${app.sounds}/pick_up.wav').deleteSync();

        final (code, output) = check();

        expect(code, 1);
        expect(output, contains('/pick_up.wav'));
      });

      test('all of them are missing without the folder', () {
        Directory('${root.path}/${app.sounds}').deleteSync(recursive: true);

        expect(missing(), hasLength(AppSound.values.length));
      });
    });
  }

  test('a system without a folder of sounds is an error', () {
    expect(
      () => missingSounds(operatingSystem: 'windows', executable: 'app.exe'),
      throwsUnsupportedError,
    );
  });
}
