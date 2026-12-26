import 'package:flutter/painting.dart';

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

/// How far from its place of today [path] is.
Offset frameShiftOf(String path) {
  if (_buttons.any(path.startsWith)) {
    return const Offset(-_windowButtons, 0);
  }
  return Offset(_afterArrows.hasMatch(path) ? _arrows : 0, 0);
}
