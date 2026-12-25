import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_stat.dart';
import 'package:terminasks/domain/heatmap/heat_summary.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

List<HeatStat> _stats({
  HeatUnit unit = HeatUnit.month,
  int done = 1,
  int current = 1,
}) {
  final day = Day(2026, 3, 5);
  final days = {
    day: HeatDay(total: 4, done: done, minutes: 0, doneByCategory: const {}),
  };
  final summary = HeatSummary.of(days, unit.stretchOf(day));
  return heatStats(summary, (current: current, longest: 7), unit: unit);
}

List<String> _names(List<HeatStat> stats) => [
  for (final stat in stats) stat.name,
];

void main() {
  test('a stretch with something done has six numbers', () {
    expect(_stats(), [
      (name: 'feitas', value: '1', note: 'de 4'),
      (name: 'conclusão', value: '25%', note: null),
      (name: 'horas', value: '0h', note: null),
      (name: 'dias ativos', value: '1', note: 'de 31'),
      (name: 'melhor dia', value: 'qui 05/03', note: '1 feita'),
      (name: 'sequência', value: '1 dia', note: 'maior do ano: 7'),
    ]);
  });

  test('a day has neither the active days nor the best one', () {
    expect(_names(_stats(unit: HeatUnit.day)), [
      'feitas',
      'conclusão',
      'horas',
      'sequência',
    ]);
  });

  test('a stretch with nothing done has no best day', () {
    expect(_names(_stats(done: 0)), [
      'feitas',
      'conclusão',
      'horas',
      'dias ativos',
      'sequência',
    ]);
  });

  test('more than one is told in the plural', () {
    final stats = _stats(done: 4, current: 18);

    expect(stats[4].note, '4 feitas');
    expect(stats.last.value, '18 dias');
  });

  test('a run of no day is told in the plural too', () {
    expect(_stats(current: 0).last.value, '0 dias');
  });

  test('the list of the numbers cannot be changed', () {
    final stats = _stats();

    expect(stats.removeLast, throwsUnsupportedError);
  });
}
