import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';
import 'package:terminasks/ui/board/form/pickers/day_picker.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The day of the task, as a button that shows it and opens a calendar. The
/// arrows change the day from the button, which keeps the focus.
class DayField extends StatefulWidget {
  /// Creates the field of [day].
  const DayField({
    required this.day,
    required this.today,
    required this.isOpen,
    required this.onShow,
    required this.onDay,
    super.key,
  });

  /// The day of the form.
  final Day day;

  /// The day in which the app is, which the field marks.
  final Day today;

  /// Whether the calendar is open.
  final bool isOpen;

  /// Asks for the calendar to be open, or to close.
  final void Function({required bool isOpen}) onShow;

  /// Hears the day that is chosen.
  final ValueChanged<Day> onDay;

  @override
  State<DayField> createState() => _DayFieldState();
}

class _DayFieldState extends State<DayField> {
  static const double _calendarWidth = 320;

  // Below the field, for the calendar to open there.
  static const double _roomNeeded = 268;

  late final FocusNode _focus = FocusNode()..addListener(_closeWithoutFocus);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DayField(:day, :today, :isOpen) = widget;
    return Popover(
      isOpen: isOpen,
      onClose: (_) => widget.onShow(isOpen: false),
      minWidth: _calendarWidth,
      mayOpenUpwards: true,
      roomNeeded: _roomNeeded,
      // The calendar has its own, which takes a press as the rest of it.
      padding: EdgeInsets.zero,
      panelKey: const ValueKey('calendar'),
      builder: (_) => DayPicker(
        chosen: day,
        today: today,
        ownerFocus: _focus,
        onChoose: _choose,
      ),
      child: HearKeys(
        onKey: _walk,
        child: PickerButton(
          semanticLabel: 'Dia: ${openDateLabel(day, isToday: false)}',
          isOpen: isOpen,
          focusNode: _focus,
          onPressed: () => widget.onShow(isOpen: !isOpen),
          child: _DayWords(day, isToday: day == today),
        ),
      ),
    );
  }

  void _choose(Day day) {
    widget.onDay(day);
    widget.onShow(isOpen: false);
  }

  /// The arrows go one day or one week, with the calendar open or not.
  KeyEventResult _walk(KeyEvent event) {
    final days = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowUp => -DateTime.daysPerWeek,
      LogicalKeyboardKey.arrowDown => DateTime.daysPerWeek,
      _ => 0,
    };
    if (days == 0 || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    widget.onDay(widget.day.addDays(days));
    return KeyEventResult.handled;
  }

  /// The calendar is of who has the focus: Tab closes it on the way out. While
  /// another window has the keyboard the root holds the focus, to give it back.
  void _closeWithoutFocus() {
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (!_focus.hasFocus && primaryFocus != rootScope) {
      widget.onShow(isOpen: false);
    }
  }
}

/// A day in words: its weekday, its date and whether it is today.
class _DayWords extends StatelessWidget {
  const _DayWords(this.day, {required this.isToday});

  static const double _gap = 8;

  final Day day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final gap = SizedBox(width: metrics.snap(_gap));
    return Row(
      children: [
        _Word(
          weekdayShort(day.weekday),
          ink: colors.fg3,
          key: const ValueKey('weekday'),
        ),
        gap,
        _Word('${dayMonthDigits(day)}/${day.year}', ink: colors.fg),
        if (isToday) ...[
          gap,
          _Word('hoje', ink: colors.green, key: const ValueKey('today')),
        ],
      ],
    );
  }
}

/// One word of the day, on whole pixels.
class _Word extends StatelessWidget {
  const _Word(this.text, {required this.ink, super.key});

  final String text;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final typography = TerminalTheme.of(context).typography;
    return WholeWidth(
      child: Text(
        text,
        softWrap: false,
        style: typography.body.copyWith(color: ink),
      ),
    );
  }
}
