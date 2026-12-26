import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What is open above the board, or null when nothing is.
final NotifierProvider<OpenLayerNotifier, BoardLayer?> openLayerProvider =
    NotifierProvider(OpenLayerNotifier.new);

/// Opens and closes the layers. All are heard, but for the calendar.
class OpenLayerNotifier extends Notifier<BoardLayer?> {
  @override
  BoardLayer? build() => null;

  /// Opens [layer] in place of the one that was open.
  ///
  /// The list of a filter closes: it would show over the layer. While the day
  /// turns on the screen no form of a task opens, whoever asks for it.
  void open(BoardLayer layer) {
    if (layer is TaskFormLayer && ref.read(dayTurningProvider)) {
      return;
    }
    ref.read(openFacetProvider.notifier).close();
    state = layer;
    _play(AppSound.open, layer);
  }

  /// Leaves nothing above the board: the person closed it, or gave up.
  void close() {
    final closed = state;
    state = null;
    _play(AppSound.close, closed);
  }

  /// Leaves nothing above the board, without a sound: it did what it was for,
  /// or something else took its place, and that is what is heard.
  void finish() => state = null;

  void _play(AppSound sound, BoardLayer? layer) {
    if (layer != null && layer is! MonthCalendarLayer) {
      ref.read(playSoundProvider)(sound);
    }
  }
}
