import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';
import 'package:terminasks/ui/shared/scroll/reveal_card.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The cards of a column, one below the other, which scroll when they do not
/// fit.
///
/// A card that gets the focus from the keyboard, or that has a button that gets
/// it, is shown whole, unless it was asked for quietly.
class CardList extends StatefulWidget {
  /// Creates the list of [cards].
  const CardList({required this.cards, this.controller, super.key});

  /// How far the list goes above and below the cards: the room of what is drawn
  /// around one of them.
  static const double reach = 4;

  /// The room between two cards.
  static const double gap = 10;

  static const double _right = 8;

  /// The cards from the top. The key of each one keeps its state.
  final List<Widget> cards;

  /// Who else scrolls it, when somebody does.
  final ScrollController? controller;

  @override
  State<CardList> createState() => _CardListState();
}

class _CardListState extends State<CardList> {
  final GlobalKey _list = GlobalKey();

  // Who had the focus last, here or not.
  FocusNode? _last;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_showFocused);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_showFocused);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final reach = metrics.snap(CardList.reach);
    return TerminalScrollArea(
      controller: widget.controller,
      padding: EdgeInsets.fromLTRB(
        0,
        reach,
        metrics.snap(CardList._right),
        reach,
      ),
      child: Column(
        key: _list,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.snap(CardList.gap),
        children: widget.cards,
      ),
    );
  }

  /// On its own, Flutter scrolls only in the way of the Tab, and only to the
  /// button that got the focus.
  void _showFocused() {
    final FocusManager(primaryFocus: focus, :rootScope, :highlightMode) =
        FocusManager.instance;
    // The root has it while the window does not, and then gives it back, also
    // to a card that was asked for quietly: the column stays where the person
    // left it.
    if (focus == rootScope || focus == _last) {
      return;
    }
    _last = focus;
    if (highlightMode != FocusHighlightMode.traditional) {
      // The mouse is already on it.
      return;
    }
    if (focus is CardFocusNode && focus.isQuiet) {
      return;
    }
    final card = _focusedCard();
    if (card == null) {
      return;
    }
    unawaited(revealCard(card, duration: Duration.zero));
  }

  /// The card of this list with the focus in it, or null.
  BuildContext? _focusedCard() {
    final list = _list.currentContext;
    BuildContext? card = FocusManager.instance.primaryFocus?.context;
    var isHere = false;
    card?.visitAncestorElements((above) {
      isHere = above == list;
      if (!isHere) {
        card = above;
      }
      return !isHere;
    });
    return isHere ? card : null;
  }
}
