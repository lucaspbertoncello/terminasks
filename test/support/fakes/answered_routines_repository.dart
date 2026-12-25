import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

/// The routines in the database of the app, but for the readings that a test
/// answers.
final class _AnsweredRoutinesRepository extends RoutinesRepository {
  const _AnsweredRoutinesRepository(
    super._database, {
    required super.now,
    required this._watched,
    required this._parts,
  });

  final Stream<List<RoutinePart>> Function()? _watched;
  final Future<List<RoutinePart>> Function()? _parts;

  @override
  Stream<List<RoutinePart>> watchParts() {
    return _watched?.call() ?? super.watchParts();
  }

  @override
  Future<List<RoutinePart>> partsOf(String routineId) {
    return _parts?.call() ?? super.partsOf(routineId);
  }
}

/// Puts [watched] in the place of `watchParts`, and [parts] in the place of
/// `partsOf`. The one that is not given still comes from the database.
Override answeredRoutinesRepository({
  Stream<List<RoutinePart>> Function()? watched,
  Future<List<RoutinePart>> Function()? parts,
}) {
  return routinesRepositoryProvider.overrideWith(
    (ref) => _AnsweredRoutinesRepository(
      ref.watch(appDatabaseProvider),
      now: ref.watch(readNowProvider),
      watched: watched,
      parts: parts,
    ),
  );
}
