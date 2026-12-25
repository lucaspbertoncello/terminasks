import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/board/hero/date_digits.dart';
import 'package:terminasks/ui/board/hero/date_text.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/shared/motion/sliding_fade.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The open day, large: its number in cells, and beside it the weekday, the
/// month and the clock. They come in when another day opens.
class DayDate extends StatelessWidget {
  /// Creates the date of [day].
  const DayDate({
    required this.day,
    required this.today,
    required this.clock,
    required this.onPressed,
    super.key,
  });

  /// How far its ground goes out of its letters.
  static const double padding = 4;

  /// The day that is shown.
  final Day day;

  /// The day of today, which is said when it is [day].
  final Day today;

  /// What goes under the month.
  final Widget clock;

  /// What a click, Enter or Space does; null draws the date without a button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isToday = day == today;
    final label = openDateLabel(day, isToday: isToday);
    Widget box({bool isHovered = false}) => _DateBox(
      day: day,
      isToday: isToday,
      clock: clock,
      isHovered: isHovered,
    );
    return KeyedSubtree(
      key: const ValueKey('date'),
      child: onPressed == null
          ? Semantics(
              container: true,
              label: label,
              child: ExcludeSemantics(child: box()),
            )
          : Pressable(
              onPressed: onPressed,
              semanticLabel: 'escolher data. $label',
              cornerRadius: TerminalCorners.panel,
              builder: (_, states) =>
                  box(isHovered: states.contains(WidgetState.hovered)),
            ),
    );
  }
}

/// What a [DayDate] draws, with the ground of the mouse behind it.
class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.day,
    required this.isToday,
    required this.clock,
    required this.isHovered,
  });

  // Between the digits and the text, in characters.
  static const double _textGap = 3;
  static const double _textTop = 2;

  // From how far to the left the text of a new day comes.
  static const double _textWayIn = 6;

  final Day day;
  final bool isToday;
  final Widget clock;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isHovered ? colors.bg1 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.panel),
      ),
      // The ground ends on a whole pixel, whatever the text takes.
      child: WholeWidth(
        child: Padding(
          padding: EdgeInsets.all(metrics.snap(DayDate.padding)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance(
                cue: day,
                duration: DateDigits.entranceOf(motion),
                builder: (way, _) => DateDigits(
                  day.dayOfMonth,
                  key: const ValueKey('digits'),
                  way: way,
                ),
              ),
              SizedBox(width: metrics.snap(_textGap * metrics.bodyCharacter)),
              Padding(
                padding: EdgeInsets.only(top: metrics.snap(_textTop)),
                child: Entrance(
                  cue: day,
                  delay: motion.dateTextInDelay,
                  duration: motion.dateTextIn,
                  curve: motion.glide,
                  builder: (way, _) => SlidingFade(
                    way: way,
                    from: const Offset(-_textWayIn, 0),
                    child: DateText(day: day, isToday: isToday, clock: clock),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
