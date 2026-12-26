import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The face of a button of the status bar: its ground and its name, which light
/// up, and what comes before and after the name.
class BarButtonFace extends StatelessWidget {
  /// Creates the face that says [name].
  const BarButtonFace({
    required this.name,
    required this.nameKey,
    required this.isLit,
    this.before = const [],
    this.after = const [],
    this.ink,
    super.key,
  });

  /// The height of a button of the status bar.
  static const double height = 24;

  // At each side, in characters.
  static const double _padding = 0.8;

  /// What is written on it.
  final String name;

  /// The key of the box of the name.
  final Key nameKey;

  /// Whether it is under the mouse, or what it opens is open.
  final bool isLit;

  /// The color of a name that keeps it, lit or not. Null for the usual ones.
  final Color? ink;

  /// What is drawn before the name, each placed from the top of the button.
  final List<Widget> before;

  /// What is drawn after the name, each placed from the top of the button.
  final List<Widget> after;

  /// How wide a face with only [name] is, before it is fitted to the pixels of
  /// the screen.
  static double widthOf(TerminalMetrics metrics, String name) {
    return (name.length + 2 * _padding) * metrics.smallCharacter;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final colors = theme.colors;
    final metrics = theme.metrics;
    final motion = theme.motion;
    final room = metrics.snap(height);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: room,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_padding * metrics.smallCharacter),
      ),
      decoration: BoxDecoration(
        color: isLit ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...before,
          Padding(
            padding: EdgeInsets.only(
              top: metrics.snap((room - TerminalTypography.smallLine) / 2),
            ),
            // It is what puts the whole button on whole pixels.
            child: WholeWidth(
              key: nameKey,
              child: AnimatedDefaultTextStyle(
                duration: motion.hover,
                curve: motion.soft,
                style: theme.typography.small.copyWith(
                  color: ink ?? (isLit ? colors.fg : colors.fg2),
                ),
                child: Text(
                  name,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                ),
              ),
            ),
          ),
          ...after,
        ],
      ),
    );
  }
}
