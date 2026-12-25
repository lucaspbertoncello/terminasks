import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/elapsed_text.dart';
import 'package:terminasks/domain/calendar/length_text.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/due/task_deadline.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What a part of the due line tells, which gives its color.
enum DueTextKind {
  /// The day and the hours.
  plain,

  /// The distance to them.
  relative,

  /// The seconds left of an extreme.
  countdown,

  /// The seconds past the deadline of an extreme.
  overtime,
}

/// A part of the due line of a card.
typedef DueText = ({String text, DueTextKind kind});

/// The due line on the card of [task] at [now], as `15:00–16:00 em 24 min`.
///
/// The parts are written one right after the other: the space between them is
/// at the end of the first one.
List<DueText> dueTexts(Task task, {required DateTime now}) {
  if (Fuse.of(task, now: now) case Fuse(:final text?, :final isOver)) {
    return [
      if (!task.hasNoTime) _plain('${_hours(task)} '),
      (text: text, kind: isOver ? DueTextKind.overtime : DueTextKind.countdown),
    ];
  }
  return switch (dueKind(task, now: now)) {
    DueKind.skipped => [_plain('pulada')],
    DueKind.late => _withRelative(_dueMoment(task), delayText(task, now: now)),
    _ when task.hasNoTime => [_plain(anyTimeLabel)],
    DueKind.over => _withRelative(_hours(task), 'venceu'),
    DueKind.soon => _withRelative(_hours(task), _distance(task, now)),
    DueKind.done || DueKind.future => [_plain(_hours(task))],
  };
}

/// How long [task] has been late at [now], as `há 4 dias`, or null when it has
/// no delay or it did not start before today.
String? delayText(Task task, {required DateTime now}) {
  final from = task.lateFromDay;
  final elapsed = from == null ? null : elapsedText(from, Day.of(now));
  return elapsed == null ? null : 'há $elapsed';
}

DueText _plain(String text) => (text: text, kind: DueTextKind.plain);

List<DueText> _withRelative(String text, String? relative) {
  return relative == null
      ? [_plain(text)]
      : [_plain('$text '), (text: relative, kind: DueTextKind.relative)];
}

String _hours(Task task) {
  final start = task.startTime;
  return start == null ? '${task.endTime}' : '$start–${task.endTime}';
}

String _dueMoment(Task task) {
  final day = '${task.dueDay.dayOfMonth}'.padLeft(2, '0');
  final month = '${task.dueDay.month}'.padLeft(2, '0');
  return task.hasNoTime ? '$day/$month' : '$day/$month ${task.endTime}';
}

// To the start or, when there is none, to the deadline.
String _distance(Task task, DateTime now) {
  final minutes = minutesUntil(startOf(task) ?? deadlineOf(task), now: now);
  if (minutes <= 0) {
    return 'agora';
  }
  if (minutes < Duration.minutesPerHour) {
    return 'em $minutes min';
  }
  return 'em ${lengthText(minutes)}';
}
