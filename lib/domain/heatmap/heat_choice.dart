import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

/// What the person chose for the heatmap.
final class HeatChoice {
  /// Creates the choice; without arguments, the standard one: the done ones of
  /// a month, of every category.
  const HeatChoice({
    this.measure = HeatMeasure.done,
    this.unit = HeatUnit.month,
    this.filter = BoardFilter.empty,
  });

  /// The choice saved in the three texts. A measure or a unit that is unknown,
  /// and categories that cannot be read, give the standard one.
  ///
  /// Any category is taken: `Heatmap.of` forgets the ones that are gone.
  factory HeatChoice.fromSaved({
    String? measure,
    String? unit,
    String? categories,
  }) {
    const standard = HeatChoice();
    return HeatChoice(
      measure:
          HeatMeasure.values
              .where((known) => known.code == measure)
              .firstOrNull ??
          standard.measure,
      unit:
          HeatUnit.values.where((known) => known.code == unit).firstOrNull ??
          standard.unit,
      filter: filterFromSaved(categories),
    );
  }

  /// What the color of a day measures.
  final HeatMeasure measure;

  /// What one click chooses.
  final HeatUnit unit;

  /// The categories that count. Only the category facet of it is ever used.
  final BoardFilter filter;

  /// This choice with the given parts changed.
  HeatChoice copyWith({
    HeatMeasure? measure,
    HeatUnit? unit,
    BoardFilter? filter,
  }) {
    return HeatChoice(
      measure: measure ?? this.measure,
      unit: unit ?? this.unit,
      filter: filter ?? this.filter,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HeatChoice &&
      other.measure == measure &&
      other.unit == unit &&
      other.filter == filter;

  @override
  int get hashCode => Object.hash(measure, unit, filter);

  @override
  String toString() => 'HeatChoice(${measure.code}, ${unit.code}, $filter)';
}
