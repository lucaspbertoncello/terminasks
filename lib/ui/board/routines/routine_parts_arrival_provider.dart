import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

/// Whether the parts of the routines came or failed, and nothing else of them:
/// one that changes is no news here.
///
/// Every view from which the form of a task opens waits for them, because the
/// form of a routine needs them.
final Provider<AsyncValue<void>> routinePartsArrivalProvider = Provider(
  (ref) => ref.watch(routinePartsProvider).whenData((_) {}),
);
