import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_body.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_focus.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';

/// The panel with the routines, each to edit or to stop, and a new one to
/// create. It reads no provider: who uses it does what it asks for.
class RoutineListPanel extends StatefulWidget {
  /// Creates the panel of [routines].
  const RoutineListPanel({
    required this.routines,
    required this.categories,
    required this.today,
    required this.onEdit,
    required this.onAsk,
    required this.onKeep,
    required this.onStop,
    required this.onNew,
    super.key,
  });

  /// The routines, in the order of the list.
  final List<ListedRoutine> routines;

  /// The categories of their tags.
  final List<Category> categories;

  /// The day the list is of.
  final Day today;

  /// Hears `editar` of the routine [routineId].
  final void Function(String routineId) onEdit;

  /// Hears that a question opened.
  final VoidCallback onAsk;

  /// Hears `manter`.
  final VoidCallback onKeep;

  /// Stops the routine [routineId]; false when it was refused.
  final Future<bool> Function(String routineId) onStop;

  /// Hears `+ nova tarefa fixa`.
  final VoidCallback onNew;

  @override
  State<RoutineListPanel> createState() => _RoutineListPanelState();
}

class _RoutineListPanelState extends State<RoutineListPanel> {
  static const double _width = 700;

  final RoutineListFocus _focus = RoutineListFocus();

  // The only question that may be open.
  String? _question;

  @override
  void initState() {
    super.initState();
    // The focus arrives when the box is on the screen.
    _focus.box.requestFocus();
  }

  @override
  void didUpdateWidget(RoutineListPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final RoutineListPanel(routines: before) = oldWidget;
    _question = _focus.followLines(
      before: _idsOf(before),
      left: _idsOf(widget.routines),
      asked: _question,
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _ask(String id) {
    setState(() => _question = id);
    widget.onAsk();
    giveFocusInSight(_focus.of(id).keep);
  }

  void _close(String id) {
    setState(() => _question = null);
    giveFocusInSight(_focus.of(id).stop);
  }

  void _keep(String id) {
    widget.onKeep();
    _close(id);
  }

  Future<void> _stop(String id) async {
    final isStopped = await widget.onStop(id);
    // The line may be gone by now, and its question with it.
    if (!mounted || _question != id) {
      return;
    }
    final ids = _idsOf(widget.routines);
    passFocusOfLine(
      isInLine: _focus.isIn(id),
      isAsked: true,
      findHeir: () => isStopped
          ? _focus.heirOf(id, before: ids, left: ids)
          : _focus.of(id).stop,
    );
    setState(() => _question = null);
  }

  List<String> _idsOf(List<ListedRoutine> routines) {
    return [for (final routine in routines) routine.part.routineId];
  }

  /// Takes the Esc of an open question, which cancels it and closes nothing.
  KeyEventResult _hearKey(KeyEvent event) {
    final asked = _question;
    if (asked == null || event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _close(asked);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return HearKeys(
      onKey: _hearKey,
      child: PanelBox(
        boxKey: const ValueKey('routines'),
        title: 'tarefas fixas',
        width: _width,
        focusNode: _focus.box,
        child: RoutineListBody(
          routines: widget.routines,
          categories: widget.categories,
          today: widget.today,
          focus: _focus,
          asked: _question,
          onEdit: widget.onEdit,
          onAsk: _ask,
          onStop: _stop,
          onKeep: _keep,
          onNew: widget.onNew,
        ),
      ),
    );
  }
}
