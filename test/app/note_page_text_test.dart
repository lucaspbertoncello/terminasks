import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/shared/text_areas/text_with_areas.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/pixels/style_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_choice_list.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_open_note.dart';

const String _failure = 'não deu para ler as notas agora.';

void main() {
  for (final tone in Tone.values) {
    testWidgets('a text that cannot be read says so in its place, in '
        '${tone.code}', (tester) async {
      await pumpOpenNote(
        tester,
        tone: tone,
        overrides: [
          noteTextProvider.overrideWith((_, _) => throw StateError('unread')),
        ],
      );

      final said = find.descendant(
        of: noteTextPlace,
        matching: find.text(_failure),
      );
      expect(
        tester.getTopLeft(said),
        tester.getTopLeft(noteTextPlace) + const Offset(18, 16),
      );
      expect(styleOf(tester, _failure)?.color, clayPalette(tone).fg3);
      expect(styleOf(tester, _failure)?.fontSize, 15);
    }, variant: onWindows);
  }

  testWidgets('the title, the folder and excluir still work then', (
    tester,
  ) async {
    await pumpOpenNote(
      tester,
      overrides: [
        noteTextProvider.overrideWith((_, _) => throw StateError('unread')),
      ],
    );

    await tabTo(tester, titlePlace);
    await writeText(tester, 'presentes');
    await tester.pump(const Duration(milliseconds: 700));
    await clickOn(tester, noteFolder);
    await settleLayer(tester);
    await clickOn(tester, choiceAt(1));
    await waitForWrite(tester);

    final before = await savedRows(tester, 'notes');
    final note = before.singleWhere((row) => row['id'] == 'gifts');
    expect((note['title'], note['folder_id']), ('presentes', 'archive'));

    await clickOn(tester, noteDelete);
    await tester.pump();
    await clickOn(tester, find.byKey(const ValueKey('confirm')));
    await waitForWrite(tester);
    final after = await savedRows(tester, 'notes');
    expect([for (final row in after) row['id']], isNot(contains('gifts')));
  }, variant: onWindows);

  testWidgets('while a text loads its place is empty, and a failure that comes '
      'late does not show in the note that opened after', (tester) async {
    final texts = {
      'gifts': Completer<String?>(),
      'recipes': Completer<String?>(),
    };
    final container = await pumpOpenNote(
      tester,
      overrides: [noteTextProvider.overrideWith((_, id) => texts[id]!.future)],
    );
    final written = find.descendant(
      of: noteTextPlace,
      matching: find.byWidgetPredicate(
        (widget) => widget is RichText || widget is TextWithAreas,
      ),
    );
    expect(written, findsNothing);

    container.read(notesPanelProvider.notifier).openNote('recipes');
    await tester.pump();
    texts['gifts']!.completeError(StateError('unread'));
    await settleLayer(tester);

    expect(titleText(tester).text, isNot('ideias de presente'));
    expect(written, findsNothing);
  }, variant: onWindows);
}
