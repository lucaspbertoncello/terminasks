import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/play_nothing.dart';
import '../../support/sound/recorded_sounds.dart';

const List<double> _pixels = [100, 100, 100, 300, 200, 100, 150];
const String _savedPixels = '[0.667,0.667,0.667,2.0,1.333,0.667,1.0]';

ProviderContainer _containerWith(
  FakeSettingsRepository settings, {
  AgendaSize size = AgendaSize.standard,
  SoundPlayer playSound = playNothing,
}) {
  return ProviderContainer.test(
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(size),
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playSound),
    ],
  );
}

void main() {
  final tall = AgendaSize.standard.withHourHeight(60);

  test('the agenda opens in the standard size', () {
    final container = ProviderContainer.test();

    expect(container.read(agendaSizeProvider), AgendaSize.standard);
  });

  test('the agenda opens in the size that the startup gives, and goes back to '
      'the standard one', () {
    final container = _containerWith(FakeSettingsRepository(), size: tall);
    expect(container.read(agendaSizeProvider), tall);

    container.read(agendaSizeProvider.notifier).restore();

    expect(container.read(agendaSizeProvider), AgendaSize.standard);
  });

  for (final (steps, from, to) in [
    (1, 44, 50),
    (1, 92, 96),
    (1, 96, 96),
    (-1, 44, 38),
    (-1, 36, 32),
    (-1, 32, 32),
  ]) {
    test('$steps step takes hours of $from px to $to', () {
      final container = _containerWith(
        FakeSettingsRepository(),
        size: AgendaSize.standard.withHourHeight(from.toDouble()),
      );

      container.read(agendaSizeProvider.notifier).taller(steps);

      expect(container.read(agendaSizeProvider).hourHeight, to);
    });
  }

  for (final (name, change) in [
    ('a step', (AgendaSizeNotifier size) => size.taller(1)),
    ('the standard size', (AgendaSizeNotifier size) => size.restore()),
  ]) {
    test('$name is heard once each time, also when nothing changes, and a drag '
        'is not', () {
      final sounds = RecordedSounds();
      final container = _containerWith(
        FakeSettingsRepository(),
        size: AgendaSize.standard.withHourHeight(96),
        playSound: sounds.play,
      );
      final size = container.read(agendaSizeProvider.notifier);

      change(size);
      change(size);
      expect(sounds.asked, [AppSound.tick, AppSound.tick]);

      size
        ..setHourHeight(60)
        ..setDayWidths(_pixels);
      expect(sounds.asked, hasLength(2));
    });
  }

  test('each change saves only what changed', () async {
    final settings = FakeSettingsRepository();
    final size = _containerWith(settings).read(agendaSizeProvider.notifier)
      ..taller(1)
      ..setHourHeight(70.4)
      ..setHourHeight(70)
      ..setDayWidths(_pixels);
    await pumpEventQueue();
    expect(settings.written, [
      (SettingKey.agendaRowHeight, '50'),
      (SettingKey.agendaRowHeight, '70'),
      (SettingKey.agendaDayWidth, _savedPixels),
    ]);

    settings.written.clear();
    size
      ..restore()
      ..restore();
    await pumpEventQueue();
    expect(settings.written, [
      (SettingKey.agendaRowHeight, '44'),
      (SettingKey.agendaDayWidth, ''),
    ]);
  });

  testWidgets('going back to the standard size says so for 1,4 s, as a '
      'success, also when it is the one that is there', (tester) async {
    final container = _containerWith(FakeSettingsRepository());

    container.read(agendaSizeProvider.notifier).restore();

    final message = container.read(statusMessageProvider);
    expect(message?.text, 'agenda: tamanho padrão');
    expect(message?.kind, StatusMessageKind.success);
    await tester.pump(const Duration(milliseconds: 1399));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  for (final (name, change) in [
    ('the hours', (AgendaSizeNotifier size) => size.taller(1)),
    ('the days', (AgendaSizeNotifier size) => size.setDayWidths(_pixels)),
  ]) {
    testWidgets('a size of $name that cannot be saved stays, and the bar says '
        'so for 2,6 s', (tester) async {
      final container = _containerWith(
        FakeSettingsRepository(failure: Exception('disk full')),
      );

      change(container.read(agendaSizeProvider.notifier));
      await tester.pump(Duration.zero);

      expect(container.read(agendaSizeProvider), isNot(AgendaSize.standard));
      final message = container.read(statusMessageProvider);
      expect(message?.text, 'não consegui salvar o tamanho da agenda');
      expect(message?.kind, StatusMessageKind.failure);
      await tester.pump(const Duration(milliseconds: 2599));
      expect(container.read(statusMessageProvider), isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(container.read(statusMessageProvider), isNull);
    });
  }
}
