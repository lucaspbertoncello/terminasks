import 'dart:math';

import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/task_deadline.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

const Duration _burnWithoutStart = Duration(minutes: usualBlockMinutes);

/// The fuse of an extreme task, which burns on its day from the start of the
/// task to its deadline.
final class Fuse {
  const Fuse._({
    required this.left,
    required this.isLit,
    required this.isOver,
    required this.text,
    required this.spoken,
  });

  factory Fuse._burning(Task task, DateTime now, int secondsLeft) {
    final deadline = deadlineOf(task);
    final start = startOf(task) ?? deadline.subtract(_burnWithoutStart);
    final span = deadline.difference(start).inMicroseconds;
    final left = deadline.difference(now).inMicroseconds;
    return Fuse._(
      left: span > 0 ? min(1, left / span) : 1,
      isLit: true,
      isOver: false,
      text: 'T−${_clock(secondsLeft)}',
      spoken: _spokenMinutes(minutesUntil(deadline, now: now)),
    );
  }

  factory Fuse._over(int secondsPast) {
    return Fuse._(
      left: 0,
      isLit: false,
      isOver: true,
      text: 'T+${_clock(secondsPast)}',
      spoken: 'Prazo estourado.',
    );
  }

  static const Fuse _ofDayToCome = Fuse._(
    left: 1,
    isLit: false,
    isOver: false,
    text: null,
    spoken: '',
  );

  /// The fuse of [task] at [now], or null when it has none: only an extreme
  /// that is open, with no delay, of today or of a day to come has one.
  static Fuse? of(Task task, {required DateTime now}) {
    final today = Day.of(now);
    if (task.priority != TaskPriority.extreme ||
        task.status == TaskStatus.done ||
        task.lateFromDay != null ||
        task.day.isBefore(today)) {
      return null;
    }
    if (task.day.isAfter(today)) {
      return _ofDayToCome;
    }
    final left = deadlineOf(task).difference(now);
    // Duration.inSeconds cuts, and the count goes to the closest second.
    final seconds = (left.inMicroseconds / Duration.microsecondsPerSecond)
        .round();
    return seconds > 0
        ? Fuse._burning(task, now, seconds)
        : Fuse._over(-seconds);
  }

  /// How much of it is left, from 1, whole, to 0, burnt.
  final double left;

  /// Whether it is burning.
  final bool isLit;

  /// Whether the deadline has come.
  final bool isOver;

  /// The count to the deadline, as `T−00:24:00`, or past it, as `T+00:05:31`;
  /// null when the day of the task is still to come.
  final String? text;

  /// What is read aloud of the count, as `Faltam 24 min.`; empty when there is
  /// no count.
  final String spoken;
}

String _spokenMinutes(int minutes) {
  return minutes == 1 ? 'Falta 1 min.' : 'Faltam $minutes min.';
}

String _clock(int seconds) {
  final time = Duration(seconds: seconds);
  return [
    time.inHours,
    time.inMinutes.remainder(Duration.minutesPerHour),
    seconds.remainder(Duration.secondsPerMinute),
  ].map((part) => '$part'.padLeft(2, '0')).join(':');
}
