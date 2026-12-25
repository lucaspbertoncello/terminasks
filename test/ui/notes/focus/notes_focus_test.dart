import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../../../support/notes/notes_places.dart';
import '../../../support/pump/pump_notes_focus.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('a place on the screen gets the focus', (tester) async {
    await pumpNotesFocus(tester, outsideFocus(), [addNotePlace, closePlace]);
    expect(placeInFocus(tester), isNull);

    notesFocusOf(tester).give(closePlace);
    await tester.pump();

    expect(placeInFocus(tester), closePlace);
    expect(notesFocusOf(tester).awaited.value, isNull);
    expect(panelFocus(tester).hasPrimaryFocus, isFalse);
    expect(panelFocus(tester).hasFocus, isTrue);
  });

  testWidgets('for one that is not there yet the panel holds the focus, and it '
      'gets it as it appears', (tester) async {
    final outside = outsideFocus();
    await pumpNotesFocus(tester, outside, [addNotePlace]);

    notesFocusOf(tester).give(latePlace);
    await tester.pump();
    expect(panelFocus(tester).hasPrimaryFocus, isTrue);
    expect(notesFocusOf(tester).awaited.value, latePlace);
    expect(placeInFocus(tester), isNull);

    await pumpNotesFocus(tester, outside, [addNotePlace, latePlace]);
    expect(placeInFocus(tester), latePlace);
    expect(notesFocusOf(tester).awaited.value, isNull);
  });

  testWidgets('one that appears after the focus went elsewhere does not take '
      'it', (tester) async {
    final outside = outsideFocus();
    await pumpNotesFocus(tester, outside, [addNotePlace]);
    notesFocusOf(tester).give(latePlace);
    await tester.pump();
    expect(notesFocusOf(tester).awaited.value, latePlace);

    outside.requestFocus();
    await tester.pump();
    expect(notesFocusOf(tester).awaited.value, isNull);
    await pumpNotesFocus(tester, outside, [addNotePlace, latePlace]);

    expect(outside.hasPrimaryFocus, isTrue);
  });

  for (final (where, at) in const [
    ('on the panel', Offset(75, 25)),
    ('outside of it', Offset(900, 900)),
  ]) {
    testWidgets('a click on nothing, $where, takes the focus from the panel '
        'and forgets who was awaited', (tester) async {
      final outside = outsideFocus();
      await pumpNotesFocus(tester, outside, [addNotePlace]);
      notesFocusOf(tester).give(latePlace);
      await tester.pump();
      expect(panelFocus(tester).hasPrimaryFocus, isTrue);

      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(notesFocusOf(tester).awaited.value, isNull);
      await pumpNotesFocus(tester, outside, [addNotePlace, latePlace]);

      expect(panelFocus(tester).hasFocus, isFalse);
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });
  }

  testWidgets('another request takes the place of the one that waits', (
    tester,
  ) async {
    final outside = outsideFocus();
    await pumpNotesFocus(tester, outside, [addNotePlace]);
    notesFocusOf(tester).give(latePlace);
    await tester.pump();

    notesFocusOf(tester).give(addNotePlace);
    await tester.pump();
    await pumpNotesFocus(tester, outside, [addNotePlace, latePlace]);

    expect(placeInFocus(tester), addNotePlace);
  });

  testWidgets('a place that leaves the screen with the focus does not give it '
      'to who had it before', (tester) async {
    final outside = outsideFocus();
    await pumpNotesFocus(tester, outside, [addNotePlace, latePlace]);
    outside.requestFocus();
    await tester.pump();
    notesFocusOf(tester).give(latePlace);
    await tester.pump();
    expect(placeInFocus(tester), latePlace);

    await pumpNotesFocus(tester, outside, [addNotePlace]);
    await tester.pump();

    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
  });

  testWidgets('a spot that becomes of another place is found by the new one', (
    tester,
  ) async {
    Future<void> show(NotesPlace place) => pumpThemed(
      tester,
      ProviderScope(
        child: NotesFocus(
          child: NotesFocusSpot(
            place: place,
            builder: (_, node) => focusHolder(node),
          ),
        ),
      ),
    );
    await show(addNotePlace);
    await show(latePlace);

    notesFocusOf(tester).give(latePlace);
    await tester.pump();

    expect(placeInFocus(tester), latePlace);
  });

  testWidgets('out of a panel a spot only builds its child', (tester) async {
    FocusNode? given;
    await pumpThemed(
      tester,
      NotesFocusSpot(
        place: latePlace,
        builder: (_, node) => focusHolder(given = node),
      ),
    );
    expect(given?.context, isNotNull);
    expect(given?.hasFocus, isFalse);

    given?.requestFocus();
    await tester.pump();

    expect(given?.hasPrimaryFocus, isTrue);
  });
}
