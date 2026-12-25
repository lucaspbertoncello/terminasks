import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

void main() {
  test('starts in the day of the startup and turns to another', () {
    final container = ProviderContainer.test(
      overrides: [initialTodayProvider.overrideWithValue(Day(2026, 12, 24))],
    );
    expect(container.read(todayProvider), Day(2026, 12, 24));

    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));

    expect(container.read(todayProvider), Day(2026, 12, 25));
  });
}
