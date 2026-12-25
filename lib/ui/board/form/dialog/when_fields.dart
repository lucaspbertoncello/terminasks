import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/form/dialog/form_columns.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/dialog/submit_on_enter.dart';
import 'package:terminasks/ui/board/form/fields/day_field.dart';
import 'package:terminasks/ui/board/form/fields/hour_field.dart';
import 'package:terminasks/ui/board/form/fields/preset_row.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// When the task is: the day, the start and the end in a line, and the
/// ready-made hours under it.
class WhenFields extends StatelessWidget {
  /// Creates the fields of [form].
  const WhenFields({
    required this.form,
    required this.changes,
    required this.today,
    required this.onOpenDay,
    required this.onSubmit,
    super.key,
  });

  // Today's app has the names of the hours one pixel higher.
  static const double _hourLabel = 25;

  static const double _gap = 12;

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// The day in which the app is.
  final Day today;

  /// What pressing the day does.
  final VoidCallback onOpenDay;

  /// What Enter does in the hours.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final gap = TerminalTheme.of(context).metrics.snap(_gap);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormColumns(
          children: [
            FormLabel(
              'dia:',
              labelKey: const ValueKey('label:2'),
              child: DayField(
                key: const ValueKey('dayField'),
                day: form.day,
                today: today,
                onPressed: onOpenDay,
              ),
            ),
            FormLabel(
              'início:',
              labelKey: const ValueKey('label:3'),
              height: _hourLabel,
              child: SubmitOnEnter(
                onSubmit: onSubmit,
                child: HourField(
                  key: const ValueKey('startField'),
                  time: form.start,
                  semanticLabel: 'Início',
                  onFocus: changes.holdBlock,
                  onTime: changes.setStart,
                ),
              ),
            ),
            FormLabel(
              'fim:',
              labelKey: const ValueKey('label:4'),
              height: _hourLabel,
              child: SubmitOnEnter(
                onSubmit: onSubmit,
                child: HourField(
                  key: const ValueKey('endField'),
                  time: form.end,
                  semanticLabel: 'Fim',
                  onTime: changes.setEnd,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        PresetRow(chosen: form.preset, onChoose: changes.choosePreset),
      ],
    );
  }
}
