import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// A task of the strip of any time. The `outcome` is null when it is a common
/// item, and not only what became of the task.
typedef AgendaChip = ({Task task, AgendaOutcome? outcome});

/// What the agenda shows of one day. It does not change.
final class AgendaDay {
  /// Creates the day with copies of the lists.
  AgendaDay({
    required this.day,
    required List<AgendaBlock> blocks,
    required List<AgendaChip> anyTime,
    required List<Task> late,
  }) : blocks = List.unmodifiable(blocks),
       anyTime = List.unmodifiable(anyTime),
       late = List.unmodifiable(late);

  /// The day of the calendar.
  final Day day;

  /// The ones over the hours, by the hour. The one that moves goes last, to be
  /// drawn over the others.
  final List<AgendaBlock> blocks;

  /// The ones that may be done at any time, in their order.
  final List<AgendaChip> anyTime;

  /// The late ones, the oldest deadline first.
  final List<Task> late;
}
