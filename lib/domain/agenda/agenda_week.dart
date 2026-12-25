import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What the agenda shows of one week. It does not change.
final class AgendaWeek {
  /// Creates the week with a copy of the [days].
  AgendaWeek({required List<AgendaDay> days, required this.firstHour})
    : days = List.unmodifiable(days);

  /// The seven days, from Monday.
  final List<AgendaDay> days;

  /// The hour where the hours of every day start.
  final int firstHour;

  /// Whether some day has a task that may be done at any time.
  bool get hasAnyTime => days.any((day) => day.anyTime.isNotEmpty);

  /// Whether some day has a late task.
  bool get hasLate => days.any((day) => day.late.isNotEmpty);

  /// The task [id] when it has a block in this week, or null.
  Task? blockOf(String id) => _blockWith(id)?.task;

  /// The tasks of the seven days, day by day. A late one may come twice: in its
  /// strip and with a plate in the hours.
  Iterable<Task> get tasks sync* {
    for (final day in days) {
      yield* day.blocks.map((block) => block.task);
      yield* day.anyTime.map((chip) => chip.task);
      yield* day.late;
    }
  }

  /// The task [id] when this week shows it, in the hours or in a strip, or null.
  Task? taskOf(String id) => tasks.where((task) => task.id == id).firstOrNull;

  /// Whether the task [id] has a block or an item in a strip of this week.
  bool has(String id) => taskOf(id) != null;

  /// This week with the block of the task [id] on [day], one of the seven, at
  /// [span], over the whole width of that day.
  ///
  /// The other blocks, the strips and the first hour stay as they are.
  AgendaWeek moving(String id, {required Day day, required DaySpan span}) {
    final block = _blockWith(id);
    if (block == null) {
      return this;
    }
    final AgendaBlock moved = (
      task: block.task,
      span: span,
      share: wholeDay,
      outcome: block.outcome,
      isMoving: true,
    );
    return AgendaWeek(
      firstHour: firstHour,
      days: [
        for (final other in days)
          AgendaDay(
            day: other.day,
            blocks: [
              for (final kept in other.blocks)
                if (kept.task.id != id) kept,
              if (other.day == day) moved,
            ],
            anyTime: other.anyTime,
            late: other.late,
          ),
      ],
    );
  }

  AgendaBlock? _blockWith(String id) {
    for (final day in days) {
      for (final block in day.blocks) {
        if (block.task.id == id) {
          return block;
        }
      }
    }
    return null;
  }
}
