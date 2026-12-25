import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How many times the box of each task popped, by the id of the task. One that
/// never did is not here.
final NotifierProvider<BoxPopsNotifier, Map<String, int>> boxPopsProvider =
    NotifierProvider(BoxPopsNotifier.new);

/// Makes the box of a card pop, when the card lands among what is done.
class BoxPopsNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  /// Makes the box of the task [id] pop.
  void pop(String id) => state = {...state, id: (state[id] ?? 0) + 1};
}
