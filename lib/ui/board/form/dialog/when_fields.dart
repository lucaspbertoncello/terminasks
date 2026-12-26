import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/form/time_options.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/dialog/submit_on_enter.dart';
import 'package:terminasks/ui/board/form/fields/day_field.dart';
import 'package:terminasks/ui/board/form/fields/hour_field.dart';
import 'package:terminasks/ui/board/form/fields/preset_row.dart';
import 'package:terminasks/ui/board/form/pickers/form_picker.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// When the task is: the day, the start and the end in a line, and the
/// ready-made hours under it.
class WhenFields extends StatelessWidget {
  /// Creates the fields of [form].
  const WhenFields({
    required this.form,
    required this.changes,
    required this.today,
    required this.picker,
    required this.onShow,
    required this.onSubmit,
    required this.onSound,
    super.key,
  });

  // The day is wider than each hour.
  static const List<double> _shares = [1.35, 1, 1];

  // Between two columns, and from them to the ready-made hours.
  static const double _gap = 12;

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// The day in which the app is.
  final Day today;

  /// What is open over the form; null when nothing is.
  final FormPicker? picker;

  /// Asks for a picker to be open, or to close.
  final ShowFormPicker onShow;

  /// What Enter does in the hours.
  final VoidCallback onSubmit;

  /// Plays what only the fields know of.
  final SoundPlayer onSound;

  @override
  Widget build(BuildContext context) {
    final start = form.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WholeColumns(
          shares: _shares,
          gap: _gap,
          children: [
            _DayColumn(
              form: form,
              today: today,
              isOpen: picker == FormPicker.day,
              onShow: _showOf(FormPicker.day),
              onDay: changes.setDay,
              onSound: onSound,
            ),
            _HourColumn(
              'início:',
              labelKey: const ValueKey('label:3'),
              onSubmit: onSubmit,
              field: HourField(
                key: const ValueKey('startField'),
                time: start,
                semanticLabel: 'Início',
                options: startOptions,
                isOpen: picker == FormPicker.start,
                onShow: _showOf(FormPicker.start),
                onFocus: changes.holdBlock,
                onTime: changes.setStart,
                onSound: onSound,
              ),
            ),
            _HourColumn(
              'fim:',
              labelKey: const ValueKey('label:4'),
              onSubmit: onSubmit,
              field: HourField(
                key: const ValueKey('endField'),
                time: form.end,
                semanticLabel: 'Fim',
                options: () => endOptions(start: start),
                blockStart: start,
                isOpen: picker == FormPicker.end,
                onShow: _showOf(FormPicker.end),
                onTime: changes.setEnd,
                onSound: onSound,
              ),
            ),
          ],
        ),
        SizedBox(height: TerminalTheme.of(context).metrics.snap(_gap)),
        PresetRow(chosen: form.preset, onChoose: _choosePreset),
      ],
    );
  }

  void Function({required bool isOpen}) _showOf(FormPicker picker) {
    return ({required isOpen}) => onShow(picker, isOpen: isOpen);
  }

  /// A list that is open would hide the hours that change.
  void _choosePreset(DayPreset preset) {
    if (picker case final open?) {
      onShow(open, isOpen: false);
    }
    changes.choosePreset(preset);
  }
}

/// The day under its name.
class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.form,
    required this.today,
    required this.isOpen,
    required this.onShow,
    required this.onDay,
    required this.onSound,
  });

  final TaskFormState form;
  final Day today;
  final bool isOpen;
  final void Function({required bool isOpen}) onShow;
  final ValueChanged<Day> onDay;
  final SoundPlayer onSound;

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      'dia:',
      labelKey: const ValueKey('label:2'),
      child: DayField(
        key: const ValueKey('dayField'),
        day: form.day,
        today: today,
        isLocked: form.isRoutine,
        isOpen: isOpen,
        onShow: onShow,
        onDay: onDay,
        onSound: onSound,
      ),
    );
  }
}

/// An hour under its name, from which Enter saves.
class _HourColumn extends StatelessWidget {
  const _HourColumn(
    this.name, {
    required this.labelKey,
    required this.onSubmit,
    required this.field,
  });

  // Today's app has the names of the hours one pixel higher.
  static const double _label = 25;

  final String name;
  final Key labelKey;
  final VoidCallback onSubmit;
  final HourField field;

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      name,
      labelKey: labelKey,
      height: _label,
      child: SubmitOnEnter(onSubmit: onSubmit, child: field),
    );
  }
}
