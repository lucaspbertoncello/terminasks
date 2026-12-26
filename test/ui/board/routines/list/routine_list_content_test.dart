import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_routine_list.dart';
import '../../../../support/routines/sample_part.dart';

void main() {
  testWidgets('the screen reader hears the routine and which one each button '
      'is of', (tester) async {
    await pumpLoggedList(tester, routines: routinesOf(['bed']));

    for (final label in [
      'Arrumar a cama',
      'todo dia · 07:00–07:15',
      'Editar Arrumar a cama',
      'Parar Arrumar a cama',
    ]) {
      expect(find.bySemanticsLabel(label), findsOne, reason: label);
    }
  }, variant: onWindows);

  testWidgets('a `when` that does not fit goes on in a second line, and the '
      'line grows with the tag and the buttons in its middle', (tester) async {
    final part = samplePart(
      weekdays: Weekdays(const [1, 2, 3, 5, 6]),
      startTime: ClockTime(18, 30),
      endTime: ClockTime(19, 30),
    );
    await pumpCategoriesPanel(
      tester,
      loggedRoutineList(
        [(part: part, changesOn: Day(2026, 12, 29))],
        categories: [
          Category(
            id: 'c1',
            name: 'Trabalho de consultoria',
            color: CategoryColor.green,
          ),
        ],
      ),
    );

    final line = tester.getRect(listPart('routine:r1'));
    expect(tester.getSize(routinePart('r1', 'when')).height, 48);
    expect(line.height, greaterThan(54));
    for (final name in ['category', 'edit', 'stop']) {
      expect(
        tester.getCenter(routinePart('r1', name)).dy,
        moreOrLessEquals(line.center.dy, epsilon: 0.5),
        reason: name,
      );
    }
    expect(tester.takeException(), isNull);
  }, variant: onWindows);

  testWidgets('without any routine it says so, over `+ nova tarefa fixa`', (
    tester,
  ) async {
    await pumpCategoriesPanel(tester, loggedRoutineList(const []));

    expect(
      find.text(
        'nenhuma tarefa fixa ainda. crie uma pelo formulário, no campo '
        'repetir.',
      ),
      findsOne,
    );
    expect(listPart('new'), findsOne);
  }, variant: onWindows);
}
