import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import 'pump_layers.dart';
import 'pump_notes.dart';

/// The head of the panel that shows a note, and the one of the list.
final Finder titleOfNote = find.text('─ nota', findRichText: true);

/// The head of the panel that shows the list.
final Finder titleOfList = find.text('─ notas', findRichText: true);

/// Shows the whole app with the panel on the note [id], in its place.
Future<ProviderContainer> pumpOpenNote(
  WidgetTester tester, {
  String id = 'gifts',
  NoteBook? book,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  List<Override> overrides = const [],
}) async {
  final container = await pumpNotes(
    tester,
    book: book,
    tone: tone,
    physicalSize: physicalSize,
    overrides: overrides,
  );
  container.read(notesPanelProvider.notifier).openNote(id);
  await settleLayer(tester);
  expect(titleOfNote, findsOneWidget);
  return container;
}
