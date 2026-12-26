import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../../support/database/startup_file.dart';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  test('a new file opens with the sound on', () async {
    expect((await file.loadReady()).look.isSoundOn, isTrue);
  });

  for (final (saved, isOn) in [('off', false), ('on', true), ('alto', true)]) {
    test(
      'with "$saved" saved, the sound opens ${isOn ? 'on' : 'off'}',
      () async {
        await file.saveSetting(SettingKey.sound, saved);

        expect((await file.loadReady()).look.isSoundOn, isOn);
      },
    );
  }
}
