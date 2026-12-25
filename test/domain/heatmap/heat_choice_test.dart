import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

final BoardFilter _home = BoardFilter.empty.toggled(
  FilterFacet.category,
  'home',
);

void main() {
  const standard = HeatChoice();

  test('the standard choice is the done ones of a month, of everything', () {
    expect(standard.measure, HeatMeasure.done);
    expect(standard.unit, HeatUnit.month);
    expect(standard.filter, BoardFilter.empty);
  });

  test('what was saved comes back', () {
    final choice = HeatChoice.fromSaved(
      measure: 'hours',
      unit: 'week',
      categories: saveFilter(_home.toggled(FilterFacet.category, 'none')),
    );

    expect(choice.measure, HeatMeasure.hours);
    expect(choice.unit, HeatUnit.week);
    expect(choice.filter.chosen(FilterFacet.category), {'home', 'none'});
  });

  test('nothing saved gives the standard', () {
    expect(HeatChoice.fromSaved(), standard);
  });

  test('an unknown measure does not spoil the rest', () {
    final choice = HeatChoice.fromSaved(
      measure: 'weight',
      unit: 'year',
      categories: saveFilter(_home),
    );

    expect(choice, HeatChoice(unit: HeatUnit.year, filter: _home));
  });

  test('an unknown unit does not spoil the rest', () {
    final choice = HeatChoice.fromSaved(
      measure: 'rate',
      unit: 'decade',
      categories: saveFilter(_home),
    );

    expect(choice, HeatChoice(measure: HeatMeasure.rate, filter: _home));
  });

  test('categories that cannot be read give all of them', () {
    final choice = HeatChoice.fromSaved(unit: 'day', categories: '{not json');

    expect(choice, const HeatChoice(unit: HeatUnit.day));
  });

  test('a category that is not known stays in the choice', () {
    final choice = HeatChoice.fromSaved(categories: '{"category":["gone"]}');

    expect(choice.filter.chosen(FilterFacet.category), {'gone'});
  });

  test('a copy changes only what it is given', () {
    final copy = HeatChoice(filter: _home).copyWith(unit: HeatUnit.day);

    expect(copy, HeatChoice(unit: HeatUnit.day, filter: _home));
    expect(
      copy.copyWith(measure: HeatMeasure.rate, filter: BoardFilter.empty),
      const HeatChoice(measure: HeatMeasure.rate, unit: HeatUnit.day),
    );
    expect(copy.copyWith(), copy);
  });

  test('two choices are equal only when the three parts are', () {
    final choice = HeatChoice(filter: _home);

    expect(choice, HeatChoice(filter: _home));
    expect(choice.hashCode, HeatChoice(filter: _home).hashCode);
    expect(choice, isNot(standard));
    expect(choice, isNot(choice.copyWith(unit: HeatUnit.week)));
    expect(choice, isNot(choice.copyWith(measure: HeatMeasure.hours)));
  });
}
