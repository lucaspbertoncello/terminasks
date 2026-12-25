import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/board/cursor_moves.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/cursor/reveal_card.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Takes the person from card to card: the one that is selected also has the
/// focus and is seen whole.
class CursorWalk {
  /// Creates the walk over the providers of the app.
  const CursorWalk(this._ref);

  final Ref _ref;

  /// Goes by [move] from the selected card. Where there is no card to go to, it
  /// does nothing.
  void walk(CursorMove move) {
    final selected = _ref.read(selectedTaskProvider);
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    final next = moveCursor(columns, selected, move);
    // Who asks for an end of the column wants to see it, also from there.
    final isToAnEnd = move == CursorMove.first || move == CursorMove.last;
    if (next == null || (next == selected && !isToAnEnd)) {
      return;
    }
    goTo(next);
  }

  /// Selects the task [id], gives the focus to its card and shows it.
  void goTo(String id) {
    _ref.read(selectedTaskProvider.notifier).select(id);
    final focus = _ref.read(cardFocusProvider(id));
    // Without a parent the card is not on the screen, and its focus would come
    // when it came back.
    if (focus.parent == null) {
      return;
    }
    focus.requestQuietly();
    show(id);
  }

  /// Scrolls the column to the card of the task [id], if it is on the screen.
  void show(String id) {
    final card = _ref.read(cardFocusProvider(id)).context;
    if (card == null) {
      return;
    }
    final duration = TerminalTheme.of(card).motion.cursorSlide;
    unawaited(revealCard(card, duration: duration));
  }

  /// Leaves no card selected, and none with the focus.
  void letGo() {
    _ref.read(selectedTaskProvider.notifier).clear();
    final focused = FocusManager.instance.primaryFocus;
    if (focused != null && isInCard(focused)) {
      focused.unfocus();
    }
  }

  /// Whether [focus] is of a card, or of a button inside of one.
  static bool isInCard(FocusNode focus) {
    return focus is CardFocusNode ||
        focus.ancestors.any((node) => node is CardFocusNode);
  }
}
