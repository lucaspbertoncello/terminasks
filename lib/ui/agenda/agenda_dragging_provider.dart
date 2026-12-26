import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';

/// Whether something of the agenda is dragged: a block, or the size of its hours
/// and days. There is one at a time, and each of the two hands asks for both.
///
/// Whoever is not of the agenda reads `draggingProvider`, which has it too.
final Provider<bool> agendaDraggingProvider = Provider((ref) {
  return ref.watch(agendaDragProvider.select((drag) => drag != null)) ||
      ref.watch(agendaResizeProvider);
});
