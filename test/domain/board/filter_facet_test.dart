import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  test('each facet has a code, a name and a name for all of it', () {
    expect(
      FilterFacet.values.map(
        (facet) => (facet.code, facet.label, facet.allLabel),
      ),
      [
        ('category', 'categoria', 'todas'),
        ('priority', 'prioridade', 'todas'),
        ('shift', 'turno', 'todos'),
        ('status', 'status', 'todos'),
      ],
    );
  });

  test('a task has one code in each facet', () {
    final task = sampleTask().copyWith(
      categoryId: () => 'c1',
      priority: TaskPriority.extreme,
    );
    String codeOf(FilterFacet facet) =>
        facetCode(facet, task, categoryIds: {'c1'});

    expect(FilterFacet.values.map(codeOf), ['c1', '4', 'morning', 'todo']);
  });

  for (final categoryId in [null, 'apagada']) {
    test('the category $categoryId counts as none', () {
      final task = sampleTask().copyWith(categoryId: () => categoryId);

      expect(
        facetCode(FilterFacet.category, task, categoryIds: {'c1'}),
        noCategoryCode,
      );
    });
  }
}
