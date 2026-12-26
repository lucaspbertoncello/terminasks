import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  for (final before in Tone.values) {
    for (final tone in Tone.values) {
      test('from ${before.code}, the use of ${tone.code} is told, heard and '
          'saved', () async {
        final sounds = RecordedSounds();
        final settings = FakeSettingsRepository();
        final container = ProviderContainer.test(
          overrides: [
            initialToneProvider.overrideWithValue(before),
            settingsRepositoryProvider.overrideWithValue(settings),
            soundPlayerProvider.overrideWithValue(sounds.play),
          ],
        );

        await container.read(toneProvider.notifier).use(tone);

        expect(container.read(toneProvider), tone);
        final message = container.read(statusMessageProvider);
        expect(message?.text, 'modo ${tone.label}');
        expect(message?.kind, StatusMessageKind.success);
        expect(sounds.asked, [AppSound.navigate]);
        expect(settings.written, [(SettingKey.mode, tone.code)]);
      });
    }
  }
}
