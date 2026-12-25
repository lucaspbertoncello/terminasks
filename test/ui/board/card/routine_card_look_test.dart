import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pump/pump_cards.dart';

void main() {
  for (final tone in Tone.values) {
    for (final (:state, :isNarrow, :count) in [
      (state: 'board', isNarrow: false, count: 10),
      (state: 'boardSmallest', isNarrow: true, count: 7),
      (state: 'pastDay', isNarrow: false, count: 6),
    ]) {
      testWidgets('the cards are the ones of today in $state, in '
          '${tone.code}', (tester) async {
        final look = _look(state);
        final cards = look.parts.keys.where(_isCard);
        expect(cards, hasLength(count));

        for (final card in cards) {
          final differences = await pumpAndCompare(
            tester,
            look,
            _cardIn(look, card, isNarrow: isNarrow),
            at: card,
            covers: _partsOf(look, card),
            tone: tone,
          );

          expect(differences, isEmpty, reason: card);
        }
      });
    }

    testWidgets('with the mouse on its box a skipped card is the one of today, '
        'in ${tone.code}', (tester) async {
      final look = _look('hover');
      final card = look.parts.keys.singleWhere(_isCard);
      await pumpLook(
        tester,
        look,
        _cardIn(look, card),
        at: look.parts[card]!.rect,
        tone: tone,
      );

      await (await addMouse(tester))
          .moveTo(tester.getCenter(cardPart(_idOf(card), 'box')));
      await tester.pumpAndSettle();

      final parts = _partsOf(look, card);
      expect(parts, hasLength(2));
      expect(
        await lookDifferences(tester, look, tone: tone, covers: parts.contains),
        isEmpty,
      );
    });
  }
}

TodayLook _look(String state) {
  return TodayLook.read(state, file: 'routine_look.json');
}

bool _isCard(String path) => path.startsWith('card:') && !path.contains('/');

String _idOf(String card) => card.substring('card:'.length);

Set<String> _partsOf(TodayLook look, String card) {
  return {
    for (final path in look.parts.keys)
      if (path == card || path.startsWith('$card/')) path,
  };
}

/// The [card] as wide as Chrome paints it in [look], with each side on a whole
/// pixel: its height is its own.
Widget _cardIn(TodayLook look, String card, {bool isNarrow = false}) {
  final Rect(:left, :right) = look.parts[card]!.rect;
  return SizedBox(
    width: right.roundToDouble() - left.roundToDouble(),
    child: measuredRoutineCard(_idOf(card), isNarrow: isNarrow),
  );
}
