import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/filter_match_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('follows the filter, and a category that is gone counts as '
      'none', () async {
    final category = todayScene().categories.first;
    final container = await boardContainer(categories: [category]);
    await boardLoaded(container);
    final loose = sampleTask().copyWith(categoryId: () => 'gone');
    final inside = sampleTask().copyWith(categoryId: () => category.id);
    List<bool> passing() => [
      for (final task in [loose, inside])
        container.read(filterMatchProvider)(task),
    ];
    expect(passing(), [true, true]);

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.category, noCategoryCode);

    expect(passing(), [true, false]);
  });
}
