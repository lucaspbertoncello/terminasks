import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// Where the agenda shows a task.
sealed class AgendaSpot {
  /// The task that is there.
  Task get task;

  /// What became of the task, or null while it is a common one.
  AgendaOutcome? get outcome;
}

/// Over the hours of a day.
final class HoursSpot implements AgendaSpot {
  /// The place of [block].
  const HoursSpot(this.block);

  /// The task and its hours.
  final AgendaBlock block;

  @override
  Task get task => block.task;

  @override
  AgendaOutcome? get outcome => block.outcome;
}

/// In one of the strips above the hours.
final class StripSpot implements AgendaSpot {
  /// The place of [chip].
  const StripSpot(this.chip, {required this.isLate});

  /// The task and what became of it.
  final AgendaChip chip;

  /// Whether it is the strip of the late ones.
  final bool isLate;

  @override
  Task get task => chip.task;

  @override
  AgendaOutcome? get outcome => chip.outcome;
}
