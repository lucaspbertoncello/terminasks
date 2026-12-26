import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_board.dart';

/// The card that is dragged: only its frame is seen, and it is another part.
const String _hidden = 'card:dinner';

void main() {
  for (final tone in Tone.values) {
    testWidgets('a card in the hand is the one of today, with its frame, the '
        'dimmed column and the others, in ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpBoard(tester, 'dragging', tone: tone);

        final differences = await lookDifferences(
          tester,
          TodayLook.read('dragging'),
          tone: tone,
          covers: (path) => !path.startsWith(_hidden),
        );

        expect(differences, isEmpty);
      });
    }, variant: onWindows);
  }

  test('only the hidden card is left out', () {
    final parts = TodayLook.read('dragging').parts.keys;

    expect(parts.where((path) => path.startsWith(_hidden)), [_hidden]);
    expect(parts, containsAll(['dragged', 'placeholder', 'mode']));
  });
}
