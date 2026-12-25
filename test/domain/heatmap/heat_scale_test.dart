import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_scale.dart';

import '../../support/oracle/oracle_heatmap.dart';

HeatDay _day({int done = 0, int? total, int minutes = 0}) {
  return HeatDay(
    total: total ?? done,
    done: done,
    minutes: minutes,
    doneByCategory: const {},
  );
}

List<int> _levels(HeatMeasure measure, List<HeatDay> days) {
  final scale = HeatScale.of(measure, days);
  return days.map(scale.levelOf).toList();
}

HeatScale _scaleOf(List<int> done) {
  return HeatScale.of(HeatMeasure.done, [
    for (final count in done) _day(done: count),
  ]);
}

void main() {
  final cases = oracleHeat('scales');

  test('there are 13 scales of today app to compare with', () {
    expect(cases, hasLength(13));
  });

  for (final entry in cases) {
    final values = (entry['values'] as List<Object?>).cast<int>();
    test('the done ones of $values get the levels of today app', () {
      final days = [for (final value in values) _day(done: value)];

      expect(_levels(HeatMeasure.done, days), entry['levels']);
    });
  }

  test('the scale of the hours is by the minutes', () {
    final entry = cases.singleWhere(
      (entry) => (entry['values'] as List<Object?>).contains(900),
    );
    final days = [
      for (final minutes in (entry['values'] as List<Object?>).cast<int>())
        _day(done: 1, minutes: minutes),
    ];

    expect(_levels(HeatMeasure.hours, days), entry['levels']);
  });

  test('the rate has fixed steps', () {
    final rates = oracleHeatRows('rates');
    final days = [
      for (final [rate, _] in rates)
        _day(done: ((rate as num) * 100).round(), total: 100),
    ];

    expect(rates, hasLength(9));
    expect(_levels(HeatMeasure.rate, days), [
      for (final [_, level] in rates) level,
    ]);
  });

  test('the rate does not look at the other days of the year', () {
    final scale = HeatScale.of(HeatMeasure.rate, const []);

    expect(scale.levelOf(_day(done: 1, total: 4)), 1);
    expect(scale.levelOf(_day(done: 4)), 4);
  });

  test('a value that the scale does not know is the strongest', () {
    expect(_scaleOf([1, 2]).levelOf(_day(done: 3)), 4);
  });

  test('the scale of a year with nothing gives 4 to what is done', () {
    final scale = _scaleOf([]);

    expect(scale.levelOf(_day(done: 1)), 4);
    expect(scale.levelOf(HeatDay.none), 0);
  });

  test('a day with tasks and none done is empty', () {
    expect(_scaleOf([1, 2]).levelOf(_day(total: 3)), 0);
  });

  test('one huge day does not push the others down', () {
    final scale = _scaleOf([1, 1, 1, 2, 2, 3, 3, 4, 5, 6, 8, 40, 900]);

    expect(scale.levelOf(_day(done: 3)), 2);
  });
}
