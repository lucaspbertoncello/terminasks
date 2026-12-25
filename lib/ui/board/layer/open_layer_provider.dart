import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

/// What is open above the board, or null when nothing is.
final NotifierProvider<OpenLayerNotifier, BoardLayer?> openLayerProvider =
    NotifierProvider(OpenLayerNotifier.new);

/// Opens and closes the layers.
class OpenLayerNotifier extends Notifier<BoardLayer?> {
  @override
  BoardLayer? build() => null;

  /// Opens [layer] in place of the one that was open.
  void open(BoardLayer layer) => state = layer;

  /// Leaves nothing above the board.
  void close() => state = null;
}
