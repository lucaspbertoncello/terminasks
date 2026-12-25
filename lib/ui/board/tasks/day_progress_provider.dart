import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

/// How far the open day is, whatever the filter shows: at zero while it loads
/// and when the reading fails.
final Provider<DayProgress> dayProgressProvider = Provider(
  (ref) => DayProgress(ref.watch(dayTasksProvider).value ?? const []),
);
