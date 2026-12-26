import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_flights.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/board_scene.dart';
import 'package:terminasks/ui/board/motion/board_stage.dart';
import 'package:terminasks/ui/board/motion/board_trips.dart';
import 'package:terminasks/ui/board/motion/day_change.dart';
import 'package:terminasks/ui/board/motion/stage_drag.dart';
import 'package:terminasks/ui/board/motion/stage_turn.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/motion/trip_sounds.dart';
import 'package:terminasks/ui/shared/motion/before_frame.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The stage of the board, between the providers and the columns: it shows what
/// the providers say at once, and moves the cards from where they were seen.
/// Only another day waits a little, for the cards of before to go away.
///
/// While the form is open or a card is dragged it holds what it shows, and then
/// goes to what there is in a single movement. With motion reduced, or with the
/// window hidden, everything takes its place at once.
///
/// It hands itself over to the day that turns, whose cards it moves. It also
/// ends the trips of the tasks, whose cards fly over it.
class BoardMotion extends ConsumerStatefulWidget {
  /// Creates the stage of what [builder] draws.
  const BoardMotion({
    required this.builder,
    this.entersInMotion = false,
    super.key,
  });

  /// Draws a scene. Each card is the `MotionPlace` of its task.
  final Widget Function(BuildContext context, BoardScene scene) builder;

  /// Whether the first cards come in as the ones of a later day, and are not
  /// there at once. Only the first answer counts.
  final bool entersInMotion;

  @override
  ConsumerState<BoardMotion> createState() => _BoardMotionState();
}

class _BoardMotionState extends ConsumerState<BoardMotion> {
  late final BeforeFrame _beforeFrame;
  late final HiddenWindow _window;
  late final DayChange _day;
  late final BoardStage _stage;
  late final StageTurn _turn;
  late final DayTurningNotifier _turns;
  late final BoardTrips _trips;
  late final TripSounds _sounds = TripSounds(ref);
  late final StageDrag _drag = StageDrag(ref, _sounds);

  // Whether the first cards are still to come in.
  late bool _isComing = widget.entersInMotion;

  @override
  void initState() {
    super.initState();
    final flights = BoardFlights(ref, _sounds, _land);
    _beforeFrame = BeforeFrame(_catchUp);
    _window = HiddenWindow(onHide: _hide);
    _turn = StageTurn(
      ref,
      flights,
      readPicture: () => _stage.picture,
      mayMove: () => _mayMove,
      change: setState,
    );
    _day = DayChange(() => setState(_stage.enterDay), turn: _turn);
    _turns = ref.read(dayTurningProvider.notifier)..attach(_turn);
    final picture = ref.read(boardPictureProvider);
    _stage = BoardStage(context, picture, flights, _day);
    _trips = BoardTrips(ref, flights, () => _stage.picture.columns);
    // Before anything is built again, what is on the screen is still where it
    // was.
    ref
      ..listenManual(boardPictureProvider, (_, _) => _beforeFrame.ask())
      ..listenManual(openLayerProvider, (_, _) => _beforeFrame.ask())
      ..listenManual<CardDrag?>(cardDragProvider, _followDrag);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = TerminalTheme.of(context).motion;
    if (_isComing && _mayMove) {
      _day.enter(_stage.picture, motion);
    }
    _isComing = false;
  }

  @override
  void dispose() {
    _beforeFrame.cancel();
    _turns.detach(_turn);
    _stage.dispose();
    _trips.dispose();
    _window.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasFailed = ref.watch(
      boardProvider.select((board) => board is AsyncError),
    );
    final scene = _stage.scene(hasFailed: hasFailed, onGone: _letGo);
    return widget.builder(context, _drag.dress(scene, _stage.picture.filter));
  }

  /// Whether the board stays as it is, whatever changes under it. What else
  /// opens over it, as the calendar or the help, does not hold it.
  bool get _isHeld {
    return ref.read(openLayerProvider) is TaskFormLayer ||
        ref.read(cardDragProvider) != null;
  }

  /// Whether anybody sees what moves, and wants to.
  bool get _mayMove {
    return !_window.isHidden && !TerminalTheme.of(context).motion.isReduced;
  }

  /// Goes to what the providers say now, unless something holds the board.
  void _catchUp({bool isAtOnce = false}) {
    final now = ref.read(boardPictureProvider);
    final before = _stage.picture;
    if (now == before || _isHeld) {
      return;
    }
    final change = boardChange(before, now, trips: ref.read(taskTripsProvider));
    setState(() {
      _stage.goTo(now, change, mayMove: !isAtOnce && _mayMove);
    });
    _sounds.depart(before, now);
    _trips.checkSoon();
  }

  /// The card in the hand has another place to go to, or it is back: the board
  /// goes on from there to what there is.
  void _followDrag(CardDrag? last, CardDrag? next) {
    final drags = ref.read(cardDragProvider.notifier);
    final saved = drags.lastSaved();
    final isRefused = saved == null && !drags.wasCancelled();
    setState(() {
      if (last == null) {
        _stage.forgetEntrances();
      }
      _drag.follow(next, isRefused: isRefused);
    });
    if (last == null || next != null) {
      return;
    }
    if (saved != null) {
      _stage.picture = _drag.leave(_stage.picture, last, saved);
    }
    // What is refused is undone, and that does not move.
    _catchUp(isAtOnce: isRefused);
    if (saved == null) {
      _drag.returnCard(last.task.id, _stage.picture);
    }
  }

  /// The window is hidden, and no frame comes for what was waiting for one.
  void _hide() {
    setState(_stage.settle);
    _trips.checkSoon();
    _catchUp();
  }

  /// The copy of the card of the task [id] got there.
  void _land(String id) {
    _letGo(id);
    _trips.check();
  }

  /// The card of the task [id] is not seen anymore. One that went when
  /// everything settled may still tell it, when nothing was built since.
  void _letGo(String id) {
    if (_stage.holds(id)) {
      setState(() => _stage.letGo(id));
      _drag.closeRoom(id);
    }
  }
}
