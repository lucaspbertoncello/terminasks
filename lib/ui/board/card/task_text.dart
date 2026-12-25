import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/skipped_fade.dart';
import 'package:terminasks/ui/board/card/task_card_colors.dart';
import 'package:terminasks/ui/shared/single_spaces/single_spaces.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The title of a task, in as many lines as it needs, and its description, when
/// there is one, on a single line. The screen reader does not hear them.
class TaskText extends StatelessWidget {
  /// Creates the text of [task] as it stands at [now].
  const TaskText({required this.task, required this.now, super.key});

  static const double _descriptionTop = 4;

  /// The task that is written.
  final Task task;

  /// The moment that tells how it stands.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :typography) =
        TerminalTheme.of(context);
    final kind = dueKind(task, now: now);
    final isSkipped = kind == DueKind.skipped;
    final cardColors = TaskCardColors(colors, kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TitleText(
          task.title,
          key: const ValueKey('title'),
          style: typography.title.copyWith(
            color: cardColors.title,
            fontWeight: isSkipped ? FontWeight.w500 : null,
            decoration: kind == DueKind.done
                ? TextDecoration.lineThrough
                : null,
            decorationColor: tints.struckLine,
          ),
        ),
        if (task.description.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_descriptionTop)),
            child: SkippedFade(
              isSkipped: isSkipped,
              child: _Description(
                task.description,
                color: cardColors.description,
              ),
            ),
          ),
      ],
    );
  }
}

/// A description, after the mark of a comment.
class _Description extends StatelessWidget {
  const _Description(this.text, {required this.color});

  static const String _mark = '// ';

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: _mark,
              style: TextStyle(color: colors.fg3),
            ),
            TextSpan(text: withSingleSpaces(text)),
          ],
        ),
        key: const ValueKey('description'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: typography.small.copyWith(color: color),
      ),
    );
  }
}
