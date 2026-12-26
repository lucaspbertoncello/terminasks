import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../support/sound/recorded_sounds.dart';

void main() {
  final tall = AgendaSize.standard.withHourHeight(60);

  test('the agenda opens in the standard size', () {
    final container = ProviderContainer.test();

    expect(container.read(agendaSizeProvider), AgendaSize.standard);
  });

  test('the agenda opens in the size that the startup gives, and goes back to '
      'the standard one', () {
    final container = ProviderContainer.test(
      overrides: [initialAgendaSizeProvider.overrideWithValue(tall)],
    );
    expect(container.read(agendaSizeProvider), tall);

    container.read(agendaSizeProvider.notifier).restore();

    expect(container.read(agendaSizeProvider), AgendaSize.standard);
  });

  test('going back to the standard size is heard, also when it is the one that '
      'is there', () {
    final sounds = RecordedSounds();
    final size = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    ).read(agendaSizeProvider.notifier);

    size.restore();

    expect(sounds.asked, [AppSound.tick]);
  });
}
