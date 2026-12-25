import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';

import 'pump_themed.dart';

/// A place that is on the screen only when the test says.
const NotesPlace latePlace = (spot: NotesSpot.note, id: 'late');

/// The focus of what is outside of the panel.
FocusNode outsideFocus() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

/// What takes the focus with [node].
Widget focusHolder(FocusNode node) {
  return Focus(focusNode: node, child: const SizedBox.square(dimension: 50));
}

/// Shows a panel with a spot in each of [places], beside [outside].
Future<void> pumpNotesFocus(
  WidgetTester tester,
  FocusNode outside,
  List<NotesPlace> places,
) {
  return pumpThemed(
    tester,
    ProviderScope(
      // Flutter only hears a click on something painted.
      child: ColoredBox(
        color: const Color(0xFF000000),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            focusHolder(outside),
            NotesFocus(
              child: ColoredBox(
                color: const Color(0xFF000000),
                child: Column(
                  children: [
                    const SizedBox.square(dimension: 50),
                    for (final place in places)
                      NotesFocusSpot(
                        key: ValueKey(place),
                        place: place,
                        builder: (_, node) => focusHolder(node),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The focus of the panel itself.
FocusNode panelFocus(WidgetTester tester) {
  return tester
      .container(of: find.byType(NotesFocus))
      .read(notesPanelFocusProvider);
}
