import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/actions/lands_on_board.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

/// Leaves nothing selected when the task that was just deleted, [id], was the
/// selected one and the board is not on screen. In any view, its card is not
/// waited for anymore.
void deselectDeleted(Ref ref, String id) {
  if (ref.read(arrivingCardProvider) == id) {
    ref.read(arrivingCardProvider.notifier).forget();
  }
  if (!landsOnBoard(ref) && ref.read(selectedTaskProvider) == id) {
    ref.read(selectedTaskProvider.notifier).clear();
  }
}
