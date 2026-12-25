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
import 'package:terminasks/ui/board/motion/board_trips.dart';
import 'package:terminasks/ui/board/motion/card_entrance.dart';
import 'package:terminasks/ui/board/motion/card_exit.dart';
import 'package:terminasks/ui/board/motion/card_veil.dart';
import 'package:terminasks/ui/board/motion/held_cards.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/shared/motion/before_frame.dart';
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
///
/// It also ends the trips of the tasks, whose cards fly over it.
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

  late final BeforeFrame _beforeFrame;
  late final HiddenWindow _window;
  late final BoardTrips _trips;

  @override
  void initState() {
    super.initState();
    _shown = ref.read(boardPictureProvider);
    _beforeFrame = BeforeFrame(_catchUp);
    _window = HiddenWindow(onHide: _hide);
    _trips = BoardTrips(ref, () => _shown.columns);
    // Before anything is built again, what is on the screen is still where it
    // was.
    ref
      ..listenManual(boardPictureProvider, (_, _) => _beforeFrame.ask())
      ..listenManual(openLayerProvider, (_, _) => _beforeFrame.ask());
  }

  @override
  void dispose() {
    _beforeFrame.cancel();
    _trips.dispose();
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
        child: CardVeil(id: id, child: card),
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
    final trips = ref.read(taskTripsProvider);
    final change = boardChange(_shown, now, trips: trips);
    final mayMove =
        !_window.isHidden && !TerminalTheme.of(context).motion.isReduced;
    setState(() {
      switch (change) {
        case CardsMove() when mayMove:
          _moveCards(change, now);
        case NothingMoves() when hasSamePlaces(_shown, now):
          // What is on its way goes on: only what the cards say is new.
          break;
        case CardsMove() || NothingMoves() || AnotherDay():
          _settle();
      }
      _shown = now;
    });
    _trips.checkSoon();
  }

  /// The window is hidden, and no frame comes for what was waiting for one.
  void _hide() {
    setState(_settle);
    _catchUp();
  }

  /// Ends every movement: each card takes its place at once, and the ones that
  /// were leaving are gone.
  void _settle() {
    _trips.dropAll();
    _slide(Duration.zero);
    _held = const {};
    _entering = const {};
    _isSettled = true;
  }

  void _moveCards(CardsMove change, BoardPicture next) {
    final CardsMove(:added, :removed, :crossing) = change;
    _trips.drop(removed);
    _slide(TerminalTheme.of(context).motion.makeRoom);
    _isSettled = false;
    _entering = added;
    // One that was leaving may be back.
    _held = {..._held, ...heldCards(_columns, removed)}
      ..removeWhere((id, _) => added.contains(id));
    _trips.takeOff(
      crossing,
      columnsWithHeld(next.columns ?? const [], _held.values),
    );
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
    final names = placedCards(_columns).map((card) => placeOfCard(card.id));
    places?.slide({
      for (final name in names) name: ?places.shownOf(name),
    }, duration);
  }
}
