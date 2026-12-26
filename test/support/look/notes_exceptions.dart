import 'dart:ui';

import 'package:terminasks/domain/settings/tone.dart';

import 'foot_of_mark.dart';

/// How much more to the right the button of the notes is in the light: `claro`
/// has a letter less than `escuro`, beside which it was measured.
const double shorterTone = 7.86;

/// It has no key here: `notes_match_today_test.dart` looks at it by hand.
const String _byHand = 'is not on the screen';

/// Ours has a date after it, which cuts it before. Today's app was measured
/// with a note without one.
const Map<String, String> _cutByTheDate = {
  'note:recipes/name': 'width is 368.00, not 407.00',
};

/// The head of today breaks in two lines when what is said does not fit, and
/// pushes the rest out of the panel. Ours cuts what is said.
const String _headingFailed =
    'top is 53.00, not 40.50; width is 54.00, not 36.00; '
    'height is 24.00, not 48.00';
const String _headingOfListFailed =
    'top is 53.00, not 40.50; width is 63.00, not 45.00; '
    'height is 24.00, not 48.00';

const Map<String, Map<String, String>> _exceptions = {
  'list': _cutByTheDate,
  'listShut': _cutByTheDate,
  'listLoose': _cutByTheDate,
  'renameFolder': _cutByTheDate,
  'askNote': _cutByTheDate,
  'askFolderEmpty': _cutByTheDate,
  'newFolder': {
    ..._cutByTheDate,
    // The same row was measured twice, and `fresh` is compared.
    'folder:undefined': _byHand,
    'folder:undefined/row': _byHand,
    'folder:undefined/row/icon': _byHand,
    'folder:undefined/row/field': _byHand,
  },
  // Today's question goes out of the panel, which scrolls to the side. Ours is
  // in a line of its own, under the name.
  'askFolder': {
    ..._cutByTheDate,
    'folder:house': 'height is 154.00, not 102.00',
    'folder:house/row': 'height is 86.00, not 34.00',
    'folder:house/row/question':
        'width is 420.00, not 508.63; height is 44.00, not 24.00',
  },
  'noteEmpty': {'placeholder': _byHand},
  // Its two lines were measured as one.
  'noteHint': {'hint': _byHand},
  // It goes over the border today, and here it is inside.
  'noteManyFolders': {
    'folders/scrollbar':
        'left is 1811.00, not 1812.39; height is 258.00, not 260.00',
  },
  'stateFailed': {
    'heading': _headingFailed,
    'state': 'width is 321.00, not 343.20',
  },
  'stateFailedInList': {
    'heading': _headingOfListFailed,
    'state': 'width is 182.00, not 343.20',
  },
  'noteHover': {'link': _byHand, 'box': _byHand},
  'editingHover': {'link': _byHand, 'arrow': _byHand},
};

/// What `lookDifferences` says, in [tone], of each part of [state] of
/// `notes_look.json` that is not as today on purpose. The rows on which the
/// letters stand are not in it: another system may find none.
Map<String, String> notesExceptionsOf(String state, Tone tone) => {
  ...?_exceptions[state],
  // The hint of today has the grey of the browser.
  if (state == 'newFolder')
    'fresh/field':
        'ink is ${tone == Tone.dark ? '#9E9B91' : '#73716A'}, not #757575',
  // The bar to the side is not there: this is the other one, with no width.
  if (state == 'askFolder') 'list/scrollbar': _noBarToTheSide(tone),
  // Its place was measured in the dark, beside a longer word, and its color in
  // the light where it is there.
  if ((state == 'list' || state == 'hover') && tone == Tone.light)
    'notesButton/mark': 'left is 1800.00, not 1792.38',
};

String _noBarToTheSide(Tone tone) {
  final colors = tone == Tone.dark
      ? '#262624, not #9E9B91'
      : '#F2F0E8, not #73716A';
  return 'left is 1920.00, not 1441.00; top is 89.00, not 1035.00; '
      'width is 0.00, not 479.00; height is 0.00, not 11.00; '
      'thumb at (1445, 1039) is $colors; thumb at (1865, 1039) is $colors';
}

/// How far from today's place is the part [path] of [state], which is at
/// [today] there.
Offset notesShiftOf(String state, String path, Rect today, Tone tone) {
  return switch ((state, path)) {
    ('list' || 'listEmpty' || 'hover', 'notesButton' || 'notesButton/name')
        when tone == Tone.light =>
      const Offset(shorterTone, 0),
    // See the exceptions of the same states.
    ('askFolder', 'folder:house/row/question') => const Offset(23, 29),
    ('askFolder', 'folder:house/row/confirm') => const Offset(-66.2, 29),
    ('askFolder', 'folder:house/row/keep') => const Offset(-65.81, 29),
    // What is under the row of the question, which is 52 px higher.
    ('askFolder', _) when today.top >= 241 && path != 'list/scrollbar' =>
      const Offset(0, 52),
    // The head of today breaks in two lines and is wider than the panel, which
    // puts these three elsewhere.
    ('stateFailed' || 'stateFailedInList', 'state') => const Offset(18, 0),
    ('stateFailed', 'close') => const Offset(-4.2, 0),
    ('stateFailedInList', 'newNote') => const Offset(-143.2, 0),
    _ => Offset.zero,
  };
}

/// What of [differences], the lines of `lookDifferences`, the [exceptions] do
/// not say, and each of them that is not so any more.
List<String> unexplainedDifferences(
  Iterable<String> differences,
  Map<String, String> exceptions,
) {
  final said = {
    for (final difference in differences)
      if (!isFootOfMark(difference)) _withoutRowOf(difference, exceptions),
  };
  final expected = {
    for (final MapEntry(key: path, value: says) in exceptions.entries)
      '$path: $says',
  };
  return [
    ...said.difference(expected),
    for (final gone in expected.difference(said)) 'no longer so: $gone',
  ];
}

String _withoutRowOf(String difference, Map<String, String> exceptions) {
  return exceptions.containsKey(difference.split(': ').first)
      ? difference.replaceFirst(_row, '')
      : difference;
}

final RegExp _row = RegExp(r'; letters stand on row \w+, not \d+');
