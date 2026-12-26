import 'package:flutter_test/flutter_test.dart';

import 'today_look.dart';

// The states of `command_look.json`, by the test that compares each one with
// the whole app on the screen, reached as a person reaches it.

/// What is written in the command line in each state in which it is open.
const Map<String, String> lineStates = {
  'command': '',
  'commandWord': 'no',
  'commandNew': 'nova Ligar para o contador +pes !alta @16:30',
  'commandFont': 'fonte ',
  'commandFontWord': 'fonte s',
  'commandScheme': 'tema ',
  'commandUnknown': 'zz',
  'commandSmallest': '',
};

/// What was run before each state of the status bar.
const Map<String, String> barStates = {
  'commandError': 'zz',
  'commandDone': 'nova Ligar para o contador',
};

/// The states of the panel of the categories.
const List<String> categoryStates = [
  'categories',
  'categoriesAsk',
  'categoriesAskUnused',
  'categoriesEmpty',
  'categoriesSmallest',
  'categoriesHover',
];

/// The states of the list of the fixed tasks.
const List<String> routineStates = [
  'routines',
  'routinesAsk',
  'routinesEmpty',
  'routinesSmallest',
  'routinesHover',
];

/// The states of the form that the list opens.
const List<String> formStates = [
  'routineForm',
  'routineFormStop',
  'routineFormNew',
];

/// The state of the help in the smallest window.
const String helpState = 'helpSmallest';

/// Accepts every part of [look] but those of [except], each of which says why
/// it is left out. An exception of a part that was not measured fails.
bool Function(String path) allBut(TodayLook look, Map<String, String> except) {
  expect(look.parts.keys, containsAll(except.keys));
  return (path) => !except.containsKey(path);
}
