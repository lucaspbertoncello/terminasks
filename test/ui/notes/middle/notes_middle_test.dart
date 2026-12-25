import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';

import '../../../support/pump/pump_themed.dart';

void main() {
  // 26 px in a room of 47 leave 10.5 above, which falls between two pixels.
  for (final (pixelRatio, top) in [(1.0, 11.0), (1.25, 10.4), (2.0, 10.5)]) {
    testWidgets('puts what it is given in the middle of the room, on a whole '
        'pixel of a screen of scale $pixelRatio', (tester) async {
      await pumpThemed(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: NotesMiddle(
            room: 47,
            height: 26,
            child: SizedBox(key: ValueKey('held'), width: 10, height: 26),
          ),
        ),
        pixelRatio: pixelRatio,
      );

      final held = tester.getRect(find.byKey(const ValueKey('held')));
      expect(held.top, moreOrLessEquals(top, epsilon: 0.01));
    });
  }
}
