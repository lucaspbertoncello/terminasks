import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/backup/panel/backups_panel_view.dart';
import 'package:terminasks/ui/board/categories/panel/categories_panel_view.dart';
import 'package:terminasks/ui/board/command/command_hints_view.dart';
import 'package:terminasks/ui/board/command/command_line.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/form/task_form_view.dart';
import 'package:terminasks/ui/board/hero/month_calendar_view.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/edited_card_focus.dart';
import 'package:terminasks/ui/board/layer/help_layer_view.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_view.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The form, the help and the panels over the board, each over its dark
/// ground, and what the command line suggests, with none.
///
/// It fills the window. The calendar is not here: it hangs from the date.
class BoardLayers extends ConsumerStatefulWidget {
  /// Creates the place of what `openLayerProvider` says.
  const BoardLayers({super.key});

  @override
  ConsumerState<BoardLayers> createState() => _BoardLayersState();
}

/// One opening of [layer]: two forms of a new task are not the same.
final class _Shown {
  _Shown(this.layer);

  final BoardLayer layer;
}

class _BoardLayersState extends ConsumerState<BoardLayers> {
  late final EditedCardFocus _editedCard = EditedCardFocus(ref);
  _Shown? _open;

  // The forms on their way out, the first to leave at the bottom.
  final List<_Shown> _leaving = [];

  // Whether the Enter that is down is not for the board.
  bool _isEnterIgnored = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      // The question is at the foot of the window: here, nothing opened.
      openLayerProvider.select(
        (layer) => layer is DeleteQuestionLayer ? null : layer,
      ),
      (from, to) => _change(from, to),
    );
    FocusManager.instance.addEarlyKeyEventHandler(_hearKey);
  }

  @override
  void dispose() {
    _editedCard.stop();
    FocusManager.instance.removeEarlyKeyEventHandler(_hearKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final shown in [..._leaving, ?_open])
          KeyedSubtree(key: ObjectKey(shown), child: _viewOf(shown)),
      ],
    );
  }

  Widget _viewOf(_Shown shown) {
    return switch (shown.layer) {
      TaskFormLayer(:final target) => TaskFormView(
        target: target,
        isLeaving: shown != _open,
        onClose: () => _close(shown),
        onDone: () => _finish(shown),
        onGone: () => setState(() => _leaving.remove(shown)),
      ),
      HelpLayer() => HelpLayerView(onClose: () => _close(shown)),
      CategoriesLayer() => CategoriesPanelView(onClose: () => _close(shown)),
      RoutineListLayer() => RoutineListView(onClose: () => _close(shown)),
      BackupsLayer() => BackupsPanelView(onClose: () => _close(shown)),
      // The line itself is in the status bar.
      CommandLineLayer() => const CommandHintsView(),
      MonthCalendarLayer() || DeleteQuestionLayer() => const SizedBox.shrink(),
    };
  }

  /// Closes [shown], unless it is closed already.
  void _close(_Shown shown) {
    if (shown == _open) {
      ref.read(openLayerProvider.notifier).close();
    }
  }

  /// Closes [shown], which did what it was for, unless it is closed already.
  void _finish(_Shown shown) {
    if (shown == _open) {
      ref.read(openLayerProvider.notifier).finish();
    }
  }

  void _change(BoardLayer? from, BoardLayer? to) {
    _editedCard.stop();
    // Who was clicked keeps the focus: nothing leaves the screen with it.
    final wasLeft = to == null && _isFocusAwayFrom(from);
    if (!wasLeft) {
      releaseFocus(FocusScope.of(context, createDependency: false));
    }
    if (to case TaskFormLayer(:final target)) {
      // What was saved before cannot be saved again, and the form before this
      // one may not have been let go yet.
      ref.invalidate(taskFormProvider(target));
    }
    final takesTime =
        TerminalTheme.of(context).motion.backdropOut > Duration.zero;
    final left = _open;
    setState(() {
      // The help and the panels go at once.
      if (left != null && left.layer is TaskFormLayer && takesTime) {
        _leaving.add(left);
      }
      _open = to == null ? null : _Shown(to);
    });
    if (to == null && !wasLeft) {
      _giveFocusBack(from);
    }
  }

  /// Whether the focus left [layer], one of the two that a click elsewhere also
  /// closes.
  bool _isFocusAwayFrom(BoardLayer? layer) {
    return switch (layer) {
      MonthCalendarLayer() => !isFocusIn<MonthCalendarView>(),
      CommandLineLayer() => !isFocusIn<CommandLine>(),
      _ => false,
    };
  }

  /// The calendar gives the focus by itself: it depends on how it closed.
  void _giveFocusBack(BoardLayer? closed) {
    switch (closed) {
      case TaskFormLayer(target: NewTaskTarget(isRepeated: false)):
        giveFocus(ref.read(newTaskFocusProvider));
      case TaskFormLayer(target: TaskTarget(:final id)):
        _editedCard.give(id);
      // These two open from the list of the routines, which is closed by then.
      case TaskFormLayer(target: NewTaskTarget() || RoutineTarget()):
      case HelpLayer():
      case CategoriesLayer():
      case RoutineListLayer():
      case BackupsLayer():
      case CommandLineLayer():
        if (ref.read(selectedCardProvider) case final task?) {
          giveFocus(ref.read(cardFocusProvider(task.id)));
        }
      case MonthCalendarLayer() || DeleteQuestionLayer() || null:
        break;
    }
  }

  /// Ignores an Enter pressed while a form leaves, until it is released: it is
  /// the second one of who saved, and the button that got the focus back would
  /// open another form.
  KeyEventResult _hearKey(KeyEvent event) {
    if (!isEnter(event) || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _isEnterIgnored = _open == null && _leaving.isNotEmpty;
    }
    return _isEnterIgnored ? KeyEventResult.handled : KeyEventResult.ignored;
  }
}
