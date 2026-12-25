import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_counts.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  final tasks = [
    sampleTask(),
    sampleTask(id: 't2').copyWith(status: TaskStatus.done),
    sampleTask(id: 't3').copyWith(title: 'Lavar a louça'),
  ];

  test('counts with the other facets and the text as they are', () {
    final filter = BoardFilter.empty
        .toggled(FilterFacet.status, 'done')
        .withText('plantas');

    expect(
      filterCounts(tasks, filter, FilterFacet.status, categoryIds: const {}),
      {'todo': 1, 'done': 1},
    );
    expect(
      filterCounts(tasks, filter, FilterFacet.priority, categoryIds: const {}),
      {'2': 1},
    );
  });
}
