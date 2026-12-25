import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Brings a card in: once the others made room for it, it comes from a little
/// above and grows to its size.
class CardEntrance extends StatefulWidget {
  /// Creates the entrance of [child].
  const CardEntrance({
    required this.isNew,
    required this.isSettled,
    required this.child,
    super.key,
  });

  // From how far above it comes, and how small.
  static const double _wayIn = 12;
  static const double _firstScale = 0.97;

  /// Whether the card comes in. Only the first answer counts: it comes in once,
  /// and until the end.
  final bool isNew;

  /// Whether the card is in its place at once, also when it was coming in.
  final bool isSettled;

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrance.isDismissed) {
      final motion = TerminalTheme.of(context).motion;
      _entrance
        ..duration = motion.cardInDelay + motion.cardIn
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
    final whole = motion.cardInDelay + motion.cardIn;
    final start = whole == Duration.zero
        ? 0.0
        : motion.cardInDelay.inMilliseconds / whole.inMilliseconds;
    final way = _entrance.drive(
      CurveTween(curve: Interval(start, 1, curve: motion.glide)),
    );
    return FadeTransition(
      opacity: way,
      child: MatrixTransition(
        animation: way,
        onTransform: _transformAt,
        child: widget.child,
      ),
    );
  }

  Matrix4 _transformAt(double way) {
    const first = CardEntrance._firstScale;
    final scale = first + (1 - first) * way;
    return Matrix4.translationValues(0, -CardEntrance._wayIn * (1 - way), 0)
      ..scaleByDouble(scale, scale, 1, 1);
  }
}
