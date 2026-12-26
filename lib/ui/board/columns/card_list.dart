import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';
import 'package:terminasks/ui/shared/scroll/reveal_focused.dart';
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

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final reach = metrics.snap(CardList.reach);
    return RevealFocused(
      placeOf: _cardToShow,
      child: TerminalScrollArea(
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
      ),
    );
  }

  /// The card with the focus in it, when a key took it there.
  BuildContext? _cardToShow(
    FocusNode focus,
    List<BuildContext> path, {
    required bool isByKey,
  }) {
    // The mouse is already on it, and one that was asked for quietly stays.
    if (!isByKey || (focus is CardFocusNode && focus.isQuiet)) {
      return null;
    }
    final list = _list.currentContext;
    final above = list == null ? -1 : path.indexOf(list);
    return above > 0 ? path[above - 1] : null;
  }
}
