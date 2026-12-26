import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/drag/card_in_hand.dart';
import '../support/input/click_on.dart';
import '../support/motion/flying_cards.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_note_links.dart';

void main() {
  testWidgets('a note deleted with the panel open takes the link from the card '
      'at once', (tester) async {
    final container = await pumpNoteLinks(tester);
    await followNoteLink(tester, 'a');

    await onDatabase(
      tester,
      (_) => container.read(notesRepositoryProvider).delete('moving'),
    );
    await waitForDatabase(tester);

    expect(noteLinkOf('a'), findsNothing);
    expect(noteLinkOf('b'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a card that is completed flies with its link and lands with '
      'it', (tester) async {
    final container = await pumpNoteLinks(tester);

    await clickOn(tester, cardPart('a', 'box'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: flyingCopy('a'),
        matching: find.byKey(const ValueKey('note')),
      ),
      findsOneWidget,
    );

    await landCopy(tester, 'a');
    await tester.pump(const Duration(seconds: 1));
    final rows = await savedRows(tester, 'tasks');
    expect(rows.firstWhere((row) => row['id'] == 'a')['note_id'], 'moving');
    expect(noteLinkOf('a'), findsOneWidget);
    expect(container.read(notesPanelProvider).isOpen, isFalse);
  }, variant: onWindows);

  testWidgets('a card that is dragged keeps the link on its copy', (
    tester,
  ) async {
    await pumpNoteLinks(tester);
    final card = tester.getSize(cardPart('a'));

    final hand = await CardInHand.take(tester, 'a');

    expect(
      find.descendant(
        of: draggedCopy,
        matching: find.byKey(const ValueKey('note')),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(draggedCopy).height, card.height);
    await hand.bringOver(TaskStatus.doing, 'b');
    await hand.drop();
    await settleDrop(tester);
  }, variant: onWindows);
}
