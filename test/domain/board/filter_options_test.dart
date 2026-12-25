import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

void main() {
  final categories = [
    Category(id: 'c2', name: 'São João', color: CategoryColor.green),
    Category(id: 'c1', name: 'Casa', color: CategoryColor.blue),
    Category(id: 'c3', name: 'Lazer', color: CategoryColor.red),
  ];

  List<String> namesOf(FilterFacet facet) =>
      filterOptions(facet, categories).map((option) => option.name).toList();

  String summaryOf(FilterFacet facet, List<String> codes) {
    var filter = BoardFilter.empty;
    for (final code in codes) {
      filter = filter.toggled(facet, code);
    }
    return filterSummary(facet, filter, categories);
  }

  test('the categories come in their order, and then none of them', () {
    expect(filterOptions(FilterFacet.category, categories), [
      (code: 'c2', name: '+são-joão'),
      (code: 'c1', name: '+casa'),
      (code: 'c3', name: '+lazer'),
      (code: noCategoryCode, name: 'sem categoria'),
    ]);
  });

  test('the priorities go from the highest', () {
    expect(filterOptions(FilterFacet.priority, categories), [
      (code: '4', name: '!extreme'),
      (code: '3', name: '!alta'),
      (code: '2', name: '!média'),
      (code: '1', name: '!baixa'),
    ]);
  });

  test('the shifts and the statuses come in their order', () {
    expect(namesOf(FilterFacet.shift), [
      'manhã',
      'tarde',
      'noite',
      'qualquer momento',
    ]);
    expect(filterOptions(FilterFacet.status, categories), [
      (code: 'late', name: 'atrasado'),
      (code: 'todo', name: 'a fazer'),
      (code: 'doing', name: 'fazendo'),
      (code: 'done', name: 'feito'),
    ]);
  });

  test('the chosen names come in the order of the options, however many', () {
    var filter = BoardFilter.empty;
    for (final code in ['c3', 'apagada', 'c1', 'c2']) {
      filter = filter.toggled(FilterFacet.category, code);
    }

    expect(chosenNames(FilterFacet.category, filter, categories), [
      '+são-joão',
      '+casa',
      '+lazer',
    ]);
    expect(chosenNames(FilterFacet.status, filter, categories), isEmpty);
  });

  test('with no choice, the summary says all', () {
    expect(FilterFacet.values.map((facet) => summaryOf(facet, const [])), [
      'todas',
      'todas',
      'todos',
      'todos',
    ]);
  });

  test('one or two choices are named in the order of the options', () {
    expect(summaryOf(FilterFacet.category, ['c1']), '+casa');
    expect(summaryOf(FilterFacet.category, ['c3', 'c1']), '+casa, +lazer');
  });

  test('three or more choices are counted', () {
    expect(summaryOf(FilterFacet.category, ['c1', 'c2', 'c3']), '3 escolhidas');
    expect(summaryOf(FilterFacet.priority, ['1', '2', '3']), '3 escolhidas');
    expect(
      summaryOf(FilterFacet.shift, ['morning', 'evening', 'any']),
      '3 escolhidos',
    );
    expect(
      summaryOf(FilterFacet.status, ['late', 'todo', 'doing', 'done']),
      '4 escolhidos',
    );
  });

  test('a choice that is no longer an option is not told', () {
    expect(summaryOf(FilterFacet.category, ['apagada']), 'todas');
  });
}
