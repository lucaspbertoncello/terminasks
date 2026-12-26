import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_cursor.dart';

/// Whether the photo of the screen has the color of the cursor somewhere
/// around [place], up to 6 px from it.
Future<bool> _hasClayAround(WidgetTester tester, Rect place) async {
  final photo = await capturePixels(tester);
  final accent = clayPalette(Tone.dark).accent;
  final outside = place.inflate(6);
  for (var x = outside.left; x < outside.right; x++) {
    for (var y = outside.top; y < outside.bottom; y++) {
      if (!place.contains(Offset(x, y)) &&
          photo.at(x.round(), y.round()) == accent) {
        return true;
      }
    }
  }
  return false;
}

void main() {
  testWidgets('the cursor fades when the card is taken, and nothing of it is '
      'around the frame', (tester) async {
    await pumpCursor(tester, selected: 'task0');
    await tester.pump(const Duration(seconds: 1));
    expect(await _hasClayAround(tester, slotOf(tester, 'task0')), isTrue);

    final hand = await CardInHand.take(tester, 'task0');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(drawnCursor(tester)?.opacity, inExclusiveRange(0, 1));
    await tester.pump(const Duration(seconds: 1));
    // Away, or the copy itself would cover it.
    await hand.bringOver(TaskStatus.doing, 'task0', above: 300);
    await tester.pump(const Duration(seconds: 1));

    expect(await _hasClayAround(tester, tester.getRect(placeholder)), isFalse);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('it is back around the card once it falls, and not before', (
    tester,
  ) async {
    await pumpCursor(tester, selected: 'task0');
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringTo(const Offset(1600, 500));
    await tester.pump(const Duration(seconds: 1));

    await hand.drop();
    await tester.pump(fallTime - const Duration(milliseconds: 10));
    expect(drawnCursor(tester)?.opacity ?? 0, 0);
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.done), contains('task0'));
    expect(await isFramed(tester, 'task0'), isTrue);
  });
}
