import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';

/// What the person may do to a routine.
final Provider<RoutineActions> routineActionsProvider = Provider(
  RoutineActions.new,
);
