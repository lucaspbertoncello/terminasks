import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/show_tooltip.dart';
import '../../../../support/pixels/opacity_around.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

/// What the button [name] says.
Finder _said(String name, String label) {
  return find.descendant(of: formPart(name), matching: find.text(label));
}

void main() {
  testWidgets('a fixed task is a tarefa fixa, in its title and in its name', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('plants'));

    expect(tester.getSize(formPart('title')).width, 180);
    expect(find.semantics.byLabel('Editar tarefa fixa'), findsOne);
  });

  testWidgets('its day is seen at 70%, without the arrow, and no click opens '
      'the calendar', (tester) async {
    await pumpTaskForm(tester, form: routineForm('plants'));

    await clickOnForm(tester, 'dayField');

    expect(opacityAround(tester, find.text('24/12/2026')), 0.7);
    expect(
      find.descendant(
        of: formPart('dayField'),
        matching: find.byType(TerminalGlyph),
      ),
      findsNothing,
    );
    expect(formPart('calendar'), findsNothing);
  });

  testWidgets('its day says why it is locked, under a forbidden cursor', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('plants'));

    await showTooltip(tester, tester.getCenter(formPart('dayField')));

    expect(find.text('tarefa fixa: o dia não muda'), findsOneWidget);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('its foot saves in all the days or only in this one', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: routineForm('plants'));

    expect(_said('onlyThisDay', 'só neste dia'), findsOneWidget);
    expect(_said('submit', 'em todos'), findsOneWidget);
    await clickOnForm(tester, 'onlyThisDay');
    await clickOnForm(tester, 'submit');

    expect(shown.log, ['saveOnlyThisDay', 'save']);
  });

  testWidgets('on a day that passed, the main button says since today', (
    tester,
  ) async {
    final past = routineForm('plants', day: Day(2026, 12, 23));

    await pumpTaskForm(tester, form: past);

    expect(_said('submit', 'em todos, desde hoje'), findsOneWidget);
    final submit = tester.getRect(formPart('submit'));
    expect((submit.width, submit.right), (204, 1241));
  });

  testWidgets('only this day without a title gives the focus to the title', (
    tester,
  ) async {
    await pumpTaskForm(
      tester,
      form: routineForm('plants').copyWith(title: ''),
      outcome: TaskFormOutcome.titleMissing,
      hasTitleFocus: false,
    );

    await clickOnForm(tester, 'onlyThisDay');

    expect(hasFocus(tester, formPart('titleField')), isTrue);
  });

  testWidgets('with another repetition, only this day is locked at 42% until '
      'the one it opened with is back', (tester) async {
    final shown = await pumpTaskForm(tester, form: routineForm('plants'));
    final label = _said('onlyThisDay', 'só neste dia');

    await clickOnForm(tester, 'repeat:every');
    await clickOnForm(tester, 'onlyThisDay');

    expect(opacityAround(tester, label), 0.42);
    expect(shown.log, ['repeat everyDay']);

    await clickOnForm(tester, 'repeat:week');
    await clickOnForm(tester, 'onlyThisDay');

    expect(opacityAround(tester, label), 1);
    expect(shown.log.last, 'saveOnlyThisDay');
  });

  testWidgets('locked, only this day says why, under a forbidden cursor', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('plants'));
    const why = 'mudar a repetição vale para todos os dias';
    final mouse = await addMouse(tester);
    Future<void> stopOnIt() async {
      await mouse.moveTo(Offset.zero);
      await mouse.moveTo(tester.getCenter(formPart('onlyThisDay')));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
    }

    await stopOnIt();
    expect(find.text(why), findsNothing);
    // By touch: the mouse of this test is the one that stops on the button.
    await tester.tap(formPart('repeat:none'));
    await tester.pumpAndSettle();
    await stopOnIt();

    expect(find.text(why), findsOneWidget);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('the days show under the choices, 15 px below them', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('gym'));

    final choice = tester.getRect(formPart('repeat:pick'));
    final monday = tester.getRect(formPart('weekday:1'));

    expect(monday.top - choice.bottom, 15);
    expect(monday.size, const Size(32, 32));
  });
}
