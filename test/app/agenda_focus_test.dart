import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/focus_task.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_tone_key.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _tuesday = Day(2026, 12, 22);
final Day _today = Day(2026, 12, 24);

/// Whether the focus is with the app itself, on nothing that is seen.
bool _isWithFrame() => FocusManager.instance.primaryFocus is FocusScopeNode;

/// Gives the focus to what holds [part], such as a box.
Future<void> _focusOn(WidgetTester tester, Finder part) async {
  final node = Focus.of(tester.element(part))..requestFocus();
  await tester.pump();
  expect(node.hasPrimaryFocus, isTrue);
}

void main() {
  testWidgets('a deleted task takes the focus with it: the one that had it '
      'before does not get it, nothing is selected, and the keys work', (
    tester,
  ) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('a', start: 9, end: 10),
        timedTask('b', start: 11, end: 12),
      ],
    );
    await focusTask(tester, 'a');
    await clickOn(tester, agendaBlock('b'));
    await settleLayer(tester);
    expect(container.read(selectedTaskProvider), 'b');

    await clickOnForm(tester, 'delete');
    await clickOn(tester, formPart('deleteConfirm'));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(agendaBlock('b'), findsNothing);
    expect(_isWithFrame(), isTrue);
    expect(container.read(selectedTaskProvider), isNull);
    expect(await pressToneKey(tester), isTrue);
    expect(container.read(toneProvider), Tone.light);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }, variant: onWindows);

  testWidgets('a task that goes to another day keeps the focus there', (
    tester,
  ) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('a', start: 9, end: 10),
        lateTask('b', from: Day(2026, 12, 17)),
      ],
    );
    await focusTask(tester, 'a');
    await focusTask(tester, 'b');
    expect(hasFocus(tester, agendaChip('b')), isTrue);

    await container.read(taskActionsProvider).toggle('b');
    await waitForDatabase(tester);

    expect(agendaChip('b'), findsNothing);
    expect(hasFocus(tester, agendaBlock('b')), isTrue);
  }, variant: onWindows);

  testWidgets('from the box of a task that changes its form, the focus goes to '
      'the task', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('a', start: 9, end: 10),
        lateTask('b', from: Day(2026, 12, 17)),
      ],
    );
    await focusTask(tester, 'a');
    await _focusOn(tester, agendaChip('b', 'box'));

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await waitForDatabase(tester);

    expect(hasFocus(tester, agendaBlock('b')), isTrue);
    expect(
      FocusManager.instance.primaryFocus,
      tester.container().read(cardFocusProvider('b')),
    );
  }, variant: onWindows);

  testWidgets('the box of a task that stays where it is keeps the focus', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: [sampleTask()]);
    final box = agendaBlock('t1', 'box');
    await _focusOn(tester, box);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await waitForDatabase(tester);

    expect(find.bySemanticsLabel('Reabrir: Regar as plantas'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, Focus.of(tester.element(box)));
  }, variant: onWindows);

  testWidgets('another week without the task leaves the focus with the app', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        sampleTask(),
        timedTask(
          'done',
          start: 9,
          end: 10,
          day: _tuesday,
        ).copyWith(status: TaskStatus.done),
      ],
    );
    await focusTask(tester, 'done');
    await focusTask(tester, 't1');

    await openInAgenda(tester, _today.addDays(7));

    expect(_isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('the ring of a chip is seen above and below it, in its strip', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: [anyTimeTask('any')]);
    final title = agendaChip('any', 'title');
    await pressTab(tester);
    await focusTask(tester, 'any');
    await tester.pumpAndSettle();
    final accent = clayPalette(Tone.dark).accent;

    final photo = await capturePixels(tester);

    final Rect(:top, :bottom, :center) = tester.getRect(title);
    final column = photo.column(center.dx.round());
    expect(column.sublist(top.round() - 3, top.round()), contains(accent));
    expect(
      column.sublist(bottom.round(), bottom.round() + 3),
      contains(accent),
    );
  }, variant: onWindows);
}
