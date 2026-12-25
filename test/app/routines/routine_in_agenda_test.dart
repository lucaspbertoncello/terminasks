import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../support/database/routine_form_scene.dart';
import '../../support/input/click_on.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';

void main() {
  testWidgets('an app that opens on the agenda opens the form of a routine '
      'from its block', (tester) async {
    await pumpDay(
      tester,
      parts: [
        samplePart(startTime: ClockTime(14, 0), endTime: ClockTime(15, 0)),
      ],
      categories: [waterCategory],
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );

    await clickOn(tester, agendaBlock(todayRoutineId));
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    // Only the form of a routine asks how much of it to save.
    expect(formPart('onlyThisDay'), findsOneWidget);
  }, variant: onWindows);
}
