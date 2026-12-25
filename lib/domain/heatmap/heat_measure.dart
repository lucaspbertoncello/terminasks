import 'package:terminasks/domain/heatmap/heat_day.dart';

/// What the color of a day measures.
enum HeatMeasure {
  /// How many tasks are done.
  done(code: 'done', label: 'feitas'),

  /// How long the done ones took.
  hours(code: 'hours', label: 'horas'),

  /// How much of the day is done.
  rate(code: 'rate', label: 'conclusão');

  const HeatMeasure({required this.code, required this.label});

  /// What is saved for this measure.
  final String code;

  /// The name of this measure on screen.
  final String label;

  /// What [day] is worth in this measure: the done ones, the minutes, or the
  /// done ones over the total, which is 0 without a task.
  double valueOf(HeatDay day) => switch (this) {
    HeatMeasure.done => day.done.toDouble(),
    HeatMeasure.hours => day.minutes.toDouble(),
    HeatMeasure.rate => day.total == 0 ? 0 : day.done / day.total,
  };
}
