import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_moves.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/board/cursor_moves.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot_of.dart';
import 'package:terminasks/ui/agenda/reveal_in_agenda.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_reach_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_walk_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Takes the person from card to card of the board, or from block to block of
/// the agenda when it is the view on screen: the one that is selected also has
/// the focus and is seen whole. On the heatmap, which has no card, the same
/// steps go from day to day.
class CursorWalk {
  /// Creates the walk over the providers of the app.
  CursorWalk(this._ref);

  final Ref _ref;

  // Who gets the cursor of each card on its way out, by the id of its task.
  final Map<String, String?> _heirs = {};

  AppView get _view => _ref.read(viewProvider);

  /// Goes by [move] from the selected card, or from its heir when it is on its
  /// way out. Where there is no card to go to, it does nothing.
  ///
  /// It is the only step of the person, and the only one that is heard: what the
  /// app does by itself goes by the others. In the agenda, also the step that
  /// goes nowhere is heard.
  void walk(CursorMove move) {
    final selected = _ref.read(selectedTaskProvider);
    switch (_view) {
      case AppView.board:
        _walkOnBoard(selected, move);
      case AppView.agenda:
        _walkInAgenda(selected, move);
      case AppView.heatmap:
        _ref.read(heatmapWalkProvider).walk(move);
    }
  }

  /// The card that gets the cursor of the task [id], the one below or else the
  /// one above. Null when it is alone in its column, or not on the board:
  /// another day may have been opened. Outside the board, nobody gets it.
  String? heirOf(String id) {
    if (_view != AppView.board || !_isOnBoard(id)) {
      return null;
    }
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    for (final move in [CursorMove.down, CursorMove.up]) {
      final beside = moveCursor(columns, id, move);
      if (beside != id) {
        return beside;
      }
    }
    return null;
  }

  /// Waits for the card of the task [from] to leave the screen, and then takes
  /// the cursor to the card [to], or lets it go when there is none. A person
  /// who went to another card in the meantime stays there.
  Future<void> pass({required String from, required String? to}) async {
    _heirs[from] = to;
    await _cardGone(from);
    _heirs.remove(from);
    if (!_ref.mounted || _ref.read(selectedTaskProvider) != from) {
      return;
    }
    if (to == null || !_isOnBoard(to)) {
      letGo();
    } else if (_isFocusFree()) {
      goTo(to);
    } else {
      _ref.read(selectedTaskProvider.notifier).select(to);
      show(to);
    }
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

  /// Scrolls the column, or the agenda, to the task [id], if it is on the
  /// screen.
  void show(String id) {
    final focus = _ref.read(cardFocusProvider(id));
    if (_view == AppView.agenda) {
      revealInAgenda(focus);
      return;
    }
    final card = focus.context;
    if (card == null) {
      return;
    }
    final duration = TerminalTheme.of(card).motion.cursorSlide;
    unawaited(scrollToShow(card, duration: duration));
  }

  /// Leaves no card selected, and none with the focus.
  void letGo() {
    _ref.read(selectedTaskProvider.notifier).clear();
    final focused = FocusManager.instance.primaryFocus;
    if (focused != null && _isInCard(focused)) {
      focused.unfocus();
    }
  }

  void _tick() => _ref.read(playSoundProvider)(AppSound.tick);

  void _walkOnBoard(String? selected, CursorMove move) {
    final from = _heirs.containsKey(selected) ? _heirs[selected] : selected;
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    final next = moveCursor(columns, from, move);
    // Who asks for an end of the column wants to see it, also from there.
    final isToAnEnd = move == CursorMove.first || move == CursorMove.last;
    if (next == null || (next == from && !isToAnEnd)) {
      return;
    }
    _tick();
    goTo(next);
  }

  void _walkInAgenda(String? selected, CursorMove move) {
    _tick();
    final week = _ref.read(agendaProvider).value;
    final next = week == null ? null : moveInAgenda(week, selected, move);
    if (next != null) {
      goTo(next);
    }
  }

  bool _isOnBoard(String id) {
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    return taskIn(columns, id) != null;
  }

  /// Ends once the card of the task [id] is not on the screen.
  Future<void> _cardGone(String id) async {
    final focus = _ref.read(cardFocusProvider(id));
    final card = focus.parent == null ? null : focus.context;
    if (card != null) {
      await MotionPlaces.maybeOf(card)?.gone(placeOfCard(id));
    }
  }

  /// Whether the focus is still with the cards, or with nobody.
  bool _isFocusFree() {
    final focused = FocusManager.instance.primaryFocus;
    return _ref.read(cardReachProvider)() == CardReach.focus &&
        (focused == null || focused is FocusScopeNode || _isInCard(focused));
  }

  /// Whether [focus] is of a card or of an item of the agenda, or of a button
  /// inside of one.
  static bool _isInCard(FocusNode focus) {
    return focus is CardFocusNode ||
        agendaSpotOf(focus) != null ||
        focus.ancestors.any((node) => node is CardFocusNode);
  }
}
