import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';

void main() {
  test('each measure has its code and its name on screen', () {
    expect(
      [for (final measure in HeatMeasure.values) (measure.code, measure.label)],
      [('done', 'feitas'), ('hours', 'horas'), ('rate', 'conclusão')],
    );
  });

  test('a day is worth its done ones, its minutes or its rate', () {
    const day = HeatDay(total: 4, done: 3, minutes: 90, doneByCategory: {});

    expect(HeatMeasure.done.valueOf(day), 3);
    expect(HeatMeasure.hours.valueOf(day), 90);
    expect(HeatMeasure.rate.valueOf(day), 0.75);
  });

  test('a day without a task is worth nothing in any measure', () {
    for (final measure in HeatMeasure.values) {
      expect(measure.valueOf(HeatDay.none), 0);
    }
  });
}
