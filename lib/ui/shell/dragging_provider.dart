import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

/// Whether something is dragged: a card of the board, a block of the agenda, or
/// the size of its hours and days.
///
/// Whatever has to wait for a drag to end reads it, and not each drag: the keys,
/// the tooltips, the change of the view and the turn of the day.
final Provider<bool> draggingProvider = Provider((ref) {
  return ref.watch(cardDragProvider.select((drag) => drag != null)) ||
      ref.watch(agendaDragProvider.select((drag) => drag != null)) ||
      ref.watch(agendaResizeProvider);
});
