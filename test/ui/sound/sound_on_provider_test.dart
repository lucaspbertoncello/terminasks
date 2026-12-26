import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  ProviderContainer containerWith(
    SettingsRepository settings, {
    bool isSoundOn = true,
  }) {
    return ProviderContainer.test(
      overrides: [
        initialSoundOnProvider.overrideWithValue(isSoundOn),
        soundPlayerProvider.overrideWithValue(sounds.play),
        settingsRepositoryProvider.overrideWithValue(settings),
      ],
    );
  }

  for (final isOn in [true, false]) {
    test('starts ${isOn ? 'on' : 'off'} when the startup says so', () {
      final container = containerWith(
        FakeSettingsRepository(),
        isSoundOn: isOn,
      );

      expect(container.read(soundOnProvider), isOn);
    });
  }

  test('each toggle turns it off or on, and saves it', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(() => measuredMoment),
      ],
    );
    final settings = container.read(settingsRepositoryProvider);

    for (final (isOn, code) in [(false, 'off'), (true, 'on')]) {
      await container.read(soundOnProvider.notifier).toggle();

      expect(container.read(soundOnProvider), isOn);
      expect(await settings.read(SettingKey.sound), code);
    }
  });

  testWidgets('says how it is now for 1,6 s, as a success', (tester) async {
    final container = containerWith(FakeSettingsRepository());

    for (final text in ['som desligado', 'som ligado']) {
      await container.read(soundOnProvider.notifier).toggle();

      final message = container.read(statusMessageProvider);
      expect(message?.text, text);
      expect(message?.kind, StatusMessageKind.success);
      await tester.pump(const Duration(milliseconds: 1599));
      expect(container.read(statusMessageProvider), isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(container.read(statusMessageProvider), isNull);
    }
  });

  test('turning it off is silent, and turning it on is heard before the '
      'writing ends', () async {
    final settings = FakeSettingsRepository(gate: Completer<void>());
    final container = containerWith(settings);
    final notifier = container.read(soundOnProvider.notifier);

    final off = notifier.toggle();
    expect(sounds.asked, isEmpty);
    final on = notifier.toggle();
    expect(sounds.asked, [AppSound.soundOn]);

    settings.gate?.complete();
    await Future.wait([off, on]);
    expect(sounds.asked, [AppSound.soundOn]);
  });

  for (final (isOn, text, code, heard) in [
    (true, 'som ligado', 'on', [AppSound.soundOn]),
    (false, 'som desligado', 'off', <AppSound>[]),
  ]) {
    test('turned ${isOn ? 'on' : 'off'}, it is told, heard and saved the '
        'same, also when it was so', () async {
      for (final before in [true, false]) {
        final settings = FakeSettingsRepository();
        final container = containerWith(settings, isSoundOn: before);
        sounds.clear();

        await container.read(soundOnProvider.notifier).turn(isOn: isOn);

        expect(container.read(soundOnProvider), isOn);
        final message = container.read(statusMessageProvider);
        expect(message?.text, text);
        expect(message?.kind, StatusMessageKind.success);
        expect(sounds.asked, heard);
        expect(settings.written, [(SettingKey.sound, code)]);
      }
    });
  }

  test('stays off when that cannot be saved, and says so', () async {
    final container = containerWith(
      FakeSettingsRepository(failure: Exception('disk full')),
    );

    await container.read(soundOnProvider.notifier).toggle();

    expect(container.read(soundOnProvider), isFalse);
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'não consegui salvar o som');
    expect(message?.kind, StatusMessageKind.failure);
    expect(sounds.asked, isEmpty);
  });
}
