import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

/// What is open above the board, or null when nothing is.
final NotifierProvider<OpenLayerNotifier, BoardLayer?> openLayerProvider =
    NotifierProvider(OpenLayerNotifier.new);

/// Opens and closes the layers.
class OpenLayerNotifier extends Notifier<BoardLayer?> {
  @override
  BoardLayer? build() => null;

  /// Opens [layer] in place of the one that was open.
  ///
  /// The list of a filter closes: it would show over the layer. While the day
  /// turns on the screen no form of a task opens, whoever asks for it.
  void open(BoardLayer layer) {
    if (layer is TaskFormLayer && ref.read(dayTurnProvider)) {
      return;
    }
    ref.read(openFacetProvider.notifier).close();
    state = layer;
  }

  /// Leaves nothing above the board.
  void close() => state = null;
}
