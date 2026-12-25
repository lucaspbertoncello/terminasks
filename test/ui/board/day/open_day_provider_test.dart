import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

void main() {
  final today = Day(2026, 12, 24);
  late ProviderContainer container;
  late List<Day> told;

  setUp(() {
    container = ProviderContainer.test(
      overrides: [initialTodayProvider.overrideWithValue(today)],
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

  test('stays where it is when today turns', () async {
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    await container.pump();

    expect(container.read(openDayProvider), today);
    expect(told, isEmpty);
  });
}
