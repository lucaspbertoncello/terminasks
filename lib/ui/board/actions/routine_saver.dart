import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/routines/change/edit_routine.dart';
import 'package:terminasks/domain/routines/change/end_repetition.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/actions/change_sounds.dart';
import 'package:terminasks/ui/board/actions/task_landing.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// How long the status bar tells what became of a whole routine.
const Duration wholeRoutineNotice = Duration(milliseconds: 1800);

/// What is told once a change is saved: on the status bar for `barTime`, or in
/// a toast when there is none; the ordinary task that was `created`; and the
/// `sounds` of it.
typedef RoutineNews = ({
  String notice,
  Duration? barTime,
  Task? created,
  List<AppSound> sounds,
});

/// Saves what changes in a routine, and tells what came of it.
class RoutineSaver {
  /// Creates it over the providers of the app.
  RoutineSaver(this._ref)
    : _write = _ref.read(routinesRepositoryProvider).apply;

  final Ref _ref;

  // Held from the start: a save may outlive the app.
  final Future<void> Function(RoutineChange change, {NewNote? note}) _write;

  /// Runs [save] in the queue, and then tells what it gives; nothing when it
  /// gives null. Gives why nothing was saved, or null.
  ///
  /// The [openDay] is the one the person asked from, for a task created on
  /// another day to tell which. Without it, that is the day of the task.
  Future<WriteFailure?> saveAndTell(
    Future<RoutineNews?> Function() save, {
    Day? openDay,
  }) async {
    RoutineNews? saved;
    final failure = await writeInQueue(_ref, () async => saved = await save());
    final news = saved;
    if (news != null && _ref.mounted) {
      _tell(news, openDay);
    }
    return failure;
  }

  /// Does [save] to the database, and gives what there is to tell of it, with its
  /// [sounds]. The new [note] is born with it, when something in it points at
  /// that one.
  ///
  /// Throws an [ArgumentError] when it is null: the draft had no title, and the
  /// form does not let that get here.
  Future<RoutineNews> apply(
    RoutineSave? save, {
    required List<AppSound> sounds,
    Duration? barTime,
    NewNote? note,
  }) async {
    if (save == null) {
      throw ArgumentError('A routine needs a title.');
    }
    final (:change, :notice) = save;
    await _write(change, note: note);
    return (
      notice: notice,
      barTime: barTime,
      created: change.created,
      sounds: sounds,
    );
  }

  /// Changes the routine of [open], which has [parts], to what [draft] says and
  /// to [weekdays], from the day of [open] on; without them, ends it. Gives
  /// what there is to tell: it lights up as one whose priority was [before].
  Future<RoutineNews> change(
    Task open,
    TaskDraft draft,
    Weekdays? weekdays, {
    required List<RoutinePart> parts,
    required Day today,
    required TaskPriority before,
  }) async {
    final sounds = savedSounds(before: before, after: draft.priority);
    final newId = _ref.read(newIdProvider);
    if (weekdays == null) {
      final ended = endRepetition(
        open,
        draft,
        parts: parts,
        dayTasks: await _ref.read(tasksRepositoryProvider).ofDay(open.day),
        newTaskId: newId(),
        today: today,
      );
      return apply(ended, sounds: sounds, note: draft.newNote);
    }
    final edited = editRoutine(
      open,
      draft,
      weekdays,
      parts: parts,
      newPartId: newId(),
      today: today,
    );
    return apply(
      edited,
      sounds: sounds,
      barTime: wholeRoutineNotice,
      note: draft.newNote,
    );
  }

  void _tell(RoutineNews news, Day? openDay) {
    final (:notice, :barTime, :created, :sounds) = news;
    sounds.forEach(_ref.read(playSoundProvider));
    if (created != null) {
      TaskLanding(_ref).ofCreation(created, openDay ?? created.day);
    }
    if (barTime == null) {
      _ref.read(toastProvider.notifier).show(notice);
      return;
    }
    _ref
        .read(statusMessageProvider.notifier)
        .show(notice, kind: StatusMessageKind.success, duration: barTime);
  }
}
