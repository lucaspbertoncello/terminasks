import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

/// Saves the routines that have [parts], each one at the moment that [now]
/// gives.
Future<void> saveParts(
  AppDatabase database,
  Iterable<RoutinePart> parts, {
  required DateTime Function() now,
}) async {
  final routines = RoutinesRepository(database, now: now);
  for (final id in {for (final part in parts) part.routineId}) {
    final ofRoutine = parts.where((part) => part.routineId == id).toList();
    await routines.apply(RoutineChange(routineId: id, parts: ofRoutine));
  }
}
