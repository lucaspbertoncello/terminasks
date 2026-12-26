import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/fakes/fake_settings_repository.dart';
import '../../../support/sound/recorded_sounds.dart';

const List<double> _pixels = [100, 100, 100, 300, 200, 100, 150];

(ProviderContainer, FakeSettingsRepository) _start() {
  final settings = FakeSettingsRepository();
  final container = ProviderContainer.test(
    overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
  );
  container.read(agendaResizeProvider.notifier).start();
  return (container, settings);
}

void main() {
  test('it is on from the start of the drag to its end', () {
    final (container, _) = _start();
    expect(container.read(agendaResizeProvider), isTrue);

    container.read(agendaResizeProvider.notifier).end(hasChanged: true);

    expect(container.read(agendaResizeProvider), isFalse);
  });

  test('the size changes at once and is saved once, at the end', () async {
    final (container, settings) = _start();
    final size = container.read(agendaSizeProvider.notifier);
    for (var height = 45; height <= 60; height++) {
      size.setHourHeight(height.toDouble());
      expect(container.read(agendaSizeProvider).hourHeight, height);
    }
    await pumpEventQueue();
    expect(settings.written, isEmpty);

    container.read(agendaResizeProvider.notifier).end(hasChanged: true);
    await pumpEventQueue();

    expect(settings.written, [(SettingKey.agendaRowHeight, '60')]);
  });

  test('when nothing changed, the size goes back to the one of the start, and '
      'is not saved', () async {
    final (container, settings) = _start();
    container.read(agendaSizeProvider.notifier).setDayWidths(_pixels);
    expect(container.read(agendaSizeProvider).dayWidths, isNotNull);

    container.read(agendaResizeProvider.notifier).end(hasChanged: false);
    await pumpEventQueue();

    expect(container.read(agendaSizeProvider), AgendaSize.standard);
    expect(settings.written, isEmpty);
  });

  test('it is heard once, when it is let go with another size, and not when '
      'there was no more to grow', () {
    final sounds = RecordedSounds();
    final container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        soundPlayerProvider.overrideWithValue(sounds.play),
      ],
    );
    final size = container.read(agendaSizeProvider.notifier);
    final resize = container.read(agendaResizeProvider.notifier)..start();
    size.setHourHeight(96);
    resize
      ..end(hasChanged: true)
      ..end(hasChanged: true);
    expect(sounds.asked, [AppSound.drop]);
    sounds.clear();

    resize.start();
    size.setHourHeight(106);
    resize.end(hasChanged: true);
    expect(sounds.asked, isEmpty);

    resize.start();
    size.setHourHeight(90);
    resize.end(hasChanged: false);
    expect(sounds.asked, isEmpty);
  });

  test('an end without a start changes nothing', () async {
    final (container, settings) = _start();
    final size = container.read(agendaSizeProvider.notifier);
    final resize = container.read(agendaResizeProvider.notifier)
      ..end(hasChanged: true);
    size.taller(1);

    resize.end(hasChanged: false);
    await pumpEventQueue();

    expect(container.read(agendaSizeProvider).hourHeight, 50);
    expect(settings.written, [(SettingKey.agendaRowHeight, '50')]);
  });
}
