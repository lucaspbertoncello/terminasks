import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';
import 'package:terminasks/ui/agenda/item/agenda_item.dart';

/// Writes down the task of each item of the agenda that is built from now on,
/// for the first time too, until the test ends.
List<String> watchAgendaItems() {
  final built = <String>[];
  debugOnRebuildDirtyWidget = (element, _) {
    final widget = element.widget;
    if (widget is AgendaItem) {
      built.add(widget.spot.task.id);
    } else if (widget is AgendaPane) {
      built.add('the whole agenda');
    }
  };
  addTearDown(() => debugOnRebuildDirtyWidget = null);
  return built;
}
