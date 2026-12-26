import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/play_nothing.dart';

const List<double> _pixels = [100, 100, 100, 300, 200, 100, 150];
const String _savedPixels = '[0.667,0.667,0.667,2.0,1.333,0.667,1.0]';

ProviderContainer _containerWith(
  FakeSettingsRepository settings, {
  AgendaSize size = AgendaSize.standard,
}) {
  return ProviderContainer.test(
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(size),
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playNothing),
    ],
  );
}

void main() {
  test('a drag saves only what changed, and what is asked by a key or by the '
      'button is always saved', () async {
    final settings = FakeSettingsRepository();
    final size = _containerWith(settings).read(agendaSizeProvider.notifier)
      ..taller(1)
      ..setHourHeight(70.4)
      ..setHourHeight(70)
      ..setDayWidths(_pixels)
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
      for (var time = 0; time < 2; time++) ...[
        (SettingKey.agendaRowHeight, '44'),
        (SettingKey.agendaDayWidth, ''),
      ],
    ]);
  });

  for (final (name, from, ask, saved) in [
    (
      'the standard size',
      60.0,
      (AgendaSizeNotifier size) => size.restore(),
      '44',
    ),
    (
      'the tallest hours',
      92.0,
      (AgendaSizeNotifier size) => size.taller(1),
      '96',
    ),
    (
      'the shortest hours',
      36.0,
      (AgendaSizeNotifier size) => size.taller(-1),
      '32',
    ),
  ]) {
    test('$name that could not be saved is saved when it is asked for '
        'again', () async {
      final settings = FakeSettingsRepository(failure: Exception('disk full'));
      final container = _containerWith(
        settings,
        size: AgendaSize.standard.withHourHeight(from),
      );
      final size = container.read(agendaSizeProvider.notifier);
      ask(size);
      await pumpEventQueue();
      expect(settings.written, isEmpty);

      settings.failure = null;
      ask(size);
      await pumpEventQueue();

      expect(settings.written, contains((SettingKey.agendaRowHeight, saved)));
    });
  }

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
