import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/look/look_differences.dart';
import '../support/look/text_look.dart';
import '../support/look/today_look.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/pixels/style_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_open_note.dart';

// Without the title: a card and a column have one too, and
// `note_page_look_test.dart` looks at it.
const Set<String> _panel = {
  'notes',
  'heading',
  'back',
  'state',
  'close',
  'folder',
  'delete',
  'ask',
  'foot',
  'text',
};

/// Leaves the focus with nobody, as the title has a line with it.
Future<void> _letGo(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('the app is the one of today in note, in ${tone.code}', (
      tester,
    ) async {
      final look = TodayLook.read('note', file: 'notes_look.json');
      await pumpOpenNote(
        tester,
        id: 'moving',
        tone: tone,
        physicalSize: look.window,
      );
      await _letGo(tester);

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => _panel.contains(path.split('/').first),
      );

      expect(differences, isEmpty);
      expect(textDifferences(tester, look, tone: tone), isEmpty);
    }, variant: onWindows);

    testWidgets('the app is the one of today in stateEditing, in '
        '${tone.code}', (tester) async {
      final look = TodayLook.read('stateEditing', file: 'notes_look.json');
      final container = await pumpOpenNote(
        tester,
        id: 'moving',
        tone: tone,
        physicalSize: look.window,
      );
      container
          .read(noteWritesProvider.notifier)
          .change('moving', title: 'mudança');
      await tester.pump();

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => _panel.contains(path.split('/').first),
      );

      expect(differences, isEmpty);
      await tester.pump(const Duration(milliseconds: 700));
      await waitForWrite(tester);
    }, variant: onWindows);

    testWidgets('a refused title says so in red, in ${tone.code}', (
      tester,
    ) async {
      final container = await pumpOpenNote(tester, id: 'moving', tone: tone);
      await refuse(tester, 'notes');
      container
          .read(noteWritesProvider.notifier)
          .change('moving', title: 'reforma');
      await tester.pump(const Duration(milliseconds: 700));
      await waitForWrite(tester);

      final said = container.read(noteWritesProvider).status.text;
      expect(styleOf(tester, said)?.color, clayPalette(tone).red);
    }, variant: onWindows);
  }
}
