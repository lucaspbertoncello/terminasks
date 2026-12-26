import 'package:flutter/painting.dart';
import 'package:terminasks/domain/settings/tone.dart';

const List<String> _buttons = ['todayButton', 'newTaskButton'];

/// What is under the view switcher in today's smallest window: here the line of
/// the filters ends before it.
const List<String> _underSwitcher = ['filter:status', 'search', 'clearFilters'];

/// How wide the buttons of the window are: today's app does not have them.
const double _windowButtons = 138;

/// How much wider the cap of the two arrows is here. Today's app takes them
/// from another font, and what comes after them starts earlier.
const double _arrows = 1.3;

/// What has the arrows in it: the hint and their cap.
const List<String> _withArrows = ['hint:2', 'hint:2/key:1'];

/// In the light, the name of the tone beside the notes button is one letter
/// shorter than in the dark, where the button was measured.
const double _shorterTone = 7.86;

const String _notes = 'notesButton';

final RegExp _afterArrows = RegExp('^hint:(2/name|[3-9])');

/// Whether this app draws [path] as today's app does in [state]: the arrows are
/// of another font, and in the smallest window the bar at the top has less
/// room and the filters do not go under the view switcher.
bool isFrameOfToday(String path, String state) {
  final isLeftOutWhenSmall = [
    ..._buttons,
    ..._underSwitcher,
  ].any(path.startsWith);
  return !_withArrows.contains(path) &&
      !(state == 'boardSmallest' && isLeftOutWhenSmall);
}

/// Whether [path] is the mark of the notes button in the light, whose point was
/// measured where it stands there: moved as its box, it would be looked for
/// beside it.
bool isNotesMarkOfLight(String path, Tone tone) {
  return tone == Tone.light && path == '$_notes/mark';
}

/// How far from its place of today [path] is, in [tone].
Offset frameShiftOf(String path, Tone tone) {
  if (tone == Tone.light && path.startsWith(_notes)) {
    return const Offset(_shorterTone, 0);
  }
  if (_buttons.any(path.startsWith)) {
    return const Offset(-_windowButtons, 0);
  }
  return Offset(_afterArrows.hasMatch(path) ? _arrows : 0, 0);
}
