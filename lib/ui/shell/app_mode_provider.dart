import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';

/// The mode of the app: the one of a card or of a block of the agenda that is
/// dragged, or else of what is open over the board. The small lists, as the
/// calendar, and the question at the foot do not change it: with them or
/// without, it is the one of the panel of the notes while it is open.
final Provider<AppMode> appModeProvider = Provider((ref) {
  // Not whatever is dragged: to change the size of the agenda is not to move.
  if (ref.watch(cardDragProvider.select((drag) => drag != null)) ||
      ref.watch(agendaDragProvider.select((drag) => drag != null))) {
    return AppMode.move;
  }
  return switch (ref.watch(openLayerProvider)) {
    TaskFormLayer() ||
    CategoriesLayer() ||
    RoutineListLayer() ||
    BackupsLayer() => AppMode.insert,
    HelpLayer() => AppMode.help,
    CommandLineLayer() => AppMode.command,
    MonthCalendarLayer() || DeleteQuestionLayer() || null =>
      ref.watch(notesPanelProvider.select((panel) => panel.isOpen))
          ? AppMode.insert
          : AppMode.normal,
  };
});
