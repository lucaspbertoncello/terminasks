import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// A task over the hours of a day. The `outcome` is null while the day is not
/// over.
typedef AgendaBlock = ({
  Task task,
  DaySpan span,
  LaneShare share,
  AgendaOutcome? outcome,
  bool isMoving,
});
