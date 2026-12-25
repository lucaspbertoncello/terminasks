import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/domain/routines/routine_part.dart';

/// The parts of every routine, now and after each change.
final StreamProvider<List<RoutinePart>> routinePartsProvider = StreamProvider(
  (ref) => ref.watch(routinesRepositoryProvider).watchParts(),
);
