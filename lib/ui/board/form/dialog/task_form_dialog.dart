import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/form/dialog/dialog_frame.dart';
import 'package:terminasks/ui/board/form/dialog/form_body.dart';
import 'package:terminasks/ui/board/form/dialog/form_foot.dart';
import 'package:terminasks/ui/board/form/dialog/form_head.dart';
import 'package:terminasks/ui/board/form/dialog/select_on_tab_policy.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

/// The form of a task, new or not, as a dialog in the middle of the window.
///
/// It draws [form] and tells what the person does: who opens it paints what is
/// behind, gives the title the focus and closes it.
class TaskFormDialog extends StatefulWidget {
  /// Creates the dialog of [form].
  const TaskFormDialog({
    required this.form,
    required this.changes,
    required this.categories,
    required this.today,
    required this.titleFocus,
    required this.onSave,
    required this.onClose,
    required this.onDelete,
    super.key,
  });

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// Every category, for the picker of the category.
  final List<Category> categories;

  /// The day in which the app is.
  final Day today;

  /// The focus of the title, of who opens the dialog.
  final FocusNode titleFocus;

  /// Saves. Without a title the focus goes to it; closing after a save is of
  /// who opens the dialog.
  final Future<TaskFormOutcome> Function() onSave;

  /// What the cross and `cancelar` do.
  final VoidCallback onClose;

  /// Deletes the task, after `Excluir de vez?`.
  final VoidCallback onDelete;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final SelectOnTabPolicy _traversal = SelectOnTabPolicy();

  Future<void> _save() async {
    final outcome = await widget.onSave();
    if (mounted && outcome == TaskFormOutcome.titleMissing) {
      widget.titleFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;
    final isNew = form.task == null;
    // Tab goes around inside the dialog.
    return FocusScope(
      child: FocusTraversalGroup(
        policy: _traversal,
        child: DialogFrame(
          name: isNew ? 'Nova tarefa' : 'Editar tarefa',
          traversal: _traversal,
          head: FormHead(isNew: isNew, onClose: widget.onClose),
          body: FormBody(
            form: form,
            changes: widget.changes,
            today: widget.today,
            titleFocus: widget.titleFocus,
            onSubmit: _save,
          ),
          foot: FormFoot(
            isNew: isNew,
            onClose: widget.onClose,
            onSave: _save,
            onDelete: widget.onDelete,
          ),
        ),
      ),
    );
  }
}
