import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';

final Day _friday = Day(2026, 12, 25);
final Day _saturday = Day(2026, 12, 26);

void main() {
  test('no day jumps at the start', () {
    expect(ProviderContainer.test().read(dayPulseProvider), isNull);
  });

  test('tells which day jumps, and the same day twice is two jumps', () {
    final container = ProviderContainer.test();
    final told = <DayPulse?>[];
    container.listen(dayPulseProvider, (_, pulse) => told.add(pulse));

    container.read(dayPulseProvider.notifier)
      ..pulse(_friday)
      ..pulse(_friday)
      ..pulse(_saturday);

    expect(told, [
      (count: 1, day: _friday),
      (count: 2, day: _friday),
      (count: 3, day: _saturday),
    ]);
  });
}
