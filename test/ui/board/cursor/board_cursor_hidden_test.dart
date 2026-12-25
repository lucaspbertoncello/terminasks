import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cursor.dart';

const Duration _soon = Duration(milliseconds: 50);

void main() {
  testWidgets('the cursor is already around a card that changed its place '
      'while the window was hidden', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');

    hideWindow(tester);
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    showWindow(tester);
    await tester.pump();

    expect(await isFramed(tester, 'task1'), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the window hidden in the middle of a slide shows the end of it '
      'in the first frame', (tester) async {
    final container = await pumpCursor(tester, selected: 'task0');
    container.read(selectedTaskProvider.notifier).select('task2');
    await tester.pump();
    await tester.pump();
    await tester.pump(_soon);
    expect(await isFramed(tester, 'task2'), isFalse);

    hideWindow(tester);
    showWindow(tester);
    await tester.pump();

    expect(await isFramed(tester, 'task2'), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the window hidden while the cursor goes away comes back without '
      'it', (tester) async {
    final container = await pumpCursor(tester, selected: 'task0');
    container.read(selectedTaskProvider.notifier).clear();
    await tester.pump();
    await tester.pump();
    await tester.pump(_soon);
    expect(drawnCursor(tester)?.opacity, inExclusiveRange(0, 1));

    hideWindow(tester);
    showWindow(tester);
    await tester.pump();

    expect(drawnCursor(tester)?.opacity ?? 0, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
