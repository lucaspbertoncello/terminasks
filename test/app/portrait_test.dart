@Tags(['portrait'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/pixels/save_portrait.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_routines.dart';
import '../support/pump/pump_shell.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('draws the portrait of the app in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone);

      await savePortrait(tester, 'shell_${tone.code}');
    });
  }

  for (final (state, name, tone) in [
    ('board', 'board', Tone.dark),
    ('board', 'board', Tone.light),
    ('filters', 'filters', Tone.dark),
    ('boardSmallest', 'smallest', Tone.dark),
    ('formNew', 'form', Tone.dark),
    ('formNew', 'form', Tone.light),
    ('help', 'help', Tone.dark),
    ('deleteQuestion', 'question', Tone.dark),
    ('dragging', 'drag', Tone.dark),
    ('dragging', 'drag', Tone.light),
  ]) {
    testWidgets('draws the portrait of the $name in ${tone.code}', (
      tester,
    ) async {
      await pumpBoard(tester, state, tone: tone);

      await savePortrait(tester, '${name}_${tone.code}');
    }, variant: onWindows);
  }

  for (final (state, name, tone) in [
    ('board', 'routines', Tone.dark),
    ('pastDay', 'past_day', Tone.dark),
    ('pastDay', 'past_day', Tone.light),
    ('form', 'routine_form', Tone.dark),
  ]) {
    testWidgets('draws the portrait of $name in ${tone.code}', (tester) async {
      await pumpRoutines(tester, state, tone: tone);

      await savePortrait(tester, '${name}_${tone.code}');
    }, variant: onWindows);
  }
}
