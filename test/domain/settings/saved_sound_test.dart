import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/saved_sound.dart';

void main() {
  test('the sound is saved as on or off', () {
    expect(savedSound(isOn: true), 'on');
    expect(savedSound(isOn: false), 'off');
  });

  for (final (saved, isOn) in [
    ('off', false),
    ('on', true),
    ('0', true),
    ('', true),
    (null, true),
  ]) {
    test('${saved == null ? 'nothing' : '"$saved"'} saved is '
        '${isOn ? 'on' : 'off'}', () {
      expect(soundFromSaved(saved), isOn);
    });
  }
}
