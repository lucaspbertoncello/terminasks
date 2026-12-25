import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/pump/pump_notes_list.dart';

// Each button has a whole width here, so the first one starts 1.17 px before.
const String _firstButton = 'folder:trip/row/action:newNote';

void main() {
  for (final tone in Tone.values) {
    for (final (part, under) in [
      ('note:gifts', 'note:gifts/action:delete'),
      ('folder:trip', 'folder:trip/row/name'),
    ]) {
      testWidgets('$part under the mouse is as today, in ${tone.code}', (
        tester,
      ) async {
        final look = await pumpNotesLook(tester, 'hover', tone: tone);
        final mouse = await addMouse(tester);
        await mouse.moveTo(look.parts[under]!.rect.center);
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path == part || path.startsWith('$part/'),
          shiftOf: (path) =>
              path == _firstButton ? const Offset(-1, 0) : Offset.zero,
        );

        expect(differences, isEmpty);
      });
    }
  }
}
