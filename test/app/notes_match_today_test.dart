import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/expect_note_text.dart';
import '../support/look/look_differences.dart';
import '../support/look/look_part.dart';
import '../support/look/notes_exceptions.dart';
import '../support/look/text_look.dart';
import '../support/look/today_look.dart';
import '../support/oracle/oracle_file.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/notes_steps.dart';
import '../support/pump/pump_writing.dart';

/// The states of what is under the mouse: where it goes, by the middle of a
/// part, and the parts that were measured with it there.
const Map<String, Map<String, String>> _stops = {
  'hover': {
    'note:gifts/name': 'note:gifts(/icon|/name)?',
    'note:gifts/action:delete': 'note:gifts/action:delete',
    'folder:trip/row/name': 'folder:trip.*',
    'folder:house/row': 'folder:house.*',
    'newNote': 'newNote',
    'close': 'close',
    'notesButton': 'notesButton.*',
  },
  'noteHover': {
    'title': 'title',
    'folder': 'folder',
    'delete': 'delete',
    'link': 'link',
    'box': 'box',
    'back': 'back',
  },
  'editingHover': {'arrow': 'arrow', 'link': 'link'},
  'askHover': {'ask/confirm': 'ask/confirm', 'ask/keep': 'ask|ask/keep'},
  'foldersHover': {'folders/option:2': 'folders.*'},
  'linkMenuHover': {'linkMenu/item:copy': 'linkMenu.*'},
};

/// What is not in the panel, or floats over it. The rest is only looked for in
/// the panel: a card has a `title` too.
const Set<String> _ofWindow = {
  'mode',
  'clock',
  'notesButton',
  'folders',
  'linkMenu',
};

TodayLook _lookOf(String state) {
  return TodayLook.read(state, file: 'notes_look.json');
}

/// All that differs in the parts [paths] of [state].
Future<List<String>> _differences(
  WidgetTester tester,
  String state,
  Set<String> paths,
  Tone tone,
) async {
  final own = _lookOf(state);
  // The question is not a part of the state in which its buttons light up.
  final look = state == 'askHover' ? own.over(_lookOf('noteAsk')) : own;
  bool isOfWindow(String path) => _ofWindow.contains(path.split('/').first);
  return [
    for (final (within, some) in [
      (null, paths.where(isOfWindow).toSet()),
      (
        const ValueKey('notes'),
        paths.where((path) => !isOfWindow(path)).toSet(),
      ),
    ])
      if (some.isNotEmpty)
        ...await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: some.contains,
          shiftOf: (path) =>
              notesShiftOf(state, path, look.parts[path]!.rect, tone),
          within: within,
        ),
  ];
}

/// Looks at the parts that have no key, which `notes_exceptions.dart` leaves
/// out.
Future<void> _expectByHand(
  WidgetTester tester,
  String path,
  LookPart part,
  Tone tone,
) async {
  switch (path) {
    case 'link' || 'box' || 'arrow':
      await expectPieceOfNote(tester, path, part, tone: tone);
    case 'hint':
      expectHintOfNote(tester, part, tone: tone);
    case 'placeholder':
      expectPlaceholderOfNote(tester, part, tone: tone);
  }
}

void main() {
  test('there is a way to every state that was measured', () {
    final file = readOracleFile('notes_look.json') as Map<String, Object?>;
    final states = (file['states']! as Map<String, Object?>).keys.toSet();

    expect(states, hasLength(31));
    expect(statesOfNotes, states);
  });

  for (final tone in Tone.values) {
    for (final state in statesOfNotes) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          final look = _lookOf(state);
          final mouse = await goToNotes(tester, state, tone: tone);

          final compared = <String>{};
          final differences = <String>[];
          for (final MapEntry(key: at, value: parts)
              in (_stops[state] ?? const {'': '.*'}).entries) {
            if (look.parts[at]?.rect.center case final place?) {
              await mouse.moveTo(place);
              await tester.pumpAndSettle();
            }
            final pattern = RegExp('^($parts)\$');
            final paths = look.parts.keys.where(pattern.hasMatch).toSet();
            compared.addAll(paths);
            differences.addAll(await _differences(tester, state, paths, tone));
            for (final path in paths) {
              await _expectByHand(tester, path, look.parts[path]!, tone);
            }
          }

          expect(compared, look.parts.keys.toSet());
          expect(
            unexplainedDifferences(differences, notesExceptionsOf(state, tone)),
            isEmpty,
          );
          if (look.lines.isNotEmpty) {
            expect(textDifferences(tester, look, tone: tone), isEmpty);
          }
          if (state == 'stateEditing') {
            await letSave(tester);
          }
        });
      }, variant: onWindows);
    }
  }
}
