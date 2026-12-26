import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_links.dart';

void main() {
  for (final (id, name) in [('a', 'its reading'), ('b', 'its text')]) {
    testWidgets('abrir a nota closes the form without saving and leaves the '
        'focus on $name', (tester) async {
      final container = await pumpNoteLinks(tester);
      await clickOn(tester, cardPart(id, 'title'));
      await clickOn(tester, cardPart(id, 'title'));
      await settleLayer(tester);
      expect(formBox, findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('titleField')),
          matching: find.byType(EditableText),
        ),
        'outro',
      );

      await tester.tap(find.byKey(const ValueKey('openNote')));
      await settleLayer(tester);

      final note = id == 'a' ? 'moving' : 'packing';
      expect(container.read(openLayerProvider), isNull);
      expect(formBox, findsNothing);
      expect(container.read(notesPanelProvider).noteId, note);
      // The empty one is to be written: its field has the focus, which is in
      // none of the places of the panel.
      expect(placeInFocus(tester), id == 'a' ? textPlace : null);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused?.findAncestorWidgetOfExactType<EditableText>() != null,
        id == 'b',
      );
      expect(find.text('outro'), findsNothing);
    }, variant: onWindows);
  }
}
