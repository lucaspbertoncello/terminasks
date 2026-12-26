import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/focus_task.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_writing.dart';
import '../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('a panel that leaves with the menu open takes it along, and the '
      'card that had the focus is not selected', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
      isOpen: false,
      overrides: [
        noteTextProvider.overrideWith((_, _) => '[casa]($exampleAddress)'),
      ],
    );
    await focusTask(tester, 'task0');
    container.read(selectedTaskProvider.notifier).clear();
    final panel = container.read(notesPanelProvider.notifier)
      ..openNote('gifts')
      ..open();
    await settleLayer(tester);
    await openLinkMenu(tester, letterPlace(0, 1));

    panel.close();
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(cardFocusProvider('task0')).hasFocus, isFalse);
  }, variant: onWindows);
}
