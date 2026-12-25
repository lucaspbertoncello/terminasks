import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The ground of the accent behind the open tab, which slides to another one.
/// It has to be in a [Stack].
class WeekMarker extends StatelessWidget {
  /// Creates the marker of the tab in [place].
  const WeekMarker({required this.place, super.key});

  /// Where the open tab is in the strip.
  final WeekPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return AnimatedPositioned(
      duration: theme.motion.dayIndicator,
      curve: theme.motion.glide,
      left: place.left,
      width: place.width,
      top: 0,
      bottom: 0,
      child: DecoratedBox(
        key: const ValueKey('dayIndicator'),
        decoration: BoxDecoration(
          color: theme.colors.accent,
          borderRadius: BorderRadius.circular(TerminalCorners.control),
        ),
      ),
    );
  }
}
