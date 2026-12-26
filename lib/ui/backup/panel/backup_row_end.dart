import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/backup/panel/backup_row_focus.dart';
import 'package:terminasks/ui/backup/panel/panel_columns.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/shared/small_button/small_question.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What comes after the day and the time of a copy: what is said of it and
/// `restaurar`, or the question that `restaurar` opens in their place.
class BackupRowEnd extends StatelessWidget {
  /// Creates the end of the line of a copy.
  const BackupRowEnd({
    required this.text,
    required this.isFailure,
    required this.isComing,
    required this.restoreLabel,
    required this.focus,
    required this.isAsked,
    required this.onAsk,
    required this.onKeep,
    required this.onRestore,
    super.key,
  });

  /// Where the copy is, that it is coming or why it was not restored.
  final String text;

  /// Whether [text] is what went wrong.
  final bool isFailure;

  /// Whether the copy is coming from the bucket, when it has no button.
  final bool isComing;

  /// What the screen reader hears of `restaurar`, which tells the lines apart.
  final String restoreLabel;

  /// Where the focus of the line goes.
  final BackupRowFocus focus;

  /// Whether the question is open.
  final bool isAsked;

  /// Hears `restaurar`; null while it does not answer.
  final VoidCallback? onAsk;

  /// Hears `manter`.
  final VoidCallback onKeep;

  /// Hears `trocar`.
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    if (isAsked) {
      return Align(
        alignment: Alignment.topRight,
        child: SmallQuestion(
          key: const ValueKey('question'),
          text: 'trocar tudo? o de agora fica na lista',
          confirmLabel: 'trocar',
          keepLabel: 'manter',
          keepFocus: focus.keep,
          startRoom: 0,
          endRoom: 0,
          onConfirm: onRestore,
          onKeep: onKeep,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TallSmallText(
            child: Text(
              text,
              key: const ValueKey('where'),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: typography.small.copyWith(
                color: isFailure ? colors.red : colors.fg3,
              ),
            ),
          ),
        ),
        SizedBox(width: metrics.snap(panelColumnGap * metrics.bodyCharacter)),
        if (!isComing)
          SmallButton(
            key: const ValueKey('restore'),
            label: 'restaurar',
            semanticLabel: restoreLabel,
            focusNode: focus.restore,
            onPressed: onAsk,
          ),
      ],
    );
  }
}
