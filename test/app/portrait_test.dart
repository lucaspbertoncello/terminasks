@Tags(['portrait'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/pixels/capture_pixels.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/notes_steps.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_routines.dart';
import '../support/pump/pump_shell.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('draws the portrait of the app in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone);

      await _savePortrait(tester, 'shell_${tone.code}');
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

      await _savePortrait(tester, '${name}_${tone.code}');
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

      await _savePortrait(tester, '${name}_${tone.code}');
    }, variant: onWindows);
  }

  for (final tone in Tone.values) {
    for (final (state, name) in [
      ('list', 'notes'),
      ('note', 'note'),
      ('noteEditing', 'note_writing'),
      ('linkMenu', 'link_menu'),
    ]) {
      testWidgets('draws the portrait of the $name in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          await goToNotes(tester, state, tone: tone);

          await _savePortrait(tester, '${name}_${tone.code}');
        });
      }, variant: onWindows);
    }

    testWidgets('draws the portrait of the form of a task with a note in '
        '${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpBoard(tester, 'board', tone: tone);

        await openTask(tester, 'dinner');

        await _savePortrait(tester, 'noted_form_${tone.code}');
      });
    }, variant: onWindows);
  }
}

Future<void> _savePortrait(WidgetTester tester, String name) async {
  final portrait = await capturePng(tester);

  final file = File('build/portraits/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(portrait);
  expect(file.lengthSync(), greaterThan(0));
}
