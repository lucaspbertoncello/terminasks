import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The seven days of the week, from Monday, each marked or not.
class WeekdayRow extends StatelessWidget {
  /// Creates the row, with the days of [chosen] marked.
  const WeekdayRow({required this.chosen, required this.onToggle, super.key});

  static const double _gap = 6;

  /// The marked days.
  final Weekdays chosen;

  /// Hears the day that was pressed, from 1, Monday, to 7.
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final gap = TerminalTheme.of(context).metrics.snap(_gap);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Dias da semana',
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var day = DateTime.monday; day <= DateTime.sunday; day++)
            _Weekday(
              day,
              key: ValueKey('weekday:$day'),
              isMarked: chosen.contains(day),
              onPressed: () => onToggle(day),
            ),
        ],
      ),
    );
  }
}

/// One day, which says its full name when the mouse stops on it.
class _Weekday extends StatelessWidget {
  const _Weekday(
    this.day, {
    required this.isMarked,
    required this.onPressed,
    super.key,
  });

  final int day;
  final bool isMarked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final name = weekdayLong(day);
    return TerminalTooltip(
      text: name,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: name,
        isToggled: isMarked,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) => _Face(
          weekdayShort(day).substring(0, 1),
          isMarked: isMarked,
          isHovered: states.contains(WidgetState.hovered),
        ),
      ),
    );
  }
}

/// The square of a day, with its first letter.
class _Face extends StatelessWidget {
  const _Face(this.letter, {required this.isMarked, required this.isHovered});

  static const double _side = 32;

  final String letter;
  final bool isMarked;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    // The marked one looks the same under the mouse.
    final (ground, border, ink) = isMarked
        ? (colors.accent, colors.accent, colors.onAccent)
        : isHovered
        ? (colors.bg3, colors.fg3, colors.fg)
        : (null, colors.line2, colors.fg2);
    final side = metrics.snap(_side);
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: ground,
        border: Border.all(color: border, width: metrics.hairline),
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: motion.hover,
        curve: motion.soft,
        style: typography.small.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
        child: WholeCenter(child: Text(letter)),
      ),
    );
  }
}
