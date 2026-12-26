import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/form/dialog/save_from_form.dart';
import 'package:terminasks/ui/board/form/dialog/task_form_dialog.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/shared/keys/is_command_pressed.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The form of a task over the board, with the focus on its title.
///
/// On its way out it is drawn as it was, without its provider: the next form of
/// a new task may be open by then.
class TaskFormView extends ConsumerStatefulWidget {
  /// Creates the form of [target].
  const TaskFormView({
    required this.target,
    required this.isLeaving,
    required this.onClose,
    required this.onDone,
    required this.onGone,
    super.key,
  });

  /// What the form opened on.
  final TaskFormTarget target;

  /// Whether it is on its way out.
  final bool isLeaving;

  /// Asks to close it, when the person gives up.
  final VoidCallback onClose;

  /// Asks to close it, when it did what it was for: the task was saved, or it
  /// is gone.
  final VoidCallback onDone;

  /// Tells that it is not seen anymore.
  final VoidCallback onGone;

  @override
  ConsumerState<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends ConsumerState<TaskFormView> {
  static const double _way = 10;

  final FocusNode _title = FocusNode();

  // As it was drawn the last time.
  TaskFormDialog? _drawn;

  @override
  void initState() {
    super.initState();
    // The focus arrives when the field is on the screen.
    _title.requestFocus();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawn = _drawn;
    final dialog = widget.isLeaving && drawn != null ? drawn : _watchDialog();
    _drawn = dialog;
    return LayerFrame(
      arrival: TerminalTheme.of(context).motion.dialogIn,
      way: _way,
      fadesGround: true,
      isLeaving: widget.isLeaving,
      onClose: widget.onClose,
      onGone: widget.onGone,
      onKey: _hearKey,
      child: dialog,
    );
  }

  TaskFormDialog _watchDialog() {
    final form = taskFormProvider(widget.target);
    return TaskFormDialog(
      form: ref.watch(form),
      changes: ref.watch(form.notifier),
      categories: ref.watch(categoriesProvider).value ?? const [],
      book: ref.watch(noteBookProvider),
      today: ref.watch(todayProvider),
      titleFocus: _title,
      onSave: _save,
      onClose: () => widget.onClose(),
      onDelete: _delete,
      onSaveOnlyThisDay: _saveOnlyThisDay,
      onStop: _stop,
      onSound: (sound) => ref.read(playSoundProvider)(sound),
      onOpenNote: _openNote,
    );
  }

  /// Gives up what was written and shows the note, which takes the focus after
  /// the form let it go.
  void _openNote() {
    if (ref.read(taskFormProvider(widget.target)).note?.id case final id?) {
      final panel = ref.read(notesPanelProvider.notifier);
      widget.onClose();
      panel.openNote(id);
    }
  }

  Future<TaskFormOutcome> _save() => _closeWhenSaved((form) => form.save());

  Future<TaskFormOutcome> _saveOnlyThisDay() {
    return _closeWhenSaved((form) => form.saveOnlyThisDay());
  }

  Future<void> _delete() => _closeWhenGone((form) => form.delete());

  Future<void> _stop() => _closeWhenGone((form) => form.stopRepeating());

  /// Saves by [save], and closes when it was saved.
  Future<TaskFormOutcome> _closeWhenSaved(
    Future<TaskFormOutcome> Function(TaskFormNotifier form) save,
  ) async {
    final outcome = await save(
      ref.read(taskFormProvider(widget.target).notifier),
    );
    if (mounted && outcome == TaskFormOutcome.saved) {
      widget.onDone();
    }
    return outcome;
  }

  /// Takes the task away by [remove], and closes when it did.
  Future<void> _closeWhenGone(
    Future<bool> Function(TaskFormNotifier form) remove,
  ) async {
    final isGone = await remove(
      ref.read(taskFormProvider(widget.target).notifier),
    );
    if (mounted && isGone) {
      widget.onDone();
    }
  }

  /// Saves with Ctrl+Enter, or with the command key, wherever the focus is.
  KeyEventResult _hearKey(KeyEvent event) {
    if (!isEnter(event) || !isCommandPressed() || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      saveFromForm(_save, _title);
    }
    return KeyEventResult.handled;
  }
}
