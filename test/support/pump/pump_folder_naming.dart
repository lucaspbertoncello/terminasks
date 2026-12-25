import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

import '../fakes/fake_notes_list_actions.dart';
import 'pump_notes_list.dart';

/// The field of the name of a folder.
final Finder nameField = find.byType(EditableText);

/// A place of the list with nothing on it: Flutter only hears a click on
/// something painted.
const Offset blankPlace = Offset(200, 900);

/// What is in the field of the name.
TextEditingController nameText(WidgetTester tester) {
  return tester.widget<EditableText>(nameField).controller;
}

/// Shows the list with the name of the folder [id] being written.
Future<FakeNotesListActions> pumpRenaming(
  WidgetTester tester, {
  String id = 'house',
  Set<String> folded = const {},
}) async {
  final actions = FakeNotesListActions();
  await pumpNotesList(
    tester,
    prompt: NamingFolder(id: id),
    folded: folded,
    actions: actions,
  );
  await tester.pumpAndSettle();
  return actions;
}
