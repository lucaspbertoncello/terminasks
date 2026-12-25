import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/item/agenda_item.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';

import '../look/agenda_state.dart';

/// What the pane of the agenda is given to draw its blocks and its chips.
typedef AgendaItems = ({
  Widget Function(AgendaBlock block) block,
  Widget Function(AgendaChip chip, {required bool isLate}) chip,
});

/// The blocks, chips and plates of the app for [state], with the task of id
/// [selected].
AgendaItems agendaItemsOf(AgendaState state, {String? selected}) {
  AgendaItem itemIn(AgendaSpot spot) {
    return AgendaItem(
      spot: spot,
      category: categoryOfTask(state, spot.task),
      now: state.scene.now,
      isSelected: spot.task.id == selected,
      onToggle: () {},
      onOpen: () {},
    );
  }

  return (
    block: (block) => itemIn(HoursSpot(block)),
    chip: (chip, {required isLate}) => itemIn(StripSpot(chip, isLate: isLate)),
  );
}

/// The category that [task] has in [state], or null.
Category? categoryOfTask(AgendaState state, Task task) {
  return state.scene.categories
      .where((category) => category.id == task.categoryId)
      .firstOrNull;
}
