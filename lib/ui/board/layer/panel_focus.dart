import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';

// What the panels with lines that leave share: where the focus of a line goes,
// and how who gets it is seen.

// The rest of the box of a field around its text, with the ring.
const EdgeInsets _roomAround = EdgeInsets.all(8);

/// Gives the focus to [node], on the screen now or in the next frame, and
/// brings it into sight.
void giveFocusInSight(FocusNode node) {
  node.requestFocus();
  keepInSight(node);
}

/// Scrolls the panel until [node] is seen whole, once it has its place.
void keepInSight(FocusNode node) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (node.context case final place? when place.mounted) {
      unawaited(
        scrollToShow(place, duration: Duration.zero, margin: _roomAround),
      );
    }
  });
}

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
