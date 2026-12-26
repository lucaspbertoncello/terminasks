import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/save_and_land.dart';
import 'package:terminasks/ui/board/actions/save_draft.dart';
import 'package:terminasks/ui/board/actions/task_landing.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Where the person is: the view, the open day and the selected task.
typedef _Place = ({AppView view, Day day, String? selected});

/// Creates the task that [draft] asks for and, once it is saved, tells it, plays
/// it and takes the person to its card. When it is not saved, tells why.
///
/// Who went somewhere else before the save ended stays there.
Future<void> createFromCommand(Ref ref, TaskDraft draft) async {
  final place = _placeOf(ref);
  final failure = await saveAndLand(ref, () => saveNewTask(ref, draft), (
    task,
    openDay,
  ) {
    final landing = TaskLanding(ref)..ofCreation(task, openDay);
    _play(ref, task);
    final isLeftOut = landing.isLeftOut(task, openDay);
    if (!isLeftOut) {
      ref
          .read(statusMessageProvider.notifier)
          .show(
            createdByCommandText(task.title),
            kind: StatusMessageKind.success,
          );
    }
    if (_placeOf(ref) == place) {
      final isInSight = switch (place.view) {
        AppView.board => task.day == openDay && !isLeftOut,
        AppView.agenda => _isInWeek(ref, task, openDay),
        AppView.heatmap => false,
      };
      _goTo(ref, isInSight ? task.id : null);
    }
  });
  if (failure != null && ref.mounted) {
    ref
        .read(statusMessageProvider.notifier)
        .showFailure(writeFailureText(failure));
  }
}

/// Whether the agenda shows [task] in the week of [openDay]. One for a day that
/// is gone is late today: a week that is over only has it when it has hours.
bool _isInWeek(Ref ref, Task task, Day openDay) {
  final today = ref.read(todayProvider);
  return agendaWeek([task], openDay: openDay, today: today).has(task.id);
}

_Place _placeOf(Ref ref) {
  return (
    view: ref.read(viewProvider),
    day: ref.read(openDayProvider),
    selected: ref.read(selectedTaskProvider),
  );
}

void _play(Ref ref, Task task) {
  final play = ref.read(playSoundProvider);
  play(AppSound.create);
  if (task.priority == TaskPriority.extreme) {
    play(AppSound.ignite);
  }
}

/// Selects the new task [id], whose card gets the focus as soon as it is on the
/// screen. Null leaves no card selected.
void _goTo(Ref ref, String? id) {
  if (id == null) {
    ref.read(cursorWalkProvider).letGo();
    return;
  }
  // The card that is waited for is forgotten when another one is selected.
  ref.read(selectedTaskProvider.notifier).select(id);
  ref.read(arrivingCardProvider.notifier).expect(id);
}
