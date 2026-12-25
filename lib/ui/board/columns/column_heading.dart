import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/column_count_label.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The name of a column and how many tasks it has, which cut the border that
/// passes behind them.
class ColumnHeading extends StatelessWidget {
  /// Creates the heading of the column of [status] with [count] tasks.
  const ColumnHeading({required this.status, required this.count, super.key});

  /// Which column it is.
  final TaskStatus status;

  /// How many tasks it has.
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(
          container: true,
          header: true,
          label: status.label,
          excludeSemantics: true,
          child: _Name(status),
        ),
        Semantics(
          container: true,
          label: columnCountLabel(count),
          excludeSemantics: true,
          child: _Count(count, isLate: status == TaskStatus.late),
        ),
      ],
    );
  }
}

/// The name of the column, after a dash that goes on from the border.
class _Name extends StatelessWidget {
  const _Name(this.status);

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return _OnGround(
      key: const ValueKey('title'),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '─ ',
              style: TextStyle(
                color: colors.line2,
                fontWeight: FontWeight.w400,
              ),
            ),
            TextSpan(text: status.label),
          ],
        ),
        softWrap: false,
        style: typography.body.copyWith(
          color: colors.fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// How many tasks the column has, in the middle of the line of its name.
class _Count extends StatelessWidget {
  const _Count(this.count, {required this.isLate});

  static const double _top =
      (TerminalTypography.bodyLine - TerminalTypography.smallLine) / 2;

  final int count;
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return _OnGround(
      key: const ValueKey('count'),
      child: Padding(
        padding: EdgeInsets.only(top: metrics.snap(_top)),
        child: Text(
          '$count',
          softWrap: false,
          style: typography.small.copyWith(
            color: isLate ? colors.red : colors.fg3,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// A line of text over the ground of the app, which hides what is behind it.
class _OnGround extends StatelessWidget {
  const _OnGround({required this.child, super.key});

  static const double _side = 8;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return AnimatedContainer(
      // Together with the ground of the app.
      duration: motion.toneGround,
      curve: motion.soft,
      color: colors.bg,
      height: metrics.snap(TerminalTypography.bodyLine),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      child: WholeWidth(child: child),
    );
  }
}
