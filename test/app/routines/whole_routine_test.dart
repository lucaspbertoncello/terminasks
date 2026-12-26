import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/is_with_frame.dart';
import '../../support/input/press_tone_key.dart';
import '../../support/input/press_with_control.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

const String _title = 'Regar as plantas';
const String _newTitle = 'Podar a roseira';

/// Opens over the board the form of [target], as the list of the routines does.
Future<void> _open(WidgetTester tester, TaskFormTarget target) async {
  layersOf(tester).open(TaskFormLayer(target));
  await settleLayer(tester);
  expect(formBox, findsOneWidget);
}

Future<void> _pumpRoutine(WidgetTester tester) {
  return pumpDay(tester, parts: [samplePart()], categories: [waterCategory]);
}

void main() {
  testWidgets('a whole routine saved by Ctrl+Enter changes on the board, today '
      'and tomorrow', (tester) async {
    await _pumpRoutine(tester);
    await _open(tester, const RoutineTarget('r1'));
    expect(writtenInForm(tester, 'titleField'), _title);
    await writeText(tester, _newTitle);

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), [_newTitle]);
    await openDayTab(tester, Day(2026, 12, 25));
    expect(cardTitles(tester), [_newTitle]);
    await openDayTab(tester, Day(2026, 12, 23));
    expect(cardTitles(tester), [_title]);
  }, variant: onWindows);

  testWidgets('a new fixed task is created with todo dia', (tester) async {
    await pumpDay(tester);
    await _open(tester, const NewTaskTarget(isRepeated: true));
    await writeText(tester, _newTitle);

    await clickOn(tester, formPart('submit'));
    await settleLayer(tester);

    expect(cardTitles(tester), [_newTitle]);
    await openDayTab(tester, Day(2026, 12, 26));
    expect(cardTitles(tester), [_newTitle]);
  }, variant: onWindows);

  for (final target in const <TaskFormTarget>[
    RoutineTarget('r1'),
    NewTaskTarget(isRepeated: true),
  ]) {
    testWidgets('closed, the form of $target gives the focus to the selected '
        'card, which does not scroll', (tester) async {
      final container = await pumpDay(
        tester,
        tasks: [sampleTask()],
        parts: [samplePart()],
        categories: [waterCategory],
      );
      await clickOn(tester, cardPart('t1', 'title'));
      await settleLayer(tester);
      await _open(tester, target);
      expect(hasFocus(tester, cardPart('t1')), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);

      expect(formBox, findsNothing);
      expect(hasFocus(tester, cardPart('t1')), isTrue);
      expect(container.read(cardFocusProvider('t1')).isQuiet, isTrue);
    }, variant: onWindows);

    testWidgets('with no card selected, the form of $target leaves the focus '
        'with the app', (tester) async {
      await _pumpRoutine(tester);
      await _open(tester, target);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settleLayer(tester);

      expect(isWithFrame(), isTrue);
      expect(await pressToneKey(tester), isTrue);
    }, variant: onWindows);
  }
}
