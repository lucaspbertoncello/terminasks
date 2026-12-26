import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/board/form/dialog/dialog_frame.dart';
import 'package:terminasks/ui/board/form/dialog/form_body.dart';
import 'package:terminasks/ui/board/form/dialog/form_foot.dart';
import 'package:terminasks/ui/board/form/dialog/form_head.dart';
import 'package:terminasks/ui/board/form/dialog/save_from_form.dart';
import 'package:terminasks/ui/board/form/pickers/form_picker.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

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
    required this.book,
    required this.today,
    required this.titleFocus,
    required this.onSave,
    required this.onClose,
    required this.onDelete,
    required this.onSaveOnlyThisDay,
    required this.onStop,
    required this.onSound,
    required this.onOpenNote,
    super.key,
  });

  /// What the fields show.
  final TaskFormState form;

  /// Who the fields tell what the person does.
  final TaskFormChanges changes;

  /// Every category, for the picker of the category.
  final List<Category> categories;

  /// The folders and the notes, for the line of the note.
  final AsyncValue<NoteBook> book;

  /// The day in which the app is.
  final Day today;

  /// The focus of the title, of who opens the dialog.
  final FocusNode titleFocus;

  /// Saves. Without a title the focus goes to it; closing after a save is of
  /// who opens the dialog.
  final Future<TaskFormOutcome> Function() onSave;

  /// What the cross and `cancelar` do.
  final VoidCallback onClose;

  /// Deletes the task, after the question; the one of a routine only from its
  /// day.
  final VoidCallback onDelete;

  /// Saves the day of a fixed task alone, as [onSave] does with the rest.
  final Future<TaskFormOutcome> Function() onSaveOnlyThisDay;

  /// Stops the routine of a fixed task, from `parar de repetir`.
  final VoidCallback onStop;

  /// Plays what only a field knows of: an hour or a day that is chosen, another
  /// month, and an hour that is not one.
  final SoundPlayer onSound;

  /// Closes without saving and shows the note of the form, from `abrir a
  /// nota`.
  final VoidCallback onOpenNote;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final FocusTraversalPolicy _traversal = ReadingOrderTraversalPolicy();
  FormPicker? _picker;

  Future<void> _save() => saveFromForm(widget.onSave, widget.titleFocus);

  Future<void> _saveOnlyThisDay() {
    return saveFromForm(widget.onSaveOnlyThisDay, widget.titleFocus);
  }

  /// Opens [picker], which closes the one that is open. One that asks to close
  /// after another took its place closes nothing.
  void _show(FormPicker picker, {required bool isOpen}) {
    if (isOpen != (_picker == picker)) {
      setState(() => _picker = isOpen ? picker : null);
    }
  }

  /// Closes what is open when the person scrolls the body. When the form does
  /// it by itself, to show the field that took the focus, the list follows.
  bool _hearScroll(UserScrollNotification scroll) {
    if (scroll.depth == 0 &&
        scroll.direction != ScrollDirection.idle &&
        _picker != null) {
      setState(() => _picker = null);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;
    final isNew = form.task == null;
    final name = isNew
        ? 'Nova tarefa'
        : form.isRoutine
        ? 'Editar tarefa fixa'
        : 'Editar tarefa';
    // Tab goes around inside the dialog.
    return FocusScope(
      child: FocusTraversalGroup(
        policy: _traversal,
        child: NotificationListener<UserScrollNotification>(
          onNotification: _hearScroll,
          child: DialogFrame(
            name: name,
            traversal: _traversal,
            head: FormHead(
              isNew: isNew,
              isRoutine: form.isRoutine,
              onClose: widget.onClose,
            ),
            body: FormBody(
              form: form,
              changes: widget.changes,
              categories: widget.categories,
              book: widget.book,
              today: widget.today,
              titleFocus: widget.titleFocus,
              picker: _picker,
              onShow: _show,
              onSubmit: _save,
              onSound: widget.onSound,
              onOpenNote: widget.onOpenNote,
            ),
            foot: FormFoot(
              form: form,
              today: widget.today,
              onClose: widget.onClose,
              onSave: _save,
              onSaveOnlyThisDay: _saveOnlyThisDay,
              onDelete: widget.onDelete,
              onStop: widget.onStop,
            ),
          ),
        ),
      ),
    );
  }
}
