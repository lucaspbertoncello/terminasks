import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_open_note.dart';

final Finder _confirm = find.byKey(const ValueKey('confirm'));

const Duration _pause = Duration(milliseconds: 700);

/// Shows the note `gifts`, which the database does not delete, with a title
/// still to be saved.
Future<ProviderContainer> _pumpKept(WidgetTester tester) async {
  final container = await pumpOpenNote(tester);
  await onDatabase(
    tester,
    (AppDatabase database) => database.customStatement(
      'CREATE TRIGGER kept BEFORE DELETE ON notes '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    ),
  );
  await tabTo(tester, titlePlace);
  await writeText(tester, 'presentes');
  return container;
}

Future<void> _delete(WidgetTester tester) async {
  await clickOn(tester, noteDelete);
  await tester.pump();
  await clickOn(tester, _confirm);
  await tester.pump();
}

Future<Object?> _savedTitle(WidgetTester tester) async {
  final rows = await savedRows(tester, 'notes');
  return rows.where((row) => row['id'] == 'gifts').firstOrNull?['title'];
}

void main() {
  testWidgets('refused, the page stays with what was written, the question '
      'closes, and the focus is on excluir', (tester) async {
    await _pumpKept(tester);

    await _delete(tester);
    await waitForWrite(tester);

    expect(titleOfNote, findsOneWidget);
    expect(titleText(tester).text, 'presentes');
    expect(_confirm, findsNothing);
    expect(placeInFocus(tester), deleteOpenPlace);

    await tester.pump(_pause);
    await waitForWrite(tester);
    expect(await _savedTitle(tester), 'presentes');
  }, variant: onWindows);

  testWidgets('refused, a person who went to the board stays there', (
    tester,
  ) async {
    await _pumpKept(tester);
    final turn = holdWrites(tester);
    await _delete(tester);
    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();

    turn.complete();
    await waitForWrite(tester);

    expect(titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), isNull);
    await tester.pump(_pause);
    await waitForWrite(tester);
  }, variant: onWindows);

  testWidgets('a deleted note takes what was still to be saved with it', (
    tester,
  ) async {
    await pumpOpenNote(tester);
    await writeText(tester, 'presentes');

    await _delete(tester);
    await waitForWrite(tester);
    await tester.pump(_pause);
    await waitForWrite(tester);

    expect(await _savedTitle(tester), isNull);
    expect(find.text('salvo'), findsNothing);
  }, variant: onWindows);
}
