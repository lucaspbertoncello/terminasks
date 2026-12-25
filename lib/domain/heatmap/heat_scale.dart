import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';

const int _emptyLevel = 0;
const int _topLevel = 4;

// With up to four different values there are no quarters to rank by: each value
// takes a level of its own, by how many there are.
const Map<int, List<int>> _levelsOfFew = {
  0: [],
  1: [2],
  2: [1, 3],
  3: [1, 2, 4],
  4: [1, 2, 3, 4],
};

// The shares of the active days where the levels 2, 3 and 4 start.
const List<double> _quarters = [0.25, 0.5, 0.75];

// The rates from which a day that is not all done takes the levels 3 and 2.
const double _rateOfLevel3 = 0.67;
const double _rateOfLevel2 = 0.34;

/// How strong the color of a day is, from 0 to 4, against the other days of the
/// year.
final class HeatScale {
  /// Creates the scale of [measure] from the [days] of a year, of which only
  /// the ones with a value above zero count.
  factory HeatScale.of(HeatMeasure measure, Iterable<HeatDay> days) {
    final values = [
      for (final day in days)
        if (measure.valueOf(day) > 0) measure.valueOf(day),
    ]..sort();
    final different = values.toSet();
    final levels = _levelsOfFew[different.length];
    if (levels != null) {
      return HeatScale._(measure, Map.fromIterables(different, levels), []);
    }
    return HeatScale._(measure, const {}, [
      for (final share in _quarters) values[(values.length * share).ceil() - 1],
    ]);
  }

  const HeatScale._(this._measure, this._levels, this._cuts);

  final HeatMeasure _measure;

  // The level of each value, when there are few.
  final Map<double, int> _levels;

  // The values that a day has to pass to go up a level, when there are many.
  final List<double> _cuts;

  /// The level of [day]: 0 when it has no value. The rate has fixed steps, and
  /// does not look at the year.
  int levelOf(HeatDay day) {
    final value = _measure.valueOf(day);
    if (value <= 0) {
      return _emptyLevel;
    }
    if (_measure == HeatMeasure.rate) {
      return _rateLevel(value);
    }
    if (_cuts.isNotEmpty) {
      return 1 + _cuts.where((cut) => value > cut).length;
    }
    return _levels[value] ?? _topLevel;
  }
}

int _rateLevel(double rate) => switch (rate) {
  >= 1 => _topLevel,
  >= _rateOfLevel3 => 3,
  >= _rateOfLevel2 => 2,
  _ => 1,
};
