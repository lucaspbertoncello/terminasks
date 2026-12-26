import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_cards.dart';

const List<String> _boardCards = [
  'books',
  'filter',
  'budget',
  'essay',
  'dinner',
  'playlist',
  'donate',
  'letter',
  'leak',
  'run',
  'enroll',
  'bill',
];

void main() {
  for (final tone in Tone.values) {
    for (final (:state, :isNarrow, :cards) in [
      (state: 'board', isNarrow: false, cards: _boardCards),
      (
        state: 'boardNotebook',
        isNarrow: false,
        cards: _boardCards
            .where((id) => id != 'donate' && id != 'playlist')
            .toList(),
      ),
      (
        state: 'boardSmallest',
        isNarrow: true,
        cards: [
          'books',
          'filter',
          'budget',
          'essay',
          'letter',
          'leak',
          'run',
          'enroll',
        ],
      ),
      (state: 'boardFull', isNarrow: false, cards: ['crowd1']),
    ]) {
      testWidgets('the cards are the ones of today in $state, in '
          '${tone.code}', (tester) async {
        final look = TodayLook.read(state);

        for (final id in cards) {
          await _pumpInPlace(tester, look, id, tone, isNarrow: isNarrow);

          expect(await _compare(tester, look, id, tone), isEmpty, reason: id);
        }
      });
    }

    testWidgets('the line across a done title is the one of today, in '
        '${tone.code}', (tester) async {
      await _pumpInPlace(tester, TodayLook.read('board'), 'run', tone);

      // Between two words, in the photo of today's app.
      final column = (await capturePixels(tester)).column(1569);
      final (ground, line) = switch (tone) {
        Tone.dark => (const Color(0xFF2B2A27), const Color(0xFF7B7971)),
        Tone.light => (const Color(0xFFFFFFFF), const Color(0xFF9D9B96)),
      };
      expect(
        [
          for (var y = 278; y < 302; y++)
            if (!isCloseColor(column[y], ground, 3)) y,
        ],
        [289],
      );
      expect(
        isCloseColor(column[289], line, 3),
        isTrue,
        reason: colorCode(column[289]),
      );
    });

    testWidgets('with the mouse on the link of its note a card is the one of '
        'today, in ${tone.code}', (tester) async {
      final look = TodayLook.read('noteHover');
      await _pumpInPlace(tester, look, 'dinner', tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(cardPart('dinner', 'note')));
      await tester.pumpAndSettle();

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) =>
            _isOf('dinner', path) &&
            !path.startsWith(RegExp('card:dinner/(box|move)')),
      );
      expect(differences, isEmpty);
    });

    // Each of the two was measured with the mouse on it, one at a time.
    for (final (name, other) in [('box', 'move'), ('move', 'box')]) {
      testWidgets('with the mouse on its $name a card is the one of today, in '
          '${tone.code}', (tester) async {
        final look = TodayLook.read('hover');
        await _pumpInPlace(tester, look, 'dinner', tone);
        final mouse = await addMouse(tester);

        await mouse.moveTo(tester.getCenter(cardPart('dinner', name)));
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) =>
              _isOf('dinner', path) && !path.startsWith('card:dinner/$other'),
        );
        expect(differences, isEmpty);
      });
    }
  }
}

/// Shows the card [id] in its place, as wide as today: its height is its own.
Future<void> _pumpInPlace(
  WidgetTester tester,
  TodayLook look,
  String id,
  Tone tone, {
  bool isNarrow = false,
}) {
  final place = look.parts['card:$id']!.rect;
  return pumpLook(
    tester,
    look,
    SizedBox(
      width: place.width,
      child: measuredCard(id, isNarrow: isNarrow),
    ),
    at: place,
    tone: tone,
  );
}

Future<List<String>> _compare(
  WidgetTester tester,
  TodayLook look,
  String id,
  Tone tone,
) {
  return lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) => _isOf(id, path),
  );
}

bool _isOf(String id, String path) {
  return path == 'card:$id' || path.startsWith('card:$id/');
}
