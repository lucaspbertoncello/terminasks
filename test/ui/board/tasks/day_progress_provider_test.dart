import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/ui/board/tasks/day_progress_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/database/today_board.dart';
import '../../../support/look/today_scene.dart';

void main() {
  test('counts the whole day, whatever the filter shows', () async {
    final scene = todayScene();
    final container = await todayBoard(
      scene,
      filter: BoardFilter.empty
          .toggled(FilterFacet.category, 'pes')
          .toggled(FilterFacet.priority, '3'),
    );
    expect(container.read(dayProgressProvider), DayProgress(const []));

    await boardLoaded(container);

    final progress = container.read(dayProgressProvider);
    expect(progress.total, 12);
    expect(progress.done, 3);
    expect(progress.doing, 2);
  });
}
