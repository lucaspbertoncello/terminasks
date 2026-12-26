import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  for (final isOn in [true, false]) {
    test('starts ${isOn ? 'on' : 'off'} when the startup says so', () {
      final container = ProviderContainer.test(
        overrides: [initialSoundOnProvider.overrideWithValue(isOn)],
      );

      expect(container.read(soundOnProvider), isOn);
    });

    test('put ${isOn ? 'on' : 'off'}, it is so in silence, and nothing is told '
        'nor saved', () async {
      final sounds = RecordedSounds();
      final settings = FakeSettingsRepository();
      final container = ProviderContainer.test(
        overrides: [
          initialSoundOnProvider.overrideWithValue(!isOn),
          soundPlayerProvider.overrideWithValue(sounds.play),
          settingsRepositoryProvider.overrideWithValue(settings),
        ],
      );

      container.read(soundOnProvider.notifier).put(isOn: isOn);
      await pumpEventQueue();

      expect(container.read(soundOnProvider), isOn);
      expect(sounds.asked, isEmpty);
      expect(container.read(statusMessageProvider), isNull);
      expect(settings.written, isEmpty);
    });
  }
}
