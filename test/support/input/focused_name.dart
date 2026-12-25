import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_hour_item.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

/// How the screen reader begins what it says of what has the focus, up to the
/// first comma or full stop: a button, or an item in the hours of the agenda.
/// Null when it is on neither.
String? focusedName() {
  final focused = FocusManager.instance.primaryFocus?.context;
  final said =
      focused?.findAncestorWidgetOfExactType<Pressable>()?.semanticLabel ??
      focused?.findAncestorWidgetOfExactType<AgendaHourItem>()?.semanticLabel;
  return said?.split(RegExp('[.,]')).first;
}
