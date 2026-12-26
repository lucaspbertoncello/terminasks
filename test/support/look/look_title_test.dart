import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'pump_and_compare.dart';
import 'today_look.dart';

const String _run = 'card:run/title';

void main() {
  for (final state in ['board', 'boardSmallest']) {
    for (final tone in Tone.values) {
      testWidgets('a done title is the same in $state, in the ${tone.name}', (
        tester,
      ) async {
        final differences = await _differencesOf(
          tester,
          _styleIn(tone),
          state: state,
          tone: tone,
        );

        expect(differences, isEmpty);
      });
    }
  }

  final done = _styleIn(Tone.dark);
  for (final (name, style, difference) in [
    (
      'another color',
      done.copyWith(color: clayPalette(Tone.dark).fg),
      'ink is #F5F3EC, not #9E9B91',
    ),
    (
      'another size',
      // On the same line of 24.
      done.copyWith(fontSize: 15, height: 24 / 15),
      'size is 15.0, not 16.0',
    ),
    (
      'another weight',
      done.copyWith(fontWeight: FontWeight.w500),
      'weight is 500, not 600',
    ),
    (
      'no line across it',
      done.copyWith(decoration: TextDecoration.none),
      'struck is false, not true',
    ),
  ]) {
    testWidgets('a title with $name has that one difference', (tester) async {
      final differences = await _differencesOf(tester, style);

      expect(differences, ['$_run: $difference']);
    });
  }

  testWidgets('a title that says something else has that one difference', (
    tester,
  ) async {
    final differences = await _differencesOf(tester, done, text: 'Nadar');

    expect(differences, ['$_run: text is "Nadar", not "Corrernoparque"']);
  });
}

TextStyle _styleIn(Tone tone) {
  return TerminalTypography(font: AppFont.geist).title.copyWith(
    color: clayPalette(tone).fg3,
    decoration: TextDecoration.lineThrough,
  );
}

/// What differs from today in the title of a done card drawn in [style].
Future<List<String>> _differencesOf(
  WidgetTester tester,
  TextStyle style, {
  String text = 'Correr no parque',
  String state = 'board',
  Tone tone = Tone.dark,
}) {
  final look = TodayLook.read(state);
  return pumpAndCompare(
    tester,
    look,
    KeyedSubtree(
      key: const ValueKey('card:run'),
      child: SizedBox(
        width: look.parts[_run]?.rect.width,
        child: TitleText(text, key: const ValueKey('title'), style: style),
      ),
    ),
    at: _run,
    covers: {_run},
    tone: tone,
  );
}
