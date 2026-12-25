import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/motion/watch_builds.dart';
import '../../../support/motion/watch_paints.dart';
import '../../../support/pump/pump_cursor.dart';

const Duration _frame = Duration(milliseconds: 40);

void main() {
  testWidgets('selecting another card and sliding to it builds no card again', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    final built = watchBuilds();

    container.read(selectedTaskProvider.notifier).select('done0');
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(_frame);
    }

    expect(built, contains(BoardCursor));
    expect(built, isNot(contains(TaskCard)));
  });

  testWidgets('while it slides, only the cursor is painted again', (
    tester,
  ) async {
    final container = await pumpCursor(tester, selected: 'task0');
    container.read(selectedTaskProvider.notifier).select('done0');
    // One frame to see where it goes, and one to begin.
    await tester.pump();
    await tester.pump();

    final painted = await watchPaints(() => tester.pump(_frame));

    expect(painted.map((object) => object.runtimeType), [RenderCustomPaint]);
  });
}
