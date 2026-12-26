import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/month_grid/month_grid.dart';
import 'package:terminasks/ui/shared/month_grid/month_head.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The calendar of the form, a month at a time. It opens on the month of the
/// chosen day and follows that day.
///
/// The keyboard does not come in: the focus stays with its owner, also after a
/// press here.
class DayPicker extends StatefulWidget {
  /// Creates the calendar with [chosen] lit.
  const DayPicker({
    required this.chosen,
    required this.today,
    required this.ownerFocus,
    required this.onChoose,
    required this.onSound,
    super.key,
  });

  /// The day of the form.
  final Day chosen;

  /// The day in which the app is.
  final Day today;

  /// The focus of what the calendar hangs from.
  final FocusNode ownerFocus;

  /// Hears the day that is pressed.
  final ValueChanged<Day> onChoose;

  /// Plays the month that is turned by a button. The one that comes with the day
  /// is not: the day was heard.
  final SoundPlayer onSound;

  @override
  State<DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<DayPicker> {
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(12, 10, 12, 12);

  late Day _month = widget.chosen.monthStart;

  @override
  void didUpdateWidget(DayPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chosen != oldWidget.chosen) {
      _month = widget.chosen.monthStart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = TerminalTheme.of(context).metrics.snap;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _keepFocus(),
      child: ExcludeFocus(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            snap(_padding.left),
            snap(_padding.top),
            snap(_padding.right),
            snap(_padding.bottom),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonthHead(
                month: _month,
                previous: ArrowButton(
                  '«',
                  semanticLabel: previousMonthLabel,
                  onPressed: () => _show(_month.addDays(-1)),
                ),
                next: ArrowButton(
                  '»',
                  semanticLabel: nextMonthLabel,
                  onPressed: () => _show(_month.monthEnd.addDays(1)),
                ),
              ),
              MonthGrid(
                month: _month,
                chosen: widget.chosen,
                today: widget.today,
                labelOf: dayAndMonth,
                onChoose: widget.onChoose,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _show(Day day) {
    widget.onSound(AppSound.navigate);
    setState(() => _month = day.monthStart);
  }

  /// The owner lets its focus go in this same event, because the press is
  /// outside of it, and takes it back before anybody hears.
  void _keepFocus() => scheduleMicrotask(widget.ownerFocus.requestFocus);
}
