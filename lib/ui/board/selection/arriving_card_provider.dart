import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// The id of the task that a command made, until its card is on the screen: then
/// the card takes the focus. Null when no card is waited for.
///
/// Who asks for it selects the task first.
final NotifierProvider<ArrivingCardNotifier, String?> arrivingCardProvider =
    NotifierProvider(ArrivingCardNotifier.new);

/// Waits for one card at a time.
class ArrivingCardNotifier extends Notifier<String?> {
  /// Runs again, and so forgets the card, when the person goes on to something
  /// else: another day, another view, what opens over them, or another selected
  /// task. A new filter leaves none selected.
  @override
  String? build() {
    ref
      ..watch(openDayProvider)
      ..watch(viewProvider)
      ..watch(openLayerProvider)
      ..watch(selectedTaskProvider);
    return null;
  }

  /// Waits for the card of the task [id], which is the selected one.
  void expect(String id) => state = id;

  /// Waits for no card.
  void forget() => state = null;
}
