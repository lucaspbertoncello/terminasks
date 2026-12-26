import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/shared/motion/sliding_fade.dart';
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
    // Nothing changes its cue: another view is another one of these.
    return Entrance(
      cue: true,
      isNew: true,
      duration: motion.viewIn,
      curve: motion.glide,
      builder: (way, _) =>
          SlidingFade(way: way, from: const Offset(0, _way), child: child),
    );
  }
}
