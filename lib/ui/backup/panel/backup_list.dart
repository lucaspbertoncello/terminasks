import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/panel/backup_row.dart';
import 'package:terminasks/ui/backup/panel/backups_focus.dart';
import 'package:terminasks/ui/backup/panel/panel_bucket.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The list of the copies: a line for each, or when the first one comes.
class BackupList extends StatelessWidget {
  /// Creates the lines of [copies].
  const BackupList({
    required this.copies,
    required this.state,
    required this.today,
    required this.focus,
    required this.asked,
    required this.onAsk,
    required this.onKeep,
    required this.onRestore,
    super.key,
  });

  static const double _emptyAbove = 12;

  /// The lines, the newest first.
  final List<ListedBackup> copies;

  /// What is known about the copies.
  final BackupsState state;

  /// The day of today.
  final Day today;

  /// Where the focus of each thing goes.
  final BackupsFocus focus;

  /// The file name of the copy whose question is open; null without one.
  final String? asked;

  /// Hears `restaurar` of the copy with this file name.
  final ValueChanged<String> onAsk;

  /// Hears `manter` of the copy with this file name.
  final ValueChanged<String> onKeep;

  /// Hears `trocar`.
  final ValueChanged<BackupCopy> onRestore;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final problem = state.copyProblem;
    return Container(
      key: const ValueKey('list'),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A folder that could not be read may not be empty, and neither may
          // a bucket that did not say what it has.
          if (copies.isEmpty &&
              !state.isFolderUnreadable &&
              copiesInBucket(state.bucket) != null)
            Padding(
              key: const ValueKey('empty'),
              padding: EdgeInsets.only(top: metrics.snap(_emptyAbove)),
              child: Text(
                'nenhuma cópia ainda. a próxima sai quando o app abrir de '
                'novo.',
                style: typography.body.copyWith(color: colors.fg3),
              ),
            ),
          for (final (index, line) in copies.indexed)
            if (line.copy.fileName case final id)
              BackupRow(
                key: ValueKey(line.copy),
                index: index,
                line: line,
                today: today,
                focus: focus.of(id),
                isComing: state.fetching == line.copy,
                problem: problem?.copy == line.copy ? problem?.text : null,
                isAsked: asked == id,
                isLast: index == copies.length - 1,
                // While one takes the place of the data, no other is asked for.
                // It would also take away a key that is being checked.
                onAsk: state.isRestoring || state.isChecking
                    ? null
                    : () => onAsk(id),
                onKeep: () => onKeep(id),
                onRestore: () => onRestore(line.copy),
              ),
        ],
      ),
    );
  }
}
