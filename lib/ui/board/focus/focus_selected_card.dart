import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';

/// Gives the focus to the card of the selected task, when one is on the screen:
/// what closes over the board gives it back so.
void focusSelectedCard(WidgetRef ref) {
  if (ref.read(selectedCardProvider) case final task?) {
    giveFocus(ref.read(cardFocusProvider(task.id)));
  }
}
