import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';

void main() {
  final today = Day(2026, 12, 24);
  late ProviderContainer container;
  late List<Day> told;
  late RecordedSounds sounds;

  setUp(() {
    sounds = RecordedSounds();
    container = ProviderContainer.test(
      overrides: [
        initialTodayProvider.overrideWithValue(today),
        soundPlayerProvider.overrideWithValue(sounds.play),
      ],
    );
    told = [];
    container.listen(openDayProvider, (_, day) => told.add(day));
  });

  test('starts in today', () {
    expect(container.read(openDayProvider), today);
  });

  test('opens another day', () {
    container.read(openDayProvider.notifier).open(Day(2026, 12, 26));

    expect(told, [Day(2026, 12, 26)]);
  });

  test('opening the day that is open tells no one', () {
    container.read(openDayProvider.notifier).open(Day(2026, 12, 24));

    expect(told, isEmpty);
  });

  test('another day is heard, and the one that is open is not', () {
    final days = container.read(openDayProvider.notifier);

    days.open(Day(2026, 12, 24));
    expect(sounds.asked, isEmpty);

    days.open(Day(2026, 12, 26));
    expect(sounds.asked, [AppSound.navigate]);
  });

  test('a day that turns opens the new one in silence', () {
    final days = container.read(openDayProvider.notifier)
      ..turnTo(Day(2026, 12, 25));
    expect(told, [Day(2026, 12, 25)]);
    expect(sounds.asked, isEmpty);

    days.open(Day(2026, 12, 26));
    expect(sounds.asked, [AppSound.navigate]);
  });

  test('stays where it is when today turns', () async {
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    await container.pump();

    expect(container.read(openDayProvider), today);
    expect(told, isEmpty);
  });
}
