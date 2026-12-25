import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/cursor/drawn_cursor.dart';
import '../support/cursor/framed_card.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_deletion.dart';

const Duration _step = Duration(milliseconds: 10);

/// Enough steps for the card to go, and for all that moves after it.
const int _steps = 70;

/// Where the cursor was at a moment, and whether the deleted card was there.
typedef _Sight = ({Rect border, bool isLeaving});

bool _isOnWholePixels(Rect border) {
  return [
    border.left,
    border.top,
    border.right,
    border.bottom,
  ].every((edge) => (edge - edge.roundToDouble()).abs() < 0.001);
}

/// Answers that the task [id] is to be deleted, and looks at the cursor each
/// 10 ms from then on: it is never gone, and never less than whole.
Future<List<_Sight>> _answerAndWatch(WidgetTester tester, String id) async {
  await pressCharacter(tester, 's');
  final sights = <_Sight>[];
  for (var step = 0; step < _steps; step++) {
    await tester.pump(_step);
    final (:border, :opacity, corner: _, ring: _) = drawnCursor(tester)!;
    expect(opacity, 1, reason: 'step $step');
    // Between two pixels the line is not of one color.
    if (_isOnWholePixels(border)) {
      expect(await isFramedAt(tester, border), isTrue, reason: 'step $step');
    }
    sights.add((border: border, isLeaving: cardPart(id).evaluate().isNotEmpty));
  }
  return sights;
}

/// Where the cursor was while the card was there, and after it was gone.
(Set<Rect>, List<Rect>) _split(List<_Sight> sights) {
  return (
    {
      for (final (:border, :isLeaving) in sights)
        if (isLeaving) border,
    },
    [
      for (final (:border, :isLeaving) in sights)
        if (!isLeaving) border,
    ],
  );
}

void main() {
  testWidgets('the cursor stays around the card that leaves, and then is '
      'around the one below', (tester) async {
    await askToDelete(tester, 'task1');
    final leaving = drawnCursor(tester)!.border;

    final (during, after) = _split(await _answerAndWatch(tester, 'task1'));

    expect(during, {leaving});
    expect(after, isNotEmpty);
    expect(after.last, borderAround(tester, 'task2'));
    expect(await isFramed(tester, 'task2'), isTrue);
  }, variant: onWindows);

  testWidgets('from the last of the column, it slides to the one above once '
      'the card is gone', (tester) async {
    await askToDelete(tester, 'task2');
    final leaving = drawnCursor(tester)!.border;
    final heir = borderAround(tester, 'task1');

    final (during, after) = _split(await _answerAndWatch(tester, 'task2'));

    expect(during, {leaving});
    expect(
      after.where((seen) => seen.top > heir.top && seen.top < leaving.top),
      isNotEmpty,
    );
    expect(after.last, heir);
    expect(await isFramed(tester, 'task1'), isTrue);
  }, variant: onWindows);
}
