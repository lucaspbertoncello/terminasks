import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/routines/list/routine_when.dart';
import 'package:terminasks/ui/board/routines/list/routine_row_actions.dart';
import 'package:terminasks/ui/board/routines/list/routine_row_focus.dart';
import 'package:terminasks/ui/shared/tag/category_tag.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line of one routine: its title and when it happens, its category, and
/// `editar` and `parar`, or the question that `parar` opens.
class RoutineRow extends StatelessWidget {
  /// Creates the line of [routine].
  const RoutineRow({
    required this.routine,
    required this.category,
    required this.today,
    required this.focus,
    required this.isAsked,
    required this.isLast,
    required this.onEdit,
    required this.onAsk,
    required this.onStop,
    required this.onKeep,
    super.key,
  });

  static const double _least = 54;
  static const double _above = 8;
  static const double _side = 4;
  static const double _gap = 16;

  /// The routine.
  final ListedRoutine routine;

  /// Its category; null without one.
  final Category? category;

  /// The day the list is of.
  final Day today;

  /// Where the focus of the line goes.
  final RoutineRowFocus focus;

  /// Whether the question of whether to stop it is open.
  final bool isAsked;

  /// Whether no line comes after it.
  final bool isLast;

  /// Hears `editar`.
  final VoidCallback onEdit;

  /// Hears `parar`.
  final VoidCallback onAsk;

  /// Hears `parar` of the question.
  final VoidCallback onStop;

  /// Hears `manter`.
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final gap = SizedBox(width: metrics.snap(_gap));
    final category = this.category;
    return Focus(
      focusNode: focus.line,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: Container(
        constraints: BoxConstraints(minHeight: metrics.snap(_least)),
        // The container adds the border to this.
        padding: EdgeInsets.symmetric(
          vertical: metrics.snap(_above),
          horizontal: metrics.snap(_side),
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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Texts(routine, today: today)),
              gap,
              WholeMiddle(
                child: category == null
                    ? const SizedBox.shrink()
                    : CategoryTag(
                        category,
                        key: const ValueKey('category'),
                        style: TerminalTheme.of(context).typography.spacedSmall,
                      ),
              ),
              gap,
              WholeMiddle(
                child: RoutineRowActions(
                  title: routine.part.content.title,
                  focus: focus,
                  isAsked: isAsked,
                  onEdit: onEdit,
                  onAsk: onAsk,
                  onStop: onStop,
                  onKeep: onKeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title, on one line, and below it when the routine happens.
class _Texts extends StatelessWidget {
  const _Texts(this.routine, {required this.today});

  static const double _underTitle = 2;

  final ListedRoutine routine;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final title = routine.part.content.title;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.snap(_underTitle),
      children: [
        Semantics(
          key: const ValueKey('title'),
          container: true,
          label: title,
          child: TitleText(
            title,
            style: typography.body.copyWith(
              color: colors.fg,
              fontWeight: FontWeight.w600,
            ),
            fillsLine: true,
          ),
        ),
        Semantics(
          container: true,
          child: Text(
            routineWhen(routine, today: today),
            key: const ValueKey('when'),
            style: typography.spacedSmall.copyWith(color: colors.fg3),
          ),
        ),
      ],
    );
  }
}
