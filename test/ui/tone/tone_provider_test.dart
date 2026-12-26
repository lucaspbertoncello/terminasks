import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/play_nothing.dart';
import '../../support/sound/recorded_sounds.dart';

ProviderContainer _containerWith(
  SettingsRepository settings, {
  Tone tone = Tone.dark,
  SoundPlayer playSound = playNothing,
}) {
  return ProviderContainer.test(
    overrides: [
      initialToneProvider.overrideWithValue(tone),
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playSound),
    ],
  );
}

void main() {
  for (final tone in Tone.values) {
    test('starts in the saved tone, ${tone.code}', () {
      final container = _containerWith(FakeSettingsRepository(), tone: tone);

      expect(container.read(toneProvider), tone);
    });
  }

  test('each toggle changes the tone and saves it as mode', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        initialToneProvider.overrideWithValue(Tone.dark),
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(
          () => DateTime.utc(2026, 12, 24, 17, 36),
        ),
      ],
    );
    final settings = container.read(settingsRepositoryProvider);

    for (final tone in [Tone.light, Tone.dark]) {
      await container.read(toneProvider.notifier).toggle();

      expect(container.read(toneProvider), tone);
      expect(await settings.read(SettingKey.mode), tone.code);
    }
  });

  testWidgets('says the new tone for 1,4 s, as a success', (tester) async {
    final container = _containerWith(FakeSettingsRepository());

    for (final text in ['modo claro', 'modo escuro']) {
      await container.read(toneProvider.notifier).toggle();

      final message = container.read(statusMessageProvider);
      expect(message?.text, text);
      expect(message?.kind, StatusMessageKind.success);
      await tester.pump(const Duration(milliseconds: 1399));
      expect(container.read(statusMessageProvider), isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(container.read(statusMessageProvider), isNull);
    }
  });

  test('the screen changes before the writing ends', () async {
    final settings = FakeSettingsRepository(gate: Completer<void>());
    final container = _containerWith(settings);

    final toggle = container.read(toneProvider.notifier).toggle();

    expect(container.read(toneProvider), Tone.light);
    expect(container.read(statusMessageProvider)?.text, 'modo claro');
    expect(settings.written, isEmpty);
    settings.gate?.complete();
    await toggle;
    expect(settings.written, [(SettingKey.mode, 'light')]);
  });

  test('the saving waits for the writes asked before, the screen does '
      'not', () async {
    final settings = FakeSettingsRepository();
    final container = _containerWith(settings);
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));

    final toggle = container.read(toneProvider.notifier).toggle();

    expect(container.read(toneProvider), Tone.light);
    await pumpEventQueue();
    expect(settings.written, isEmpty);
    ahead.complete();
    await toggle;
    expect(settings.written, [(SettingKey.mode, 'light')]);
  });

  test('lets a programming mistake of the save show', () async {
    final container = _containerWith(
      FakeSettingsRepository(failure: StateError('closed')),
    );

    await expectLater(
      container.read(toneProvider.notifier).toggle(),
      throwsStateError,
    );
  });

  for (final (toggles, failingWrite, text) in [
    (2, 1, 'modo escuro'),
    (3, 1, 'modo claro'),
    (2, 2, 'não consegui salvar o modo'),
  ]) {
    test('of $toggles toggles in a row, with save $failingWrite failing, '
        'the last word is "$text"', () async {
      final container = _containerWith(
        FakeSettingsRepository(
          failure: Exception('disk full'),
          failingWrite: failingWrite,
        ),
      );
      final notifier = container.read(toneProvider.notifier);

      await Future.wait([for (var i = 0; i < toggles; i++) notifier.toggle()]);

      expect(container.read(statusMessageProvider)?.text, text);
    });
  }

  testWidgets('keeps the new tone and says so when it cannot save', (
    tester,
  ) async {
    final container = _containerWith(
      FakeSettingsRepository(failure: Exception('disk full')),
    );

    await container.read(toneProvider.notifier).toggle();

    expect(container.read(toneProvider), Tone.light);
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'não consegui salvar o modo');
    expect(message?.kind, StatusMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 2599));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  test('each toggle is heard', () async {
    final sounds = RecordedSounds();
    final container = _containerWith(
      FakeSettingsRepository(),
      playSound: sounds.play,
    );

    await container.read(toneProvider.notifier).toggle();
    await container.read(toneProvider.notifier).toggle();

    expect(sounds.asked, [AppSound.navigate, AppSound.navigate]);
  });
}
