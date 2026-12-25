import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/lands_in_agenda.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Tells where a task that was saved went, when the screen does not show it.
/// The agenda does, except for a new one on another day.
///
/// The open day of each method is the one the person acted on, which may not be
/// open any more.
class TaskLanding {
  /// Creates it over the providers of the app.
  const TaskLanding(this._ref);

  static const Duration _outsideFilterNotice = Duration(milliseconds: 3200);

  final Ref _ref;

  /// Tells where the move from [before] to [after] took the task, and selects
  /// it when it is still in sight.
  void ofMove(Task before, Task after, {required Day openDay}) {
    _ref.read(announceProvider)(movedAnnouncement(after));
    if (landsInAgenda(_ref)) {
      return;
    }
    final notice = landingNotice(
      before,
      after,
      openDay: openDay,
      today: _ref.read(todayProvider),
    );
    if (notice != null) {
      _ref.read(toastProvider.notifier).show(notice);
      return;
    }
    if (!_isDayOpen(after)) {
      return; // Another day was opened before the write ended.
    }
    final selection = _ref.read(selectedTaskProvider.notifier);
    if (_isShown(after)) {
      selection.select(after.id);
      return;
    }
    if (_ref.read(selectedTaskProvider) == after.id) {
      selection.clear();
    }
    _ref.read(statusMessageProvider.notifier).show(leftFilterText);
  }

  /// Tells the day of the new [task] when it is not [openDay], or that the
  /// filter leaves it out.
  void ofCreation(Task task, Day openDay) {
    if (task.day != openDay) {
      _tellDay(task.day, createdNotice(task.day));
    } else if (!landsInAgenda(_ref) && _isDayOpen(task) && !_isShown(task)) {
      _ref
          .read(statusMessageProvider.notifier)
          .show(createdOutsideFilterText, duration: _outsideFilterNotice);
    }
  }

  /// Tells the day of the edited [task] when it is not [openDay].
  void ofEdit(Task task, Day openDay) {
    if (task.day != openDay && !landsInAgenda(_ref)) {
      _tellDay(task.day, movedByEditNotice(task.day));
    }
  }

  void _tellDay(Day day, String notice) {
    _ref.read(toastProvider.notifier).show(notice);
    _ref.read(dayPulseProvider.notifier).pulse(day);
  }

  bool _isDayOpen(Task task) => _ref.read(openDayProvider) == task.day;

  bool _isShown(Task task) {
    final categories = _ref.read(categoriesProvider).value ?? const [];
    return _ref
        .read(boardFilterProvider)
        .matches(task, categoryIds: categoryIds(categories));
  }
}
