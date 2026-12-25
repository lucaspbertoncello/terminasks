import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/dialog/form_label.dart';
import 'package:terminasks/ui/board/form/dialog/submit_on_enter.dart';
import 'package:terminasks/ui/board/form/fields/description_field.dart';
import 'package:terminasks/ui/board/form/fields/title_field.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is written of the task: its title and, under it, its description.
class WordFields extends StatelessWidget {
  /// Creates the fields of [form].
  const WordFields({
    required this.form,
    required this.changes,
    required this.titleFocus,
    required this.onSubmit,
    super.key,
  });

  static const double _gap = 16;

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// The focus of the title.
  final FocusNode titleFocus;

  /// What Enter does in the title.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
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
        SizedBox(height: TerminalTheme.of(context).metrics.snap(_gap)),
        FormLabel(
          'descrição:',
          labelKey: const ValueKey('label:1'),
          child: DescriptionField(
            key: const ValueKey('descriptionField'),
            description: form.description,
            onChanged: changes.setDescription,
          ),
        ),
      ],
    );
  }
}
