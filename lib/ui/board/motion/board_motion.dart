import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_flights.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/board_scene.dart';
import 'package:terminasks/ui/board/motion/board_stage.dart';
import 'package:terminasks/ui/board/motion/board_trips.dart';
import 'package:terminasks/ui/board/motion/day_change.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/shared/motion/before_frame.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The stage of the board, between the providers and the columns: it shows what
/// the providers say at once, and moves the cards from where they were seen.
/// Only another day waits a little, for the cards of before to go away.
///
/// While the form is open it holds what it shows, and then goes to what there
/// is in a single movement. With motion reduced, or with the window hidden,
/// everything takes its place at once.
///
/// It also ends the trips of the tasks, whose cards fly over it.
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
  late final BoardTrips _trips;

  // Whether the first cards are still to come in.
  late bool _isComing = widget.entersInMotion;

  @override
  void initState() {
    super.initState();
    final flights = BoardFlights(ref, _land);
    _beforeFrame = BeforeFrame(_catchUp);
    _window = HiddenWindow(onHide: _hide);
    _day = DayChange(() => setState(_stage.enterDay));
    _stage = BoardStage(context, ref.read(boardPictureProvider), flights, _day);
    _trips = BoardTrips(ref, flights, () => _stage.picture.columns);
    // Before anything is built again, what is on the screen is still where it
    // was.
    ref
      ..listenManual(boardPictureProvider, (_, _) => _beforeFrame.ask())
      ..listenManual(openLayerProvider, (_, _) => _beforeFrame.ask());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = TerminalTheme.of(context).motion;
    if (_isComing && !_window.isHidden && !motion.isReduced) {
      _day.enter(_stage.picture, motion);
    }
    _isComing = false;
  }

  @override
  void dispose() {
    _beforeFrame.cancel();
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
    return widget.builder(
      context,
      _stage.scene(hasFailed: hasFailed, onGone: _letGo),
    );
  }

  /// Goes to what the providers say now, unless the form is open.
  void _catchUp() {
    final now = ref.read(boardPictureProvider);
    if (now == _stage.picture || ref.read(openLayerProvider) is TaskFormLayer) {
      return;
    }
    final change = boardChange(
      _stage.picture,
      now,
      trips: ref.read(taskTripsProvider),
    );
    final mayMove =
        !_window.isHidden && !TerminalTheme.of(context).motion.isReduced;
    setState(() => _stage.goTo(now, change, mayMove: mayMove));
    _trips.checkSoon();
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
    }
  }
}
