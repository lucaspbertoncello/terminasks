import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/form/dialog/delete_zone.dart';
import 'package:terminasks/ui/board/form/dialog/foot_line.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/tooltip/locked_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The bottom of the form: the delete zone at the left and, at the right, the
/// button that gives up and the ones that save, which go to a line below when
/// they do not fit beside it.
///
/// While the question of a fixed task is open it takes the whole bottom.
class FormFoot extends StatefulWidget {
  /// Creates the bottom of [form].
  const FormFoot({
    required this.form,
    required this.today,
    required this.onClose,
    required this.onSave,
    required this.onSaveOnlyThisDay,
    required this.onDelete,
    required this.onStop,
    super.key,
  });

  /// What the fields show, which says what the task is.
  final TaskFormState form;

  /// The day in which the app is.
  final Day today;

  /// What `cancelar` does.
  final VoidCallback onClose;

  /// What the main button does.
  final VoidCallback onSave;

  /// What `só neste dia` does.
  final VoidCallback onSaveOnlyThisDay;

  /// Deletes the task, once the question was answered.
  final VoidCallback onDelete;

  /// Stops the routine, once the question was answered.
  final VoidCallback onStop;

  @override
  State<FormFoot> createState() => _FormFootState();
}

class _FormFootState extends State<FormFoot> {
  static const double _top = 12;
  static const double _bottom = 14;

  bool _isAsking = false;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final side = metrics.snap(2 * metrics.bodyCharacter);
    final form = widget.form;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        metrics.snap(_top),
        side,
        metrics.snap(_bottom),
      ),
      child: FootLine(
        start: form.task == null
            ? null
            : DeleteZone(
                // A whole routine has no day to delete.
                onDelete: form.isWholeRoutine ? null : widget.onDelete,
                onStop: form.isRoutine ? widget.onStop : null,
                onAsking: (isAsking) => setState(() => _isAsking = isAsking),
              ),
        end: _isAsking && form.isRoutine
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.snap(FootLine.gap),
                children: [
                  TerminalButton(
                    key: const ValueKey('cancel'),
                    label: 'cancelar',
                    onPressed: widget.onClose,
                  ),
                  if (form.isRoutine && !form.isWholeRoutine)
                    _OnlyThisDay(
                      isLocked: form.hasNewRepetition,
                      onPressed: widget.onSaveOnlyThisDay,
                    ),
                  TerminalButton(
                    key: const ValueKey('submit'),
                    label: _mainLabel(),
                    kind: TerminalButtonKind.primary,
                    onPressed: widget.onSave,
                  ),
                ],
              ),
      ),
    );
  }

  /// What the button that saves the task, or all the days of its routine, says.
  String _mainLabel() {
    final task = widget.form.task;
    if (task == null) {
      return 'criar tarefa';
    }
    if (!task.isRoutine) {
      return 'salvar';
    }
    if (widget.form.isWholeRoutine) {
      return 'salvar em todos';
    }
    return task.day.isBefore(widget.today)
        ? 'em todos, desde hoje'
        : 'em todos';
  }
}

/// Saves the day of a fixed task alone, which another repetition locks: it is
/// never of a single day.
class _OnlyThisDay extends StatelessWidget {
  const _OnlyThisDay({required this.isLocked, required this.onPressed});

  static const double _lockedOpacity = 0.42;

  final bool isLocked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final button = TerminalButton(
      key: const ValueKey('onlyThisDay'),
      label: 'só neste dia',
      onPressed: isLocked ? null : onPressed,
      disabledOpacity: _lockedOpacity,
      disabledCursor: SystemMouseCursors.forbidden,
    );
    if (!isLocked) {
      return button;
    }
    return LockedTooltip(
      why: 'mudar a repetição vale para todos os dias',
      child: button,
    );
  }
}
