import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// A point of the last column, which the panel covers.
const Offset _behind = Offset(1700, 700);

/// How far the wheel turns.
const Offset _down = Offset(0, 200);

/// Shows the app with more tasks in the last column than it has room for, and
/// the panel, with nothing in it, over them.
Future<ProviderContainer> _pump(WidgetTester tester) {
  return pumpNotes(
    tester,
    book: NoteBook.empty,
    tasks: tasksInARow(TaskStatus.done, 30),
  );
}

void main() {
  testWidgets('a click on the panel does not select the card behind it', (
    tester,
  ) async {
    final container = await _pump(tester);
    Future<void> click() async {
      await tester.tapAt(_behind, kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapTimeout);
    }

    await click();
    expect(container.read(selectedTaskProvider), isNull);

    // Without the panel, there is a card there.
    container.read(notesPanelProvider.notifier).close();
    await tester.pump();
    await click();
    expect(container.read(selectedTaskProvider), isNotNull);
  }, variant: onWindows);

  testWidgets('the wheel over the panel does not scroll the board', (
    tester,
  ) async {
    final container = await _pump(tester);
    double top() => tester.getTopLeft(cardPart('task0')).dy;
    final before = top();

    await turnWheel(tester, _behind, _down);
    expect(top(), before);

    container.read(notesPanelProvider.notifier).close();
    await tester.pump();
    await turnWheel(tester, _behind, _down);
    expect(top(), lessThan(before));
  }, variant: onWindows);
}
