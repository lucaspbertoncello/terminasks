import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/sound_directory.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

void main() {
  group('soundDirectory', () {
    test('in Linux, is beside the executable', () {
      expect(
        soundDirectory(
          operatingSystem: 'linux',
          executable: '/opt/terminasks/terminasks',
        ),
        '/opt/terminasks/data/flutter_assets/assets/sounds',
      );
    });

    test('in the Mac, is in the frameworks of the app', () {
      expect(
        soundDirectory(
          operatingSystem: 'macos',
          executable: '/Applications/terminasks.app/Contents/MacOS/terminasks',
        ),
        '/Applications/terminasks.app/Contents/MacOS/../Frameworks/'
        'App.framework/Resources/flutter_assets/assets/sounds',
      );
    });

    test('in Windows, there is none', () {
      expect(
        soundDirectory(
          operatingSystem: 'windows',
          executable: r'C:\terminasks\terminasks.exe',
        ),
        isNull,
      );
    });
  });

  test('soundFile is named after the sound', () {
    expect(soundFile('/sounds', AppSound.pickUp), '/sounds/pick_up.wav');
  });
}
