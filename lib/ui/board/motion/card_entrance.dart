import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/motion/card_arrivals.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Brings a card in. Alone, once the others made room for it, it comes from a
/// little above and grows to its size. With the whole board, it comes from the
/// right, a little after the ones before it.
class CardEntrance extends StatefulWidget {
  /// Creates the entrance of [child].
  const CardEntrance({
    required this.isNew,
    required this.isSettled,
    required this.child,
    this.boardPlace,
    super.key,
  });

  // From how far above it comes alone, and how small.
  static const double _fromAbove = 12;
  static const double _firstScale = 0.97;

  // From how far at the right it comes with the board.
  static const double _fromTheRight = 22;

  /// Whether the card comes in. Only the first answer counts: it comes in once,
  /// and until the end.
  final bool isNew;

  /// Whether the card is in its place at once, also when it was coming in.
  final bool isSettled;

  /// Its place, when the whole board comes in with it. As with [isNew], only the
  /// first answer counts.
  final BoardPlace? boardPlace;

  /// The card.
  final Widget child;

  @override
  State<CardEntrance> createState() => _CardEntranceState();
}

class _CardEntranceState extends State<CardEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    value: widget.isNew ? 0 : 1,
  );
  late final BoardPlace? _boardPlace;

  @override
  void initState() {
    super.initState();
    _boardPlace = widget.boardPlace;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrance.isDismissed) {
      final (:wait, :time) = _timesIn(TerminalTheme.of(context).motion);
      _entrance
        ..duration = wait + time
        ..forward();
    }
  }

  @override
  void didUpdateWidget(CardEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSettled && !_entrance.isCompleted) {
      _entrance.value = 1;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    final (:wait, :time) = _timesIn(motion);
    final whole = wait + time;
    final start = whole == Duration.zero
        ? 0.0
        : wait.inMilliseconds / whole.inMilliseconds;
    final way = _entrance.drive(
      CurveTween(curve: Interval(start, 1, curve: motion.glide)),
    );
    return FadeTransition(
      opacity: way,
      child: MatrixTransition(
        animation: way,
        onTransform: _boardPlace == null ? _fromAboveAt : _fromTheRightAt,
        child: widget.child,
      ),
    );
  }

  /// What it waits before it moves, and how long it moves.
  ({Duration wait, Duration time}) _timesIn(TerminalMotion motion) {
    return switch (_boardPlace) {
      null => (wait: motion.cardInDelay, time: motion.cardIn),
      (:final column, :final row) => (
        wait: motion.dayInColumnStep * column + motion.dayInRowStep * row,
        time: motion.dayIn,
      ),
    };
  }

  Matrix4 _fromAboveAt(double way) {
    const first = CardEntrance._firstScale;
    final scale = first + (1 - first) * way;
    return Matrix4.translationValues(0, -CardEntrance._fromAbove * (1 - way), 0)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Matrix4 _fromTheRightAt(double way) {
    return Matrix4.translationValues(
      CardEntrance._fromTheRight * (1 - way),
      0,
      0,
    );
  }
}
