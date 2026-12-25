import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Takes a card away: it fades and shrinks a little, in its place. Or only out
/// of reach, when something else takes it away.
class CardExit extends StatefulWidget {
  /// Creates the exit of [child].
  const CardExit({
    required this.isLeaving,
    required this.onGone,
    required this.isSettled,
    required this.child,
    this.isAway = false,
    super.key,
  });

  static const double _lastScale = 0.96;

  /// Whether the card is on its way out. It takes neither the mouse nor the
  /// focus then. One that stays after all comes back from how it is seen.
  final bool isLeaving;

  /// Whether the card is already out of reach, though it does not fade. It
  /// takes neither the mouse nor the focus then.
  final bool isAway;

  /// Whether a card that stays is whole at once, also when it was coming back.
  final bool isSettled;

  /// Tells that the card is not seen anymore. With motion reduced it would do
  /// so at once, while the screen is being built: nothing leaves then.
  final VoidCallback onGone;

  /// The card.
  final Widget child;

  bool get _isOutOfReach => isLeaving || isAway;

  @override
  State<CardExit> createState() => _CardExitState();
}

class _CardExitState extends State<CardExit>
    with SingleTickerProviderStateMixin {
  late final AnimationController _exit = AnimationController(vsync: this)
    ..addStatusListener(_tellGone);
  final FocusNode _inside = FocusNode(debugLabel: 'card exit');

  @override
  void didUpdateWidget(CardExit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._isOutOfReach && !oldWidget._isOutOfReach) {
      _letFocusGo();
    }
    if (widget.isSettled && !widget.isLeaving) {
      if (!_exit.isDismissed) {
        _exit.value = 0;
      }
      return;
    }
    if (widget.isLeaving == oldWidget.isLeaving) {
      return;
    }
    _exit.duration = TerminalTheme.of(context).motion.cardOut;
    if (widget.isLeaving) {
      _exit.forward();
    } else {
      _exit.reverse();
    }
  }

  @override
  void dispose() {
    _exit.dispose();
    _inside.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurveTween(curve: TerminalTheme.of(context).motion.leave);
    return FadeTransition(
      opacity: _exit.drive(Tween<double>(begin: 1, end: 0).chain(curve)),
      child: ScaleTransition(
        scale: _exit.drive(
          Tween<double>(begin: 1, end: CardExit._lastScale).chain(curve),
        ),
        child: IgnorePointer(
          ignoring: widget._isOutOfReach,
          child: Focus(
            focusNode: _inside,
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            descendantsAreFocusable: !widget._isOutOfReach,
            child: widget.child,
          ),
        ),
      ),
    );
  }

  /// To the frame of the app. On its own, Flutter gives it to what had it
  /// before, and another card would be selected.
  void _letFocusGo() {
    if (_inside.hasFocus) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _tellGone(AnimationStatus status) {
    if (status.isCompleted) {
      widget.onGone();
    }
  }
}
