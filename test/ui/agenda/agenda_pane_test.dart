import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/click_on.dart';
import '../../support/input/scroll_with_two_fingers.dart';
import '../../support/input/show_tooltip.dart';
import '../../support/input/turn_wheel.dart';
import '../../support/look/agenda_state.dart';
import '../../support/pixels/style_of.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('a day of the header asks to be opened', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);

    await clickOn(tester, _part('header:2026-12-25'));

    expect(calls, ['touched', 'open 2026-12-25']);
  });

  testWidgets('a size that was changed can be restored', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agendaSized'), calls: calls);

    await clickOn(tester, _part('restore'));

    expect(calls, ['restore']);
  });

  testWidgets('the standard size has nothing to restore', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);

    await clickOn(tester, _part('restore'));

    expect(calls, isEmpty);
  });

  testWidgets('the wheel, a press and two fingers in what scrolls tell that it '
      'was touched', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);
    final onHours = tester.getCenter(_part('column:2026-12-22'));
    final onHeader = tester.getCenter(_part('corner'));
    final onBar = tester.getCenter(_part('scrollbar'));

    for (final place in [onHours, onHeader, onBar]) {
      calls.clear();
      await turnWheel(tester, place, const Offset(0, 30));
      expect(calls, ['touched']);

      calls.clear();
      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(calls, ['touched']);

      calls.clear();
      await scrollWithTwoFingers(tester, place);
      await tester.pumpAndSettle();
      expect(calls, ['touched']);
    }
  }, variant: onWindows);

  testWidgets('a click on the bar above does not', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);

    await clickOn(tester, _part('weekText'));
    await scrollWithTwoFingers(tester, tester.getCenter(_part('sizeHint')));

    expect(calls, isEmpty);
  });

  testWidgets('a failed reading is told in the middle of the bar, in red', (
    tester,
  ) async {
    await pumpAgenda(tester, agendaState('agenda'), hasFailed: true);

    expect(_part('sizeHint'), findsNothing);
    expect(styleOf(tester, readFailureText)!.color, clayPalette(Tone.dark).red);
  });

  testWidgets('without a week yet, the grid is empty and says nothing', (
    tester,
  ) async {
    final state = agendaState('agenda');

    await pumpAgenda(
      tester,
      state,
      week: agendaWeek(const [], openDay: state.openDay, today: state.openDay),
    );

    expect(find.text(readFailureText), findsNothing);
    expect(_part('anyTime'), findsNothing);
    expect(_part('late'), findsNothing);
    expect(_part('column:2026-12-27'), findsOneWidget);
  });

  testWidgets('the tooltip of the button says its key', (tester) async {
    await pumpAgenda(tester, agendaState('agendaSized'));

    await showTooltip(tester, tester.getCenter(_part('restore')));

    expect(find.text('voltar ao tamanho padrão (0)'), findsOneWidget);
  });

  testWidgets('the screen reader hears the agenda and its days, with the open '
      'one marked, and no name of an hour', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpAgenda(tester, agendaState('agenda'));

    expect(find.bySemanticsLabel('Agenda'), findsOneWidget);
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('quinta-feira, 24 de dezembro'),
      ),
      matchesSemantics(
        label: 'quinta-feira, 24 de dezembro',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('sexta-feira, 25 de dezembro')),
      matchesSemantics(
        label: 'sexta-feira, 25 de dezembro',
        hasToggledState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    expect(find.bySemanticsLabel(RegExp(r'\d\d:00')), findsNothing);
    handle.dispose();
  });

  testWidgets('another open day is the one that is marked and wider', (
    tester,
  ) async {
    final state = agendaState('agendaNextWeek');
    await pumpAgenda(tester, state);

    final open = tester.getSize(_part('column:${state.openDay.code}')).width;
    final other = tester
        .getSize(_part('column:${Day(2026, 12, 28).code}'))
        .width;

    expect(open / other, closeTo(1.7, 0.02));
  });
}
