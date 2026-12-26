import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/actions/task_change.dart';

import '../database/board_container.dart';
import '../fakes/watched_tasks_repository.dart';
import '../tasks/sample_task.dart';

/// The hours from [start] to [end], both full.
TaskTimes hoursFrom(int start, int end) {
  return TaskTimes(ClockTime(start, 0), ClockTime(end, 0));
}

final class _AnsweredActions extends TaskActions {
  const _AnsweredActions(super._ref, this._answer);

  final Future<TaskChange?> Function() _answer;

  @override
  Future<TaskChange?> reschedule(
    String id, {
    required Day day,
    required TaskTimes times,
  }) => _answer();
}

/// A block of the agenda in the hand, without any screen: the lists of the
/// database arrive, and the write is answered, when the test says so.
final class AgendaDragScene {
  AgendaDragScene._(this.container, this._lists, this._answer);

  /// Shows [sampleTask], today from 09:00 to 10:00, and takes it.
  static Future<AgendaDragScene> taken({
    List<Override> overrides = const [],
  }) async {
    final lists = StreamController<List<Task>>.broadcast();
    addTearDown(lists.close);
    final answer = Completer<TaskChange?>();
    final container = await boardContainer(
      overrides: [
        watchedTasksRepository(answer: () => lists.stream),
        taskActionsProvider.overrideWith(
          (ref) => _AnsweredActions(ref, () => answer.future),
        ),
        ...overrides,
      ],
    );
    container.listen(agendaProvider, (_, _) {});
    final scene = AgendaDragScene._(container, lists, answer);
    await pumpEventQueue();
    await scene.arrive([sampleTask()]);
    scene.take(sampleTask());
    return scene;
  }

  /// The providers of the app.
  final ProviderContainer container;

  final StreamController<List<Task>> _lists;
  final Completer<TaskChange?> _answer;

  /// The provider of the drag.
  AgendaDragNotifier get notifier =>
      container.read(agendaDragProvider.notifier);

  /// The block in the hand, or null.
  AgendaDrag? get drag => container.read(agendaDragProvider);

  /// Takes the block of [task].
  void take(Task task) {
    notifier.start(
      task,
      from: spanOf(task),
      day: task.day,
      isStretching: false,
    );
  }

  /// Has the database give [tasks].
  Future<void> arrive(List<Task> tasks) async {
    _lists.add(tasks);
    await pumpEventQueue();
  }

  /// Has the reading of the database fail.
  Future<void> failReading() async {
    _lists.addError(StateError('broken'));
    await pumpEventQueue();
  }

  /// Ends the write that a drop asked for with [change].
  Future<void> answer(TaskChange? change) async {
    _answer.complete(change);
    await pumpEventQueue();
  }

  /// Has the write that a drop asked for fail as nobody expects.
  Future<void> breakAnswer(Object error) async {
    _answer.completeError(error);
    await pumpEventQueue();
  }
}
