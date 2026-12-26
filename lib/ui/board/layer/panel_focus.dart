import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';

// What the panels with lines that leave share: where the focus of a line goes.

/// Gives the focus of a line to who [findHeir] finds, unless it is somewhere
/// else by now.
///
/// The answer that destroys takes no focus with a click, which leaves it
/// nowhere: with [isAsked], the line has its question open, and that is still
/// of the line.
void passFocusOfLine({
  required bool isInLine,
  required bool isAsked,
  required FocusNode Function() findHeir,
}) {
  final isNowhere = FocusManager.instance.primaryFocus is FocusScopeNode;
  if (isInLine || (isAsked && isNowhere)) {
    giveFocusInSight(findHeir());
  }
}

/// The line that gets the focus when the line [id], one of [before], goes and
/// [left] are the ones that stay: the next one, or the one before when it was
/// the last; null without any.
String? heirLine(
  String id, {
  required Iterable<String> before,
  required Iterable<String> left,
}) {
  final staying = {...left}..remove(id);
  final ids = [...before];
  final place = ids.indexOf(id);
  return ids.skip(place + 1).where(staying.contains).firstOrNull ??
      ids.take(place).where(staying.contains).lastOrNull;
}
