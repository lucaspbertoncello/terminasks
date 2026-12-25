import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/card_entrance.dart';
import 'package:terminasks/ui/board/motion/card_exit.dart';
import 'package:terminasks/ui/board/motion/held_cards.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the board shows at a moment: its columns, with the cards that are still
/// leaving, and what moves or hides each card.
///
/// Every card goes through `dress`, always: what it puts around a card is the
/// same before, during and after a movement, so the card keeps its state.
typedef BoardScene = ({
  List<BoardColumn> columns,
  Widget Function(String id, Widget card) dress,
});

/// The stage of the board, between the providers and the columns: it shows what
/// the providers say at once, and moves the cards from where they were seen.
///
/// While the form is open it holds what it shows, and then goes to what there
/// is in a single movement. With motion reduced, or with the window hidden,
/// everything takes its place at once.
class BoardMotion extends ConsumerStatefulWidget {
  /// Creates the stage of what [builder] draws.
  const BoardMotion({required this.builder, super.key});

  /// Draws a scene. Each card is the `MotionPlace` of its task.
  final Widget Function(BuildContext context, BoardScene scene) builder;

  @override
  ConsumerState<BoardMotion> createState() => _BoardMotionState();
}

class _BoardMotionState extends ConsumerState<BoardMotion> {
  // The last one that was taken to the screen.
  late BoardPicture _shown;

  // The cards that are leaving, by the ids of their tasks.
  Map<String, HeldCard> _held = const {};

  // The ids of the last cards that came. They may be in their places already.
  Set<String> _entering = const {};

  // Whether nothing moved since everything took its place at once.
  bool _isSettled = true;

  late final HiddenWindow _window;

  @override
  void initState() {
    super.initState();
    _shown = ref.read(boardPictureProvider);
    _window = HiddenWindow(onHide: () => setState(_settle));
    // They tell before anything is built again: what is on the screen is still
    // where it was.
    ref
      ..listenManual(boardPictureProvider, (_, _) => _catchUp())
      ..listenManual(openLayerProvider, (_, _) => _catchUp());
  }

  @override
  void dispose() {
    _window.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasFailed = ref.watch(
      boardProvider.select((board) => board is AsyncError),
    );
    // Whatever the filter leaves out, the failure has where to be told.
    final filter = hasFailed ? BoardFilter.empty : _shown.filter;
    final columns =
        _shown.columns ?? boardColumns(const [], filter, categoryIds: const {});
    return widget.builder(context, (
      columns: columnsWithHeld(columns, _held.values),
      dress: _dress,
    ));
  }

  Widget _dress(String id, Widget card) {
    return CardExit(
      isLeaving: _held.containsKey(id),
      isSettled: _isSettled,
      onGone: () => _letGo(id),
      child: CardEntrance(
        isNew: _entering.contains(id),
        isSettled: _isSettled,
        child: card,
      ),
    );
  }

  /// The columns on the screen.
  List<BoardColumn> get _columns {
    return columnsWithHeld(_shown.columns ?? const [], _held.values);
  }

  /// Goes to what the providers say now, unless the form is open.
  void _catchUp() {
    final now = ref.read(boardPictureProvider);
    if (now == _shown || ref.read(openLayerProvider) is TaskFormLayer) {
      return;
    }
    final change = boardChange(_shown, now);
    final mayMove =
        !_window.isHidden && !TerminalTheme.of(context).motion.isReduced;
    setState(() {
      switch (change) {
        case CardsMove(:final added, :final removed) when mayMove:
          _moveCards(added: added, removed: removed);
        case NothingMoves() when _hasSamePlacesIn(now):
          // What is on its way goes on: only what the cards say is new.
          break;
        case CardsMove() || NothingMoves() || AnotherDay():
          _settle();
      }
      _shown = now;
    });
  }

  /// Ends every movement: each card takes its place at once, and the ones that
  /// were leaving are gone.
  void _settle() {
    _slide(Duration.zero);
    _held = const {};
    _entering = const {};
    _isSettled = true;
  }

  /// Whether [picture] leaves every card and every column where it is.
  bool _hasSamePlacesIn(BoardPicture picture) {
    return picture.filter == _shown.filter &&
        listEquals(placedCards(picture.columns), placedCards(_shown.columns));
  }

  void _moveCards({required Set<String> added, required Set<String> removed}) {
    _slide(TerminalTheme.of(context).motion.makeRoom);
    _isSettled = false;
    _entering = added;
    // One that was leaving may be back.
    _held = {..._held, ...heldCards(_columns, removed)}
      ..removeWhere((id, _) => added.contains(id));
  }

  /// The card of the task [id] is not seen anymore: the others close its room.
  void _letGo(String id) {
    if (!_held.containsKey(id)) {
      // It went when everything settled, and nothing was built since.
      return;
    }
    setState(() {
      _slide(TerminalTheme.of(context).motion.makeRoom);
      _held = {..._held}..remove(id);
    });
  }

  /// Takes each card from where it is seen now to its next place.
  void _slide(Duration duration) {
    final places = MotionPlaces.maybeOf(context);
    if (places == null) {
      return;
    }
    final names = placedCards(_columns).map((card) => placeOfCard(card.id));
    places.slide({
      for (final name in names) name: ?places.shownOf(name),
    }, duration);
  }
}
