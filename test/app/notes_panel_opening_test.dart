import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('it closes the question of whether to delete a task, and an s '
      'after it deletes nothing', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
      isOpen: false,
    );
    await pressCharacter(tester, 'j');
    await tester.pump();
    await pressCharacter(tester, 'd');
    await tester.pump();
    expect(find.textContaining('s confirma'), findsOneWidget);

    await clickOn(tester, notesButton);
    await tester.pump();
    expect(find.textContaining('s confirma'), findsNothing);
    expect(container.read(openLayerProvider), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(notesPanel, findsNothing);
    await pressCharacter(tester, 's');
    await waitForDatabase(tester);
    expect(cardPart('task0'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('it closes the list of a filter, and the focus that was there '
      'goes to the panel, not back to a card', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
      isOpen: false,
    );
    await pressCharacter(tester, 'j');
    await tester.pump();
    await pressCharacter(tester, 'f');
    await settleLayer(tester);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    container.read(selectedTaskProvider.notifier).clear();

    await pressCharacter(tester, 'b');
    await settleLayer(tester);

    expect(notesPanel, findsOneWidget);
    expect(filterList, findsNothing);
    expect(container.read(openFacetProvider), isNull);
    expect(container.read(selectedTaskProvider), isNull);
    expect(placeInFocus(tester), addNotePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(notesPanel, findsNothing);
    expect(container.read(selectedTaskProvider), isNull);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);
}
