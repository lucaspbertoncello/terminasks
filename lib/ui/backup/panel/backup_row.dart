import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_day_text.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/panel/backup_row_end.dart';
import 'package:terminasks/ui/backup/panel/backup_row_focus.dart';
import 'package:terminasks/ui/backup/panel/panel_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line of one copy: its day, its time, where it is and `restaurar`, or the
/// question that `restaurar` opens.
class BackupRow extends StatelessWidget {
  /// Creates the line of [line].
  const BackupRow({
    required this.index,
    required this.line,
    required this.today,
    required this.focus,
    required this.fetching,
    required this.problem,
    required this.isAsked,
    required this.isLast,
    required this.onAsk,
    required this.onKeep,
    required this.onRestore,
    super.key,
  });

  static const double _least = 42;

  // Around what is 24 high, with the line below: nothing is left to halve.
  static const double _above = 9;
  static const double _below = 8;

  /// Its place in the list.
  final int index;

  /// The copy and where it is.
  final ListedBackup line;

  /// The day of today.
  final Day today;

  /// Where the focus of the line goes.
  final BackupRowFocus focus;

  /// The copy that is coming from the bucket; null when none is.
  final BackupCopy? fetching;

  /// Why this copy was not restored; null when nothing stopped it.
  final String? problem;

  /// Whether the question of whether to restore it is open.
  final bool isAsked;

  /// Whether no line comes after it.
  final bool isLast;

  /// Hears `restaurar`.
  final VoidCallback onAsk;

  /// Hears `manter`.
  final VoidCallback onKeep;

  /// Hears `trocar`.
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final gap = metrics.snap(panelColumnGap * metrics.bodyCharacter);
    final day = backupDayText(line.copy.day, today: today);
    final time = line.copy.time.code;
    final isComing = fetching == line.copy;
    return Focus(
      focusNode: focus.line,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: Semantics(
        container: true,
        child: Container(
          key: ValueKey('copy:$index'),
          constraints: BoxConstraints(minHeight: metrics.snap(_least)),
          padding: EdgeInsets.only(
            top: metrics.snap(_above),
            bottom: metrics.snap(_below),
          ),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(
                      color: colors.line,
                      width: metrics.hairline,
                    ),
                  ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _When(day: day, time: time),
              SizedBox(width: gap),
              Expanded(
                child: BackupRowEnd(
                  text: isComing ? 'buscando a cópia…' : problem ?? line.where,
                  isFailure: problem != null && !isComing,
                  isComing: isComing,
                  restoreLabel: 'restaurar a cópia de $day, $time',
                  focus: focus,
                  isAsked: isAsked,
                  // While one comes, no other is asked for.
                  onAsk: fetching == null ? onAsk : null,
                  onKeep: onKeep,
                  onRestore: onRestore,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The day and the time of a copy, each in its column.
class _When extends StatelessWidget {
  const _When({required this.day, required this.time});

  // In characters.
  static const int _dayColumn = 14;
  static const int _timeColumn = 5;

  final String day;
  final String time;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final character = metrics.bodyCharacter;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: metrics.snap(_dayColumn * character),
          child: Text(
            day,
            key: const ValueKey('day'),
            softWrap: false,
            style: typography.body.copyWith(
              color: colors.fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: metrics.snap(panelColumnGap * character)),
        SizedBox(
          width: metrics.snap(_timeColumn * character),
          child: Text(
            time,
            key: const ValueKey('time'),
            softWrap: false,
            style: typography.body.copyWith(color: colors.fg2),
          ),
        ),
      ],
    );
  }
}
