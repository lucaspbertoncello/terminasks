import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/calendar/month_days.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/month_grid/month_grid.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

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

  @override
  State<DayPicker> createState() => _DayPickerState();
}

class _DayPickerState extends State<DayPicker> {
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(12, 10, 12, 12);
  static const double _headGap = 8;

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
              _Head(
                title: monthTitle(_month),
                onPrevious: () => _show(_month.addDays(-1)),
                onNext: () => _show(_month.monthEnd.addDays(1)),
              ),
              SizedBox(height: snap(_headGap)),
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

  void _show(Day day) => setState(() => _month = day.monthStart);

  /// The owner lets its focus go in this same event, because the press is
  /// outside of it, and takes it back before anybody hears.
  void _keepFocus() => scheduleMicrotask(widget.ownerFocus.requestFocus);
}

/// The name of the month between the arrows that change it.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    required this.onPrevious,
    required this.onNext,
  });

  static const double _side = 28;

  final String title;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final side = metrics.snap(_side);
    return SizedBox(
      height: side,
      child: Row(
        children: [
          SizedBox.square(
            key: const ValueKey('previous'),
            dimension: side,
            child: ArrowButton(
              '«',
              semanticLabel: 'Mês anterior',
              onPressed: onPrevious,
            ),
          ),
          Expanded(
            child: WholeCenter(
              child: WholeWidth(
                key: const ValueKey('title'),
                child: Text(
                  title,
                  softWrap: false,
                  style: typography.body.copyWith(
                    color: colors.fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          SizedBox.square(
            key: const ValueKey('next'),
            dimension: side,
            child: ArrowButton(
              '»',
              semanticLabel: 'Próximo mês',
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}
