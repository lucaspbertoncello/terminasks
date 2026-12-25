import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The short name of a weekday in its tab or in the header of the agenda, with
/// the star of today after it.
class DayName extends StatelessWidget {
  /// Creates the [name], which is empty when the tab has only the star.
  const DayName({
    required this.name,
    required this.isStarred,
    required this.isOpen,
    required this.isLit,
    super.key,
  });

  /// The short name of the weekday.
  final String name;

  /// Whether it has the star of today.
  final bool isStarred;

  /// Whether it has the accent behind, as the open tab of the week.
  final bool isOpen;

  /// Whether it is written brighter, without the accent behind.
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :motion, :typography) = TerminalTheme.of(
      context,
    );
    final rest = isLit ? colors.fg : colors.fg2;
    return WholeWidth(
      // Only the name fades from one color to the other, as today.
      child: AnimatedDefaultTextStyle(
        duration: motion.dayHover,
        curve: motion.soft,
        style: typography.body.copyWith(color: isOpen ? colors.onAccent : rest),
        child: Text.rich(
          TextSpan(
            text: name,
            children: [
              if (isStarred)
                TextSpan(
                  text: '*',
                  style: TextStyle(
                    color: isOpen ? colors.onAccent : colors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          softWrap: false,
        ),
      ),
    );
  }
}
