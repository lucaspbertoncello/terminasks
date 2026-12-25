import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/filters/filter_counts_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  final occurrence = occurrenceOf(samplePart(), Day(2026, 12, 24));

  /// A day with an ordinary task, with no category and no description, and a
  /// day of a routine that nobody touched.
  Future<ProviderContainer> filteredBy(BoardFilter filter) async {
    final container = await boardContainer(
      tasks: [sampleTask()],
      parts: [samplePart()],
      categories: [waterCategory],
      filter: filter,
    );
    await boardLoaded(container);
    return container;
  }

  List<String> shownIn(ProviderContainer container) {
    return [
      for (final column in container.read(boardProvider).requireValue.columns)
        for (final task in column.tasks) task.id,
    ];
  }

  for (final (name, filter) in [
    ('its category', BoardFilter.empty.toggled(FilterFacet.category, 'c1')),
    ('a word of its description', BoardFilter.empty.withText('varanda')),
  ]) {
    test('with $name, a day that nobody touched is shown', () async {
      final container = await filteredBy(filter);

      expect(shownIn(container), [occurrence.id]);
      final board = container.read(boardProvider).requireValue;
      expect((board.shownCount, board.dayCount), (1, 2));
    });
  }

  test('with another category, it is out', () async {
    final container = await filteredBy(
      BoardFilter.empty.toggled(FilterFacet.category, noCategoryCode),
    );

    expect(shownIn(container), ['t1']);
  });

  test('counts in the options', () async {
    final container = await filteredBy(BoardFilter.empty);

    expect(container.read(filterCountsProvider(FilterFacet.category)), {
      'c1': 1,
      noCategoryCode: 1,
    });
    expect(container.read(filterCountsProvider(FilterFacet.status)), {
      'todo': 2,
    });
  });
}
