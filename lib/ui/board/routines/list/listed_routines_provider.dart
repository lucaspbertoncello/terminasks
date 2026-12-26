import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

/// The routines that did not end, as their list shows them today.
final Provider<List<ListedRoutine>> listedRoutinesProvider = Provider(
  (ref) => listedRoutines(
    ref.watch(routinePartsProvider).value ?? const [],
    today: ref.watch(todayProvider),
  ),
);
