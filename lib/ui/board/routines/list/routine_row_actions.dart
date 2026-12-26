import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/routines/list/routine_row_focus.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/shared/small_button/small_question.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is done to the routine of a line: `editar` and `parar`, or the question
/// that `parar` opens in their place.
class RoutineRowActions extends StatelessWidget {
  /// Creates what is at the end of the line of the routine [title].
  const RoutineRowActions({
    required this.title,
    required this.focus,
    required this.isAsked,
    required this.onEdit,
    required this.onAsk,
    required this.onStop,
    required this.onKeep,
    super.key,
  });

  static const double _gap = 6;

  /// The title of the routine, for the screen reader to tell the lines apart.
  final String title;

  /// Where the focus of the line goes.
  final RoutineRowFocus focus;

  /// Whether the question is open.
  final bool isAsked;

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
    if (isAsked) {
      return SmallQuestion(
        key: const ValueKey('question'),
        text: 'parar de repetir?',
        confirmLabel: 'parar',
        keepLabel: 'manter',
        keepFocus: focus.keep,
        onConfirm: onStop,
        onKeep: onKeep,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TerminalTheme.of(context).metrics.snap(_gap),
      children: [
        SmallButton(
          key: const ValueKey('edit'),
          label: 'editar',
          semanticLabel: 'Editar $title',
          onPressed: onEdit,
        ),
        SmallButton(
          key: const ValueKey('stop'),
          label: 'parar',
          semanticLabel: 'Parar $title',
          kind: SmallButtonKind.delete,
          focusNode: focus.stop,
          onPressed: onAsk,
        ),
      ],
    );
  }
}
