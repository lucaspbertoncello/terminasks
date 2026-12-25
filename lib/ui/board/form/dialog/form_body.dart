import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/dialog/failure_line.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/dialog/submit_on_enter.dart';
import 'package:terminasks/ui/board/form/dialog/when_fields.dart';
import 'package:terminasks/ui/board/form/fields/category_field.dart';
import 'package:terminasks/ui/board/form/fields/description_field.dart';
import 'package:terminasks/ui/board/form/fields/priority_choice.dart';
import 'package:terminasks/ui/board/form/fields/title_field.dart';
import 'package:terminasks/ui/board/form/pickers/form_picker.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The fields of the form, one under the other.
class FormBody extends StatelessWidget {
  /// Creates the fields of [form].
  const FormBody({
    required this.form,
    required this.changes,
    required this.categories,
    required this.today,
    required this.titleFocus,
    required this.picker,
    required this.onShow,
    required this.onSubmit,
    super.key,
  });

  static const double _gap = 16;

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// Every category.
  final List<Category> categories;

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

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: TerminalTheme.of(context).metrics.snap(_gap));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormLabel(
          'título:',
          labelKey: const ValueKey('label:0'),
          child: SubmitOnEnter(
            onSubmit: onSubmit,
            child: TitleField(
              title: form.title,
              focusNode: titleFocus,
              isMissing: form.isTitleMissing,
              onChanged: changes.setTitle,
            ),
          ),
        ),
        gap,
        FormLabel(
          'descrição:',
          labelKey: const ValueKey('label:1'),
          child: DescriptionField(
            key: const ValueKey('descriptionField'),
            description: form.description,
            onChanged: changes.setDescription,
          ),
        ),
        gap,
        WhenFields(
          form: form,
          changes: changes,
          today: today,
          picker: picker,
          onShow: onShow,
          onSubmit: onSubmit,
        ),
        gap,
        _PriorityField(
          value: form.priority,
          onChanged: changes.setPriority,
          onSubmit: onSubmit,
        ),
        gap,
        _CategoryColumn(
          category: form.category,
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

/// The category under its name.
class _CategoryColumn extends StatelessWidget {
  const _CategoryColumn({
    required this.category,
    required this.categories,
    required this.changes,
    required this.isOpen,
    required this.onShow,
  });

  final Category? category;
  final List<Category> categories;
  final TaskFormChanges changes;
  final bool isOpen;
  final ShowFormPicker onShow;

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      'categoria:',
      labelKey: const ValueKey('label:7'),
      child: CategoryField(
        key: const ValueKey('categoryField'),
        category: category,
        categories: categories,
        isOpen: isOpen,
        onShow: ({required isOpen}) =>
            onShow(FormPicker.category, isOpen: isOpen),
        onCategory: changes.setCategory,
        onCreate: changes.createCategory,
      ),
    );
  }
}
