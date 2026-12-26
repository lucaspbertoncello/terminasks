import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/board/actions/lands_on_board.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/filters/filter_match_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Tells where a task that was saved went, when the board does not show it. With
/// another view on screen, only the day of a new one on another day is told, and
/// that a day that is gone sent a task dropped in the agenda to the late ones.
///
/// The open day of each method is the one the person acted on, which may not be
/// open any more.
class TaskLanding {
  /// Creates it over the providers of the app.
  const TaskLanding(this._ref);

  static const Duration _outsideFilterNotice = Duration(milliseconds: 3200);

  final Ref _ref;

  /// Tells the column where the move from [before] to [after] took the task,
  /// and its day when it is not [openDay]. What the board shows of it is for
  /// `CardLanding`.
  void ofMove(Task before, Task after, {required Day openDay}) {
    _ref.read(announceProvider)(movedAnnouncement(after));
    if (!landsOnBoard(_ref)) {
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
    }
  }

  /// Tells the day where [task] was dropped in the agenda and its [times] there,
  /// and that a day that is gone sent it to the late ones.
  void ofReschedule(Task task, {required TaskTimes times}) {
    _ref.read(announceProvider)(
      rescheduledAnnouncement(task, day: task.dueDay, times: times),
    );
    if (task.lateFromDay != null && task.day != task.dueDay) {
      _ref.read(toastProvider.notifier).show(droppedOnPastDayText);
    }
  }

  /// Tells the day of the new [task] when it is not [openDay], or that the
  /// filter leaves it out.
  void ofCreation(Task task, Day openDay) {
    if (task.day != openDay) {
      _tellDay(task.day, createdNotice(task.day));
    } else if (isLeftOut(task, openDay)) {
      _ref
          .read(statusMessageProvider.notifier)
          .show(createdOutsideFilterText, duration: _outsideFilterNotice);
    }
  }

  /// Whether the filter leaves out the new [task], of [openDay], and the board
  /// with that day is on screen. The other views do not use the filter.
  bool isLeftOut(Task task, Day openDay) {
    return task.day == openDay &&
        _ref.read(openDayProvider) == openDay &&
        landsOnBoard(_ref) &&
        !_ref.read(filterMatchProvider)(task);
  }

  /// Tells the day of the edited [task] when it is not [openDay].
  void ofEdit(Task task, Day openDay) {
    if (task.day != openDay && landsOnBoard(_ref)) {
      _tellDay(task.day, movedByEditNotice(task.day));
    }
  }

  void _tellDay(Day day, String notice) {
    _ref.read(toastProvider.notifier).show(notice);
    _ref.read(dayPulseProvider.notifier).pulse(day);
  }
}
