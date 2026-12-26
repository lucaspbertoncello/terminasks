import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'look_differences.dart';
import 'pump_and_compare.dart';
import 'pump_look.dart';
import 'today_look.dart';

const String _due = 'card:essay/due';
const String _extra = 'card:essay/extra';

final TodayLook _look = TodayLook.read('board');

void main() {
  testWidgets('the extra of a due is found in its place and in its own style', (
    tester,
  ) async {
    final differences = await _differencesOf(
      tester,
      _dueOf(),
      at: _due,
      covers: {_due, _extra},
    );

    expect(differences, isEmpty);
  });

  for (final (stretches, weights) in const [
    ('all of it', (FontWeight.w400, FontWeight.w400)),
    ('only its end', (FontWeight.w600, FontWeight.w400)),
  ]) {
    testWidgets('an extra with $stretches in another style differs alone', (
      tester,
    ) async {
      final differences = await _differencesOf(
        tester,
        _dueOf(weights: weights),
        at: _due,
        covers: {_due, _extra},
      );

      expect(differences, ['$_extra: weight is 400, not 600']);
    });
  }

  testWidgets('an extra in another place differs', (tester) async {
    final differences = await _differencesOf(
      tester,
      _dueOf(gap: '  '),
      at: _due,
      covers: {_extra},
    );

    expect(differences, ['$_extra: left is 656.40, not 648.61']);
  });

  testWidgets('an extra is not on the screen without its due', (tester) async {
    final differences = await _differencesOf(
      tester,
      const Text('T−00:54:00'),
      at: _extra,
      covers: {_extra},
    );

    expect(differences, ['$_extra: is not on the screen']);
  });

  testWidgets('what is typed in a field counts', (tester) async {
    final typed = TodayLook.read('noMatch');
    final controller = TextEditingController(text: 'xyz');
    addTearDown(controller.dispose);
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await pumpLook(
      tester,
      typed,
      KeyedSubtree(
        key: const ValueKey('search'),
        child: Padding(
          key: const ValueKey('field'),
          padding: const EdgeInsets.only(top: 8),
          child: EditableText(
            controller: controller,
            focusNode: focusNode,
            style: TerminalTypography(font: AppFont.geist).small
                .copyWith(color: clayPalette(Tone.dark).fg),
            cursorColor: clayPalette(Tone.dark).accent,
            backgroundCursorColor: clayPalette(Tone.dark).accent,
          ),
        ),
      ),
      at: typed.parts['search/field']?.rect ?? Rect.zero,
      tone: Tone.dark,
      fills: true,
    );

    final differences = await lookDifferences(
      tester,
      typed,
      tone: Tone.dark,
      covers: (path) => path == 'search/field',
    );

    expect(differences, isEmpty);
  });
}

/// The due of a card, with its extra after [gap] and in two stretches, which
/// count as one text, each one in its weight of [weights].
Widget _dueOf({
  String gap = ' ',
  (FontWeight, FontWeight) weights = (FontWeight.w600, FontWeight.w600),
}) {
  final colors = clayPalette(Tone.dark);
  final small = TerminalTypography(font: AppFont.geist).small;
  return KeyedSubtree(
    key: const ValueKey('card:essay'),
    child: Text.rich(
      key: const ValueKey('due'),
      TextSpan(
        text: '14:00–15:30$gap',
        style: small.copyWith(color: colors.fg2),
        children: [
          for (final (text, weight) in [
            ('T−00:', weights.$1),
            ('54:00', weights.$2),
          ])
            TextSpan(
              text: text,
              style: TextStyle(color: colors.fg, fontWeight: weight),
            ),
        ],
      ),
    ),
  );
}

Future<List<String>> _differencesOf(
  WidgetTester tester,
  Widget child, {
  required String at,
  required Set<String> covers,
}) {
  return pumpAndCompare(tester, _look, child, at: at, covers: covers);
}
