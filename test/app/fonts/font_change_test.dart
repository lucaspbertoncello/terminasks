import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/font/font_provider.dart';

import '../../support/cursor/drawn_cursor.dart';
import '../../support/fonts/load_app_fonts.dart';
import '../../support/look/today_scene.dart';
import '../../support/look/written_text.dart';
import '../../support/motion/moving_card.dart';
import '../../support/pump/pump_board.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_columns.dart';
import '../../support/pump/pump_day.dart';
import '../../support/tasks/tasks_in_a_row.dart';

/// Its letters are wider than those of Geist Mono, and move everything.
const AppFont _other = AppFont.martian;

/// Where everything that could move is seen, in the window.
Map<String, Rect?> _places(WidgetTester tester) => {
  for (final name in ['dayIndicator', 'indicator'])
    name: tester.getRect(find.byKey(ValueKey(name))),
  'cursor': drawnCursor(tester)?.border,
  for (final task in todayScene().tasks)
    if (cardPart(task.id).evaluate().isNotEmpty)
      task.id: tester.getRect(cardPart(task.id)),
};

Future<void> _change(WidgetTester tester, AppFont font) async {
  await tester.container().read(fontProvider.notifier).use(font);
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('one frame after the font changes everything is where it stays, '
      'and no card slides nor flies', (tester) async {
    // Where the titles break in more lines, and push the cards below.
    final container = await pumpBoard(tester, 'boardNotebook');
    container.read(selectedTaskProvider.notifier).select('budget');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final before = _places(tester);

    await _change(tester, _other);

    final after = _places(tester);
    for (final name in ['dayIndicator', 'indicator', 'budget', 'cursor']) {
      expect(after[name], isNotNull, reason: name);
      expect(after[name], isNot(before[name]), reason: name);
    }
    for (final id in ['budget', 'essay', 'books']) {
      expect(shownOf(tester, id), slotOf(tester, id), reason: id);
    }
    expect(container.read(cardFlightsProvider), isEmpty);
    await tester.pump(const Duration(milliseconds: 16));
    expect(_places(tester), after);
    await tester.pump(const Duration(seconds: 1));
    expect(_places(tester), after);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('one frame after the font changes all the text is in it', (
    tester,
  ) async {
    await pumpBoard(tester, 'board');

    await _change(tester, _other);

    final families = {
      for (final run in writtenRuns(tester.element(find.byType(WidgetsApp))))
        if (!run.isDrawn) run.style.fontFamily,
    };
    expect(families, {_other.label});
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a column stays scrolled, and the focus where it is', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 20),
    );
    final scroll = Scrollable.of(tester.element(cardPart('task0'))).position
      ..jumpTo(100);
    final focus = container.read(searchFocusProvider)..requestFocus();
    await tester.pump();

    await _change(tester, _other);
    await tester.pump();

    expect(
      Scrollable.of(tester.element(cardPart('task1'))).position,
      same(scroll),
    );
    expect(scroll.pixels, 100);
    expect(focus.hasPrimaryFocus, isTrue);
    expect(columnOf(TaskStatus.todo), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
