import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/shared/dashed_frame/dashed_frame.dart';
import 'package:terminasks/ui/shared/tag/routine_tag.dart';

import '../../../support/input/click_on.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

const String _today = 'r1@2026-12-24';
const String _yesterday = 'r1@2026-12-23';

final Finder _dashes = find.byType(DashedFrame);

void main() {
  testWidgets('the card of a routine has its tag, and today it moves on', (
    tester,
  ) async {
    await pumpDay(tester, parts: [samplePart()], categories: [waterCategory]);

    expect(cardPart(_today, 'move'), findsOneWidget);
    expect(
      find.descendant(of: cardPart(_today), matching: find.byType(RoutineTag)),
      findsOneWidget,
    );
    expect(_dashes, findsNothing);
  });

  for (final status in [TaskStatus.todo, TaskStatus.doing]) {
    testWidgets('a skipped card in ${status.code} has only its box, also for '
        'the screen reader', (tester) async {
      await _pumpYesterday(tester, status);

      expect(
        find.descendant(of: columnOf(status), matching: cardPart(_yesterday)),
        findsOneWidget,
      );
      expect(cardPart(_yesterday, 'move'), findsNothing);
      expect(find.semantics.byLabel(RegExp('^mover para')), findsNothing);
      expect(
        find.semantics.byLabel(
          'Regar as plantas. Tarefa fixa. jardim. Prioridade alta. '
          'Horário pulada.',
        ),
        findsOneWidget,
      );
      expect(
        find.semantics.byLabel('concluir: Regar as plantas'),
        findsOneWidget,
      );
    });
  }

  testWidgets('a skipped card that is completed is one like the others', (
    tester,
  ) async {
    await _pumpYesterday(tester, TaskStatus.todo);
    expect(_dashes, findsOneWidget);

    await clickOn(tester, cardPart(_yesterday, 'box'));
    await waitForDatabase(tester);

    expect(
      find.descendant(
        of: columnOf(TaskStatus.done),
        matching: cardPart(_yesterday),
      ),
      findsOneWidget,
    );
    expect(_dashes, findsNothing);
  });
}

/// Shows the day before today, with the routine left in [status] on it.
Future<void> _pumpYesterday(WidgetTester tester, TaskStatus status) async {
  final day = Day(2026, 12, 23);
  final container = await pumpDay(
    tester,
    tasks: [
      if (status != TaskStatus.todo)
        occurrenceOf(samplePart(), day).copyWith(status: status),
    ],
    parts: [samplePart()],
    categories: [waterCategory],
  );
  container.read(openDayProvider.notifier).open(day);
  await waitForDatabase(tester);
  // The cards of today go away, and then the ones of yesterday come in.
  await tester.pump(dayInDelay);
  await tester.pump(dayIn * 2);
}
