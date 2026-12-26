import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../input/click_on.dart';
import '../tasks/sample_task.dart';
import 'pump_cards.dart';
import 'pump_layers.dart';
import 'pump_notes.dart';

/// The task [id] of today, pointing at the note [note].
Task _noted(String id, String note) =>
    sampleTask(id: id).copyWith(noteId: () => note);

/// The whole app with the panel closed and two tasks with notes: `a`, with one
/// that has text, and `b`, with an empty one.
Future<ProviderContainer> pumpNoteLinks(WidgetTester tester) {
  return pumpNotes(
    tester,
    tasks: [_noted('a', 'moving'), _noted('b', 'packing')],
    isOpen: false,
  );
}

/// The link of the card of the task [id].
Finder noteLinkOf(String id) => cardPart(id, 'note');

/// Clicks on the link of the card of the task [id], and waits for the note.
Future<void> followNoteLink(WidgetTester tester, String id) async {
  await clickOn(tester, noteLinkOf(id));
  await settleLayer(tester);
}
