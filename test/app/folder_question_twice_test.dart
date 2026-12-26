import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/add_mouse.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';

void main() {
  for (final button in ['delete', 'rename', 'newNote']) {
    testWidgets('a second click where excluir was asked, or where $button was, '
        'leaves the folder as it was, the question open and the focus on '
        'manter', (tester) async {
      final container = await pumpNotes(tester);
      final mouse = await addMouse(tester);
      await mouse.moveTo(
        tester.getCenter(listPart('folder:house', 'name').first),
      );
      await tester.pumpAndSettle();
      final first = tester.getCenter(listPart('folder:house', 'action:delete'));
      final second = tester.getCenter(
        listPart('folder:house', 'action:$button'),
      );

      for (final place in [first, second]) {
        await mouse.moveTo(place);
        await mouse.down(place);
        await mouse.up();
        await tester.pumpAndSettle();
      }

      final panel = container.read(notesPanelProvider);
      expect(panel.prompt, const AskingAboutFolder('house'));
      expect(panel.foldedFolders, isEmpty);
      expect(listPart('note:moving'), findsOneWidget);
      expect(placeInFocus(tester), (spot: NotesSpot.keep, id: 'house'));
      // Enter answers manter.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(container.read(notesPanelProvider).prompt, isNull);
    }, variant: onWindows);
  }
}
