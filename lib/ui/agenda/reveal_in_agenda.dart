import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_view.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

// What the ring of an item takes above and below it.
const double _ringRoom = 2;

/// Scrolls the agenda until the item that has [focus] is seen whole, below the
/// header of the days and with the room of its ring. It goes there as the cursor
/// does, or is there already when [isAtOnce]. Nothing happens when the item is
/// not on screen.
void revealInAgenda(FocusNode focus, {bool isAtOnce = false}) {
  final inside = focus.context;
  final item = inside == null ? null : AgendaItemView.around(inside);
  if (item == null) {
    return;
  }
  final theme = TerminalTheme.of(item);
  unawaited(
    scrollToShow(
      item,
      duration: isAtOnce ? Duration.zero : theme.motion.cursorSlide,
      margin: EdgeInsets.only(
        top: headerHeight(theme.metrics) + _ringRoom,
        bottom: _ringRoom,
      ),
    ),
  );
}
