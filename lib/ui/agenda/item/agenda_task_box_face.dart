import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The border of the box of a task and what fills it when the task is done.
class AgendaTaskBoxFace extends StatelessWidget {
  /// Draws the box of an item of the color [ink].
  const AgendaTaskBoxFace({
    required this.ink,
    required this.isDone,
    required this.isOverdue,
    required this.isHovered,
    super.key,
  });

  /// The corner of the box, which the ring of the keyboard follows.
  static const double radius = 3.5;

  static const double _fillRadius = 1.5;
  static const double _border = 1.5;
  static const double _inset = 2;

  /// The color of the item.
  final Color ink;

  /// Whether the task is done.
  final bool isDone;

  /// Whether its deadline went by.
  final bool isOverdue;

  /// Whether the mouse is over the box.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:metrics, :motion) = theme;
    return AnimatedContainer(
      duration: motion.blockGround,
      curve: motion.soft,
      padding: EdgeInsets.all(metrics.snap(_inset)),
      decoration: BoxDecoration(
        border: Border.all(
          color: _borderColor(theme),
          width: metrics.stroke(_border),
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: AnimatedScale(
        scale: isDone ? 1 : 0,
        duration: motion.boxFill,
        curve: motion.back,
        child: DecoratedBox(
          key: const ValueKey('fill'),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(_fillRadius),
          ),
        ),
      ),
    );
  }

  Color _borderColor(TerminalThemeData theme) {
    final TerminalThemeData(:colors, :tints) = theme;
    if (isDone) {
      return tints.agenda.boxBorder(ink, isDone: true);
    }
    if (isOverdue) {
      return colors.red;
    }
    return isHovered ? ink : tints.agenda.boxBorder(ink, isDone: false);
  }
}
