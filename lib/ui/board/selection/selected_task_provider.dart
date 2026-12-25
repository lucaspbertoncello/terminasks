import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

/// The id of the selected task, or null when none is.
///
/// It stays when another day opens, so the task may not be on screen: what acts
/// on the selection reads `selectedCardProvider`.
final NotifierProvider<SelectedTaskNotifier, String?> selectedTaskProvider =
    NotifierProvider(SelectedTaskNotifier.new);

/// Selects one task at a time.
class SelectedTaskNotifier extends Notifier<String?> {
  /// Runs again, and so lets the task go, each time the filter changes.
  @override
  String? build() {
    ref.watch(boardFilterProvider);
    return null;
  }

  /// Selects the task with this [id].
  void select(String id) => state = id;

  /// Leaves no task selected.
  void clear() => state = null;
}
