import 'dart:math';

import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// How many cells the bar of the progress has.
const int progressBarCells = 18;

const int _fullPercent = 100;

/// How far a day is: a done task counts whole, and one under way counts half.
final class DayProgress {
  /// Counts [tasks], all the ones of the day.
  factory DayProgress(Iterable<Task> tasks) {
    int countOf(TaskStatus status) =>
        tasks.where((task) => task.status == status).length;

    return DayProgress._(
      total: tasks.length,
      done: countOf(TaskStatus.done),
      doing: countOf(TaskStatus.doing),
    );
  }

  const DayProgress._({
    required this.total,
    required this.done,
    required this.doing,
  });

  /// How many tasks the day has.
  final int total;

  /// How many are done.
  final int done;

  /// How many are under way.
  final int doing;

  /// How many are not done, the ones under way included.
  int get open => total - done;

  /// The progress from 0 to 100, which only a day with everything done reaches.
  int get percent {
    if (total > 0 && done == total) {
      return _fullPercent;
    }
    return min(_fullPercent - 1, (_ratio * _fullPercent).round());
  }

  /// How many of the [progressBarCells] the done tasks fill.
  int get doneCells =>
      total == 0 ? 0 : (progressBarCells * (done / total)).round();

  /// Up to which cell the tasks under way take the bar: [doneCells] when there
  /// is none, and at least one more when there is any, stopping at the last
  /// cell.
  int get reachedCells {
    if (doing == 0) {
      return doneCells;
    }
    final reached = max(doneCells + 1, (progressBarCells * _ratio).round());
    return min(progressBarCells, reached);
  }

  double get _ratio => total == 0 ? 0 : (done + doing / 2) / total;

  @override
  bool operator ==(Object other) =>
      other is DayProgress &&
      other.total == total &&
      other.done == done &&
      other.doing == doing;

  @override
  int get hashCode => Object.hash(total, done, doing);

  @override
  String toString() => 'DayProgress(total: $total, done: $done, doing: $doing)';
}
