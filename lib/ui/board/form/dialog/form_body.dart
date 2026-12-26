import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/dialog/category_column.dart';
import 'package:terminasks/ui/board/form/dialog/failure_line.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/dialog/submit_on_enter.dart';
import 'package:terminasks/ui/board/form/dialog/when_fields.dart';
import 'package:terminasks/ui/board/form/dialog/word_fields.dart';
import 'package:terminasks/ui/board/form/fields/note_field_row.dart';
import 'package:terminasks/ui/board/form/fields/priority_choice.dart';
import 'package:terminasks/ui/board/form/fields/repeat_field.dart';
import 'package:terminasks/ui/board/form/pickers/form_picker.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The fields of the form, one under the other.
class FormBody extends StatelessWidget {
  /// Creates the fields of [form].
  const FormBody({
    required this.form,
    required this.changes,
    required this.categories,
    required this.book,
    required this.today,
    required this.titleFocus,
    required this.picker,
    required this.onShow,
    required this.onSubmit,
    required this.onSound,
    required this.onOpenNote,
    super.key,
  });

  static const double _gap = 16;

  // Between the description and the line of the note.
  static const double _noteGap = 9;

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// Every category.
  final List<Category> categories;

  /// The folders and the notes, as far as they were read.
  final AsyncValue<NoteBook> book;

  /// The day in which the app is.
  final Day today;

  /// The focus of the title.
  final FocusNode titleFocus;

  /// What is open over the form; null when nothing is.
  final FormPicker? picker;

  /// Asks for a picker to be open, or to close.
  final ShowFormPicker onShow;

  /// What Enter does in the fields that save.
  final VoidCallback onSubmit;

  /// Plays what only the day and the hours know of.
  final SoundPlayer onSound;

  /// What `abrir a nota` does.
  final VoidCallback onOpenNote;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(height: metrics.snap(_gap));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WordFields(
          form: form,
          changes: changes,
          titleFocus: titleFocus,
          onSubmit: onSubmit,
        ),
        SizedBox(height: metrics.snap(_noteGap)),
        NoteFieldRow(
          note: form.note,
          book: book,
          isOpen: picker == FormPicker.note,
          onShow: ({required isOpen}) =>
              onShow(FormPicker.note, isOpen: isOpen),
          onChoose: changes.chooseNote,
          onCreate: changes.createNote,
          onOpenNote: onOpenNote,
        ),
        gap,
        WhenFields(
          form: form,
          changes: changes,
          today: today,
          picker: picker,
          onShow: onShow,
          onSubmit: onSubmit,
          onSound: onSound,
        ),
        gap,
        RepeatField(
          repetition: form.repetition,
          onChoose: changes.chooseRepetition,
          onToggle: changes.toggleWeekday,
        ),
        gap,
        _PriorityField(
          value: form.priority,
          onChanged: changes.setPriority,
          onSubmit: onSubmit,
        ),
        gap,
        CategoryColumn(
          // The one that the form keeps may be read by now.
          category:
              form.category ??
              categories
                  .where((category) => category.id == form.categoryId)
                  .firstOrNull,
          categories: categories,
          changes: changes,
          isOpen: picker == FormPicker.category,
          onShow: onShow,
        ),
        if (form.failure case final failure?) ...[gap, FailureLine(failure)],
      ],
    );
  }
}

/// The priority under its name.
class _PriorityField extends StatelessWidget {
  const _PriorityField({
    required this.value,
    required this.onChanged,
    required this.onSubmit,
  });

  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      'prioridade:',
      labelKey: const ValueKey('label:6'),
      alignment: CrossAxisAlignment.start,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Prioridade',
        child: SubmitOnEnter(
          onSubmit: onSubmit,
          child: PriorityChoice(value: value, onChanged: onChanged),
        ),
      ),
    );
  }
}
