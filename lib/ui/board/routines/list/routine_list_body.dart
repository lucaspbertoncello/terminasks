import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_focus.dart';
import 'package:terminasks/ui/board/routines/list/routine_row.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What is in the box of the list: a line for each routine, or that there is
/// none, and `+ nova tarefa fixa` below.
class RoutineListBody extends StatelessWidget {
  /// Creates the lines of [routines].
  const RoutineListBody({
    required this.routines,
    required this.categories,
    required this.today,
    required this.focus,
    required this.asked,
    required this.onEdit,
    required this.onAsk,
    required this.onStop,
    required this.onKeep,
    required this.onNew,
    super.key,
  });

  static const double _emptyAbove = 12;
  static const double _emptySide = 4;

  // Above the new task.
  static const double _footGap = 14;

  /// The routines, in the order of the list.
  final List<ListedRoutine> routines;

  /// The categories of their tags.
  final List<Category> categories;

  /// The day the list is of.
  final Day today;

  /// Where the focus of each thing goes.
  final RoutineListFocus focus;

  /// The routine whose question is open; null without one.
  final String? asked;

  /// Hears `editar` of a routine.
  final ValueChanged<String> onEdit;

  /// Hears `parar` of a routine.
  final ValueChanged<String> onAsk;

  /// Hears `parar` of a question.
  final ValueChanged<String> onStop;

  /// Hears `manter`.
  final ValueChanged<String> onKeep;

  /// Hears `+ nova tarefa fixa`.
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final byId = {for (final category in categories) category.id: category};
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (routines.isEmpty)
          Padding(
            key: const ValueKey('empty'),
            padding: EdgeInsets.symmetric(
              vertical: metrics.snap(_emptyAbove),
              horizontal: metrics.snap(_emptySide),
            ),
            child: Text(
              'nenhuma tarefa fixa ainda. crie uma pelo formulário, no campo '
              'repetir.',
              style: typography.body.copyWith(color: colors.fg3),
            ),
          ),
        for (final routine in routines)
          if (routine.part.routineId case final id)
            RoutineRow(
              key: ValueKey('routine:$id'),
              routine: routine,
              category: byId[routine.part.content.categoryId],
              today: today,
              focus: focus.of(id),
              isAsked: asked == id,
              isLast: routine == routines.last,
              onEdit: () => onEdit(id),
              onAsk: () => onAsk(id),
              onStop: () => onStop(id),
              onKeep: () => onKeep(id),
            ),
        SizedBox(height: metrics.snap(_footGap)),
        Align(
          alignment: Alignment.centerRight,
          child: TerminalButton(
            key: const ValueKey('new'),
            label: '+ nova tarefa fixa',
            kind: TerminalButtonKind.primary,
            focusNode: focus.newTask,
            onPressed: onNew,
          ),
        ),
      ],
    );
  }
}
