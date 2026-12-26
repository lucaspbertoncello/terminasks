import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';

import 'pump_note_page.dart';
import 'pump_open_note.dart';

/// Where the links of a sample go.
const String exampleAddress = 'https://example.com';

/// A note of 80 lines with something to reach at each end.
final String longNote = [
  '[primeiro]($exampleAddress)',
  '[ ] caixa',
  for (var line = 0; line < 77; line++) 'linha $line',
  '[último]($exampleAddress)',
].join('\n');

/// Shows a note whose text is [body], and gives who scrolls it.
Future<ScrollPosition> pumpNoteText(
  WidgetTester tester,
  String body, {
  Size physicalSize = const Size(1920, 1080),
}) async {
  await pumpOpenNote(
    tester,
    physicalSize: physicalSize,
    overrides: [noteTextProvider.overrideWith((_, _) => body)],
  );
  // An empty note opens to be written, and its field is one more.
  final areas = find.descendant(
    of: noteTextPlace,
    matching: find.byType(Scrollable),
  );
  return tester.state<ScrollableState>(areas.first).position;
}
