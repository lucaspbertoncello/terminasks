import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/task_card_colors.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// When a task is due and how far that is, as `15:00–16:00 em 24 min`.
///
/// It never breaks: in a room that is too short, it goes on past the end of it,
/// and over the border of the card. Only the card of an extreme cuts it.
class DueLine extends StatelessWidget {
  /// Creates the line of [task] at [now].
  const DueLine({required this.task, required this.now, super.key});

  /// The task with the deadline.
  final Task task;

  /// The moment from which the distance is counted.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final kind = dueKind(task, now: now);
    final cardColors = TaskCardColors(colors, kind);
    return OverflowBox(
      alignment: Alignment.topLeft,
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: WholeWidth(
        key: const ValueKey('due'),
        child: Text.rich(
          TextSpan(
            children: [
              for (final part in dueTexts(task, now: now))
                TextSpan(
                  text: part.text,
                  style: TextStyle(
                    color: cardColors.due(part.kind),
                    fontWeight: _isStrong(part.kind, kind)
                        ? FontWeight.w600
                        : null,
                  ),
                ),
            ],
          ),
          // Without this, a card would be measured with the line broken in two.
          softWrap: false,
          style: typography.small,
        ),
      ),
    );
  }

  bool _isStrong(DueTextKind part, DueKind kind) {
    return switch (part) {
      DueTextKind.countdown || DueTextKind.overtime => true,
      DueTextKind.relative => kind == DueKind.late,
      DueTextKind.plain => false,
    };
  }
}
