import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  ProviderContainer containerWith({required bool isSoundOn}) {
    return ProviderContainer.test(
      overrides: [
        initialSoundOnProvider.overrideWithValue(isSoundOn),
        soundPlayerProvider.overrideWithValue(sounds.play),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
    );
  }

  test('every sound goes to the player, in order', () {
    final play = containerWith(isSoundOn: true).read(playSoundProvider);

    AppSound.values.forEach(play);

    expect(sounds.asked, AppSound.values);
  });

  test('with the sound off, no sound goes to the player', () {
    final play = containerWith(isSoundOn: false).read(playSoundProvider);

    AppSound.values.forEach(play);

    expect(sounds.asked, isEmpty);
  });

  test('who has it from before obeys the sound that is turned off and '
      'on', () async {
    final container = containerWith(isSoundOn: true);
    final play = container.read(playSoundProvider);
    final notifier = container.read(soundOnProvider.notifier);

    await notifier.toggle();
    play(AppSound.tick);
    expect(sounds.asked, isEmpty);

    await notifier.toggle();
    sounds.clear();
    play(AppSound.tick);
    expect(sounds.asked, [AppSound.tick]);
  });
}
