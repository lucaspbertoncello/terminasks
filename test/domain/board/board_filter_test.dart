import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_counts.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_board.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  for (final (index, entry) in oracleBoardCases('filters').indexed) {
    test('filter $index: ${entry['filter']}', () {
      final filter = oracleBoardFilter(entry['filter']);
      final tasks = oracleBoardTasks();
      final categoryIds = oracleBoardCategoryIds();
      final counts = entry['counts'] as Map<String, Object?>;

      expect(filter.isActive, entry['isActive']);
      expect(
        tasks
            .where((task) => filter.matches(task, categoryIds: categoryIds))
            .map((task) => task.id),
        entry['ids'],
      );
      for (final MapEntry(key: facet, value: name)
          in oracleFacetNames.entries) {
        final expected = counts[name] as Map<String, Object?>;

        expect(filterCounts(tasks, filter, facet, categoryIds: categoryIds), {
          for (final MapEntry(:key, :value) in expected.entries)
            oracleFacetCode(facet, key): value,
        }, reason: name);
      }
    });
  }

  final full = BoardFilter.empty
      .toggled(FilterFacet.category, 'c1')
      .toggled(FilterFacet.category, 'apagada')
      .toggled(FilterFacet.category, noCategoryCode)
      .toggled(FilterFacet.priority, '4')
      .withText('plantas');

  test('toggling puts the option and then takes it, on a new filter', () {
    final one = BoardFilter.empty.toggled(FilterFacet.shift, 'morning');

    expect(one.chosen(FilterFacet.shift), {'morning'});
    expect(one.toggled(FilterFacet.shift, 'morning'), BoardFilter.empty);
    expect(one.chosen(FilterFacet.shift), {'morning'});
    expect(BoardFilter.empty.chosen(FilterFacet.shift), isEmpty);
  });

  test('every column may be there until a status is chosen, and then only its '
      'own', () {
    final done = BoardFilter.empty.toggled(FilterFacet.status, 'done');

    expect(TaskStatus.values.where(full.showsColumn), TaskStatus.values);
    expect(TaskStatus.values.where(done.showsColumn), [TaskStatus.done]);
  });

  test('the chosen options cannot be changed from outside', () {
    expect(
      () => full.chosen(FilterFacet.priority).add('1'),
      throwsUnsupportedError,
    );
    expect(
      () => BoardFilter.empty.chosen(FilterFacet.status).add('done'),
      throwsUnsupportedError,
    );
  });

  test('clearing empties only that facet', () {
    final cleared = full.cleared(FilterFacet.category);

    expect(cleared.chosen(FilterFacet.category), isEmpty);
    expect(cleared.chosen(FilterFacet.priority), {'4'});
    expect(cleared.text, 'plantas');
  });

  test('forgets the categories that are gone, and keeps "no category"', () {
    final kept = full.onlyWith({'c1'});

    expect(kept.chosen(FilterFacet.category), {'c1', noCategoryCode});
    expect(kept.chosen(FilterFacet.priority), {'4'});
    expect(kept.text, 'plantas');
  });

  test('one facet alone does not look at the others nor at the text', () {
    const ids = {'c1'};
    final other = BoardFilter.empty.toggled(FilterFacet.category, 'c1');

    expect(full.matches(sampleTask(), categoryIds: ids), isFalse);
    expect(
      full.matchesFacet(FilterFacet.category, sampleTask(), categoryIds: ids),
      isTrue,
    );
    expect(
      other.matchesFacet(FilterFacet.category, sampleTask(), categoryIds: ids),
      isFalse,
    );
  });

  test('a text of spaces does not filter', () {
    final blank = BoardFilter.empty.withText('   ');

    expect(blank.isActive, isFalse);
    expect(blank.matches(sampleTask(), categoryIds: const {}), isTrue);
  });

  test('two filters with the same choices and text are equal', () {
    final a = BoardFilter.empty
        .toggled(FilterFacet.priority, '4')
        .toggled(FilterFacet.priority, '3');
    final b = BoardFilter.empty
        .toggled(FilterFacet.priority, '3')
        .toggled(FilterFacet.priority, '4');

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(a.withText('x')));
    expect(a, isNot(a.toggled(FilterFacet.status, 'done')));
    expect(
      BoardFilter.empty.toggled(FilterFacet.category, 'c1'),
      isNot(BoardFilter.empty.toggled(FilterFacet.category, 'c2')),
    );
    expect(a.cleared(FilterFacet.priority), BoardFilter.empty);
  });
}
