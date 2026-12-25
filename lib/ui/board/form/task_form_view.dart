import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/form/dialog/task_form_dialog.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The form of a task over the board, with the focus on its title.
///
/// On its way out it is drawn as it was, without its provider: the next form of
/// a new task may be open by then.
class TaskFormView extends ConsumerStatefulWidget {
  /// Creates the form of the task [taskId].
  const TaskFormView({
    required this.taskId,
    required this.isLeaving,
    required this.onClose,
    required this.onGone,
    super.key,
  });

  /// The task to edit, or null for a new one.
  final String? taskId;

  /// Whether it is on its way out.
  final bool isLeaving;

  /// Asks to close it.
  final VoidCallback onClose;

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
    final form = taskFormProvider(widget.taskId);
    return TaskFormDialog(
      form: ref.watch(form),
      changes: ref.watch(form.notifier),
      categories: ref.watch(categoriesProvider).value ?? const [],
      today: ref.watch(todayProvider),
      titleFocus: _title,
      onSave: _save,
      onClose: () => widget.onClose(),
      onDelete: _delete,
    );
  }

  Future<TaskFormOutcome> _save() async {
    final form = ref.read(taskFormProvider(widget.taskId).notifier);
    final outcome = await form.save();
    if (mounted && outcome == TaskFormOutcome.saved) {
      widget.onClose();
    }
    return outcome;
  }

  Future<void> _delete() async {
    final form = ref.read(taskFormProvider(widget.taskId).notifier);
    final isDeleted = await form.delete();
    if (mounted && isDeleted) {
      widget.onClose();
    }
  }

  /// Saves with Ctrl+Enter, or with the command key, wherever the focus is.
  KeyEventResult _hearKey(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final isCommand = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (!isEnter(event) || !isCommand || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _saveFromAnywhere();
    }
    return KeyEventResult.handled;
  }

  Future<void> _saveFromAnywhere() async {
    final outcome = await _save();
    if (mounted && outcome == TaskFormOutcome.titleMissing) {
      _title.requestFocus();
    }
  }
}
