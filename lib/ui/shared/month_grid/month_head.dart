import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/month_days.dart';
import 'package:terminasks/ui/shared/whole_center/whole_center.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What the screen reader says of the button of the month before.
const String previousMonthLabel = 'Mês anterior';

/// What the screen reader says of the button of the month after.
const String nextMonthLabel = 'Próximo mês';

/// The name of a month between the two buttons that change it, over the grid
/// of its days.
class MonthHead extends StatelessWidget {
  /// Creates the head of the month of [month].
  const MonthHead({
    required this.month,
    required this.previous,
    required this.next,
    super.key,
  });

  static const double _side = 28;

  // Between the head and what is under it.
  static const double _gap = 8;

  /// Any day of the month that is named.
  final Day month;

  /// The button of the month before, which gets a square of 28.
  final Widget previous;

  /// The button of the month after, of the same size.
  final Widget next;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final side = metrics.snap(_side);
    return Padding(
      padding: EdgeInsets.only(bottom: metrics.snap(_gap)),
      child: SizedBox(
        height: side,
        child: Row(
          children: [
            SizedBox.square(
              key: const ValueKey('previous'),
              dimension: side,
              child: previous,
            ),
            Expanded(
              child: WholeCenter(
                child: WholeWidth(
                  key: const ValueKey('title'),
                  child: Text(
                    monthTitle(month),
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
              child: next,
            ),
          ],
        ),
      ),
    );
  }
}
