import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/hero/day_summary.dart';

import '../../../support/fonts/letters_row.dart';
import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pump/pump_date.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/tasks/tasks_in.dart';

Finder _part(String name) => find.byKey(ValueKey(name));

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    testWidgets('in ${font.name}, `hoje` stands on the row of the weekday, and '
        'the seconds on that of the hour', (tester) async {
      await pumpThemed(
        tester,
        Align(alignment: Alignment.topLeft, child: measuredDate()),
        font: font,
      );

      double rowOf(Finder text) => lettersRow(tester, text, font);
      expect(rowOf(find.text('hoje')), rowOf(find.text('quinta-feira')));
      expect(rowOf(_part('seconds')), rowOf(_part('time')));
    });

    testWidgets('in ${font.name}, the bar ends 1 px below the row of the '
        'percentage', (tester) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: DaySummary(
            progress: DayProgress(tasksIn([TaskStatus.done, TaskStatus.todo])),
          ),
        ),
        font: font,
      );

      expect(
        tester.getRect(_part('bar')).bottom,
        lettersRow(tester, find.text('50%'), font) + 1,
      );
    });
  }
}
