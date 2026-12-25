import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_view.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';

/// Where the agenda has the item that [focus] is of, or whose box it is of.
/// Null when it is of something else.
AgendaSpot? agendaSpotOf(FocusNode? focus) {
  final inside = focus?.context;
  final item = inside == null ? null : AgendaItemView.around(inside);
  return switch (item?.widget) {
    AgendaItemView(:final spot) => spot,
    _ => null,
  };
}
