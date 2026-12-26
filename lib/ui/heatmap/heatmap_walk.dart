import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_moves.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_focus_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// Takes the person from day to day of the heatmap, by the keys that go from
/// card to card in the other views.
class HeatmapWalk {
  /// Creates the walk over the providers of the app.
  const HeatmapWalk(this._ref);

  final Ref _ref;

  /// Opens the day that is one [move] away from the open one, which may already
  /// be of another year than the map: a day down or up, a week to the sides.
  /// The days get the focus.
  ///
  /// Where there is no day to go to, it is only heard. The first and the last
  /// card have no day.
  void walk(CursorMove move) {
    final there = _from(_ref.read(openDayProvider), move);
    if (there == null) {
      _ref.read(playSoundProvider)(AppSound.tick);
      return;
    }
    _ref.read(openDayProvider.notifier).open(there);
    final days = _ref.read(heatmapFocusProvider);
    // Without a parent the map is still to be read, and the focus would come
    // with it, from wherever it was by then.
    if (days.parent != null) {
      days.requestFocus();
    }
  }

  Day? _from(Day day, CursorMove move) => switch (move) {
    CursorMove.down => heatMove(day, rows: 1),
    CursorMove.up => heatMove(day, rows: -1),
    CursorMove.left => heatMove(day, columns: -1),
    CursorMove.right => heatMove(day, columns: 1),
    CursorMove.first || CursorMove.last => null,
  };
}
