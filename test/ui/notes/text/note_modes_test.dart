import 'package:flutter_test/flutter_test.dart';

import '../../../support/look/drawn_field.dart';
import '../../../support/look/drawn_reading.dart';
import '../../../support/look/note_drawing.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/pump/pump_note_field.dart';
import '../../../support/pump/pump_note_reading.dart';

// A word in brackets followed by an address, or an address alone.
final RegExp _link = RegExp(r'\]\(https?://|https?://');

/// Where each line of the screen is, and what it says.
List<(int, String, Offset)> _placesOf(NoteDrawing drawing) => [
  for (final (:line, :text, :at, width: _) in drawing.lines) (line, text, at),
];

void main() {
  final file = readOracleFile('note_breaks.json') as Map<String, Object?>;
  final cases = [
    for (final it in oracleEntries(file['cases'])) it['text']! as String,
  ];
  final withoutLinks = [
    for (final (index, text) in cases.indexed)
      if (!_link.hasMatch(text)) ('the case $index', text),
  ];
  final note = notesScene().bodies['moving']!.replaceAllMapped(
    RegExp(r'\[([^\]\n]+)\]\(https?://[^)]+\)|https?://\S+'),
    (link) => link[1] ?? 'solto',
  );

  test('the two with a link are out', () {
    expect(withoutLinks, hasLength(cases.length - 2));
    expect(_link.hasMatch(note), isFalse);
  });

  for (final (name, body) in [
    ...withoutLinks,
    ('the note of today', note),
    ('every case in one note', withoutLinks.map((it) => it.$2).join('\n')),
  ]) {
    testWidgets('$name is broken in the same places read and written', (
      tester,
    ) async {
      await pumpNoteReading(tester, body);
      final read = _placesOf(drawnReading(tester));

      await pumpNoteField(tester, body);

      expect(_placesOf(drawnField(tester)), read);
    });
  }
}
