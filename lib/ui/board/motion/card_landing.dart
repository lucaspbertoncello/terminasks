import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/filters/filter_match_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/focus/card_reach_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What happens to a task once its trip is over: the person goes on from its
/// card, or hears that the filter took it out of sight.
class CardLanding {
  /// Creates it over the providers of the board.
  const CardLanding(this._ref);

  final WidgetRef _ref;

  /// The card of [task] is in its column.
  void arrive(Task task) {
    if (!_ref.read(filterMatchProvider)(task)) {
      _leaveSight(task);
    } else if (_reach != CardReach.nothing) {
      _ref.read(selectedTaskProvider.notifier).select(task.id);
      // The card may be in its column only from the next frame on.
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus(task.id));
    }
  }

  /// The [task] has no place among the columns.
  void miss(Task task) {
    final dayTasks = _ref.read(dayTasksProvider).value ?? const [];
    final isInDay = dayTasks.any((other) => other.id == task.id);
    if (isInDay && !_ref.read(filterMatchProvider)(task)) {
      _leaveSight(task);
    }
  }

  void _leaveSight(Task task) {
    if (_ref.read(selectedTaskProvider) == task.id) {
      _ref.read(selectedTaskProvider.notifier).clear();
    }
    _ref.read(statusMessageProvider.notifier).show(leftFilterText);
  }

  CardReach get _reach => _ref.read(cardReachProvider)();

  void _focus(String id) {
    if (!_ref.context.mounted || _reach != CardReach.focus) {
      return;
    }
    final focus = _ref.read(cardFocusProvider(id));
    // A node out of the screen would keep the request for later.
    if (focus.parent != null) {
      focus.requestQuietly();
    }
  }
}
