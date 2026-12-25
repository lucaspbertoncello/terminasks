import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/agenda/agenda_restore_button.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The bar at the top of the agenda: the week, how the size is changed and the
/// button that restores it.
class AgendaTools extends StatelessWidget {
  /// Creates the bar of the week called [weekText].
  const AgendaTools({
    required this.weekText,
    required this.hasFailed,
    required this.onRestore,
    super.key,
  });

  /// The height of the bar, with its line.
  static const double height = 40;

  static const double _side = 8;

  // Between the hint and the button.
  static const double _gap = 20;

  static const String _sizeHint =
      'arraste as bordas dos dias e a coluna das horas para redimensionar';

  /// The week on the screen, as `21 dez a 27 dez`.
  final String weekText;

  /// Whether the reading of the tasks failed: the bar says so.
  final bool hasFailed;

  /// What restores the standard size; null while the size is that one.
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final rowHeight = metrics.snap(AgendaRestoreButton.height);
    final room = metrics.snap(height) - metrics.hairline - rowHeight;
    final side = metrics.snap(_side);
    return Container(
      height: metrics.snap(height),
      padding: EdgeInsets.fromLTRB(side, metrics.snap(room / 2), side, 0),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: SizedBox(
        height: rowHeight,
        child: Row(
          children: [
            _Text(weekText, color: colors.fg2, key: const ValueKey('weekText')),
            const Spacer(),
            if (hasFailed)
              _Text(
                readFailureText,
                color: colors.red,
                key: const ValueKey('failure'),
              )
            else
              _Text(
                _sizeHint,
                color: colors.fg3,
                key: const ValueKey('sizeHint'),
              ),
            SizedBox(width: metrics.snap(_gap)),
            AgendaRestoreButton(onPressed: onRestore),
          ],
        ),
      ),
    );
  }
}

// A text of the bar, in one line.
class _Text extends StatelessWidget {
  const _Text(this.text, {required this.color, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final typography = TerminalTheme.of(context).typography;
    return WholeWidth(
      child: Text(
        text,
        softWrap: false,
        style: typography.small.copyWith(color: color),
      ),
    );
  }
}
