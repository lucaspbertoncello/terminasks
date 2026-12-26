import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/category_list_focus_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/keys/board_command.dart';
import 'package:terminasks/ui/board/keys/task_deletion_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/close_filter_list.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_walk_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/shared/text_field/select_whole_line.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/sound/sound_actions_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Does what the keys ask of the board. What acts on a task is only heard while
/// no task on the screen is selected, and editing not even that. On the heatmap,
/// which has no task to select, what goes from card to card goes from day to
/// day, and editing goes to the board.
class BoardKeyActions {
  /// Creates the actions over the providers of the app.
  const BoardKeyActions(this._ref);

  final Ref _ref;

  bool get _isOnHeatmap => _ref.read(viewProvider) == AppView.heatmap;

  /// Does [command].
  void run(BoardCommand command) {
    switch (command) {
      case MoveCursor(:final move) when _isOnHeatmap:
        _ref.read(heatmapWalkProvider).walk(move);
      case MoveCursor(:final move):
        _ref.read(cursorWalkProvider).walk(move);
      case GoDays(:final count):
        _open(_ref.read(openDayProvider).addDays(count));
      case GoToWeekday(:final weekday):
        final monday = _ref.read(openDayProvider).weekStart;
        _open(monday.addDays(weekday - DateTime.monday));
      case GoToToday():
        _open(_ref.read(todayProvider));
      case EditTask() when _isOnHeatmap:
        _ref.read(viewActionsProvider).show(AppView.board);
      case TaskCommand():
        if (_ref.read(selectedCardProvider) case final task?) {
          _runOn(task, command);
        } else if (command is! EditTask) {
          _tick();
        }
      case NewTask():
        _ref
            .read(openLayerProvider.notifier)
            .open(const TaskFormLayer(NewTaskTarget()));
      case ShowHelp():
        _ref.read(openLayerProvider.notifier).open(const HelpLayer());
      case OpenCommandLine():
        _ref.read(openLayerProvider.notifier).open(const CommandLineLayer());
      case Search():
        _search();
      case FilterByCategory():
        _ref
            .read(openFacetProvider.notifier)
            .open(FilterFacet.category, isByKeyboard: true);
        // A list that was already open does not take the focus by itself.
        giveFocus(_ref.read(categoryListFocusProvider));
      case ClearFilters():
        _clearFilters();
      case ToggleNotes():
        _ref.read(notesPanelProvider.notifier).toggle();
      case SwitchView(:final isForward):
        _ref.read(viewActionsProvider).step(isForward: isForward);
      case SizeHours(:final steps):
        _ref.read(agendaSizeProvider.notifier).taller(steps);
      case RestoreAgenda():
        _ref.read(agendaSizeProvider.notifier).restore();
      case SwitchTone():
        _ref.read(toneProvider.notifier).toggle();
      case SwitchSound():
        _ref.read(soundActionsProvider).toggle();
      case LetGo():
        _ref.read(cursorWalkProvider).letGo();
    }
  }

  void _runOn(Task task, TaskCommand command) {
    switch (command) {
      case MoveTask(:final isForward):
        final status = isForward ? task.status.next : task.status.previous;
        if (status == null) {
          _tick();
          return;
        }
        _ref.read(taskActionsProvider).move(task.id, status);
      case ToggleTask():
        _ref.read(taskActionsProvider).toggle(task.id);
      case EditTask():
        _ref
            .read(openLayerProvider.notifier)
            .open(TaskFormLayer(TaskTarget(task.id)));
      case AskToDelete():
        _ref.read(taskDeletionProvider).ask(task);
    }
  }

  /// The key was heard, and there was nothing for it to do.
  void _tick() => _ref.read(playSoundProvider)(AppSound.tick);

  void _open(Day day) => _ref.read(openDayProvider.notifier).open(day);

  /// Goes to the search, where the next letter takes the place of the words
  /// that are there.
  void _search() {
    final search = _ref.read(searchFocusProvider)..requestFocus();
    selectWholeLine(search);
  }

  void _clearFilters() {
    if (!_ref.read(boardFilterProvider).isActive) {
      return;
    }
    closeFilterList(_ref);
    _ref.read(boardFilterProvider.notifier).clearAll();
  }
}
