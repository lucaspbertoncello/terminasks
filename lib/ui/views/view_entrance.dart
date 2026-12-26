import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Brings a view up to its place as it takes the place of another one. The
/// board has none: it brings its own cards in.
class ViewEntrance extends StatelessWidget {
  /// Moves [child] up as it appears, when [entersInMotion]. It only starts again
  /// with another key.
  const ViewEntrance({
    required this.entersInMotion,
    required this.child,
    super.key,
  });

  // From how far below it comes.
  static const double _way = 8;

  /// Whether it comes in, or is in its place from the start.
  final bool entersInMotion;

  /// The view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!entersInMotion) {
      return child;
    }
    final motion = TerminalTheme.of(context).motion;
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: motion.viewIn,
      curve: motion.glide,
      builder: (_, shown, view) => Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, (1 - shown) * _way),
          child: view,
        ),
      ),
      child: child,
    );
  }
}
