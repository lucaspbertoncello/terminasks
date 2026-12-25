import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const double _pixelRatio = 1.25;

void main() {
  testWidgets('at 125% the columns, their titles and their cards are on whole '
      'pixels', (tester) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: [sampleTask()])),
      pixelRatio: _pixelRatio,
    );

    expectWholePixels([
      for (final code in ['todo', 'doing', 'done'])
        tester.getRect(find.byKey(ValueKey('column:$code'))),
      for (final part in ['title', 'count'])
        for (final code in ['todo', 'doing', 'done'])
          tester.getRect(
            find
                .descendant(
                  of: find.byKey(ValueKey('column:$code')),
                  matching: find.byKey(ValueKey(part)),
                )
                .last,
          ),
      tester.getRect(cardPart('t1')),
    ], _pixelRatio);
  });

  testWidgets('at 125%, after the block is dragged 7 px, the border of a card '
      'is still one clean pixel', (tester) async {
    await pumpBoardColumns(
      tester,
      testBoard(testColumns(tasks: tasksInARow(TaskStatus.todo, 20))),
      pixelRatio: _pixelRatio,
    );
    final bar = tester.getRect(find.byKey(const ValueKey('scrollbar')).first);
    final before = tester.getTopLeft(cardPart('task2')).dy;

    await tester.dragFrom(
      bar.topCenter + const Offset(0, 20),
      const Offset(0, 7),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    final card = tester.getRect(cardPart('task2'));
    expect(card.top, lessThan(before));
    final photo = await capturePixels(tester);
    final top = (card.top * _pixelRatio).round();
    final colors = clayPalette(Tone.dark);
    final column = photo.column((card.center.dx * _pixelRatio).round());
    expect(column.sublist(top - 2, top + 3), [
      colors.bg,
      colors.bg,
      colors.line,
      colors.bg2,
      colors.bg2,
    ]);
  }, variant: onWindows);
}
