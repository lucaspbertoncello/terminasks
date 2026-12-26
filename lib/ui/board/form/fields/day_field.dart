import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/board/form/fields/day_words.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';
import 'package:terminasks/ui/board/form/pickers/day_picker.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/tooltip/locked_tooltip.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

/// The day of the task, as a button that shows it and opens a calendar. The
/// arrows change the day from the button, which keeps the focus. Locked, as the
/// day of a fixed task is, it only shows the day.
class DayField extends StatefulWidget {
  /// Creates the field of [day].
  const DayField({
    required this.day,
    required this.today,
    required this.isOpen,
    required this.onShow,
    required this.onDay,
    required this.onSound,
    this.isLocked = false,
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

  /// Plays the day that is chosen, and the month that is turned.
  final SoundPlayer onSound;

  /// Whether the day does not change: it is out of Tab, and says why.
  final bool isLocked;

  @override
  State<DayField> createState() => _DayFieldState();
}

class _DayFieldState extends State<DayField> {
  static const double _calendarWidth = 320;

  // Below the field, for the calendar to open there.
  static const double _roomNeeded = 268;

  static const double _lockedOpacity = 0.7;

  late final FocusNode _focus = FocusNode()..addListener(_closeWithoutFocus);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DayField(:day, :today, :isOpen) = widget;
    final label = 'Dia: ${openDateLabel(day, isToday: false)}';
    final words = DayWords(day, isToday: day == today);
    if (widget.isLocked) {
      return LockedTooltip(
        why: 'tarefa fixa: o dia não muda',
        child: Opacity(
          opacity: _lockedOpacity,
          child: PickerButton(
            semanticLabel: label,
            isOpen: false,
            focusNode: _focus,
            onPressed: null,
            child: words,
          ),
        ),
      );
    }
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
        onSound: widget.onSound,
      ),
      child: HearKeys(
        onKey: _walk,
        child: PickerButton(
          semanticLabel: label,
          isOpen: isOpen,
          focusNode: _focus,
          onPressed: () => widget.onShow(isOpen: !isOpen),
          child: words,
        ),
      ),
    );
  }

  void _choose(Day day) {
    widget.onDay(day);
    widget.onSound(AppSound.tick);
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
    widget.onSound(AppSound.tick);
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
