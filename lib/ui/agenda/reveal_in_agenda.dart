import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_view.dart';
import 'package:terminasks/ui/board/cursor/reveal_card.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

// What the ring of an item takes above and below it.
const double _ringRoom = 2;

/// Scrolls the agenda until the item that has [focus] is seen whole, below the
/// header of the days and with the room of its ring. Nothing happens when it is
/// not on screen.
void revealInAgenda(FocusNode focus) {
  final inside = focus.context;
  final item = inside == null ? null : AgendaItemView.around(inside);
  if (item == null) {
    return;
  }
  final theme = TerminalTheme.of(item);
  unawaited(
    revealCard(
      item,
      duration: theme.motion.cursorSlide,
      margin: EdgeInsets.only(
        top: headerHeight(theme.metrics) + _ringRoom,
        bottom: _ringRoom,
      ),
    ),
  );
}
