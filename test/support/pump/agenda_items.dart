import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_chip.dart';

import '../look/agenda_state.dart';

/// What the pane of the agenda is given to draw its blocks and its chips.
typedef AgendaItems = ({
  Widget Function(AgendaBlock block) block,
  Widget Function(AgendaChip chip, {required bool isLate}) chip,
});

/// The blocks, chips and plates of the app for [state], with the task of id
/// [selected].
AgendaItems agendaItemsOf(AgendaState state, {String? selected}) {
  final now = state.scene.now;
  return (
    block: (block) {
      final task = block.task;
      final category = categoryOfTask(state, task);
      if (block.outcome case final outcome?) {
        return AgendaPlate(
          task: task,
          category: category,
          now: now,
          outcome: outcome,
          span: block.span,
          isSelected: task.id == selected,
          onOpen: () {},
        );
      }
      return AgendaTaskBlock(
        block: block,
        category: category,
        now: now,
        isSelected: task.id == selected,
        onToggle: () {},
        onOpen: () {},
      );
    },
    chip: (chip, {required isLate}) {
      final task = chip.task;
      final category = categoryOfTask(state, task);
      if (chip.outcome case final outcome?) {
        return AgendaPlate(
          task: task,
          category: category,
          now: now,
          outcome: outcome,
          span: null,
          isSelected: task.id == selected,
          onOpen: () {},
        );
      }
      return AgendaTaskChip(
        task: task,
        category: category,
        now: now,
        isLate: isLate,
        isSelected: task.id == selected,
        onToggle: () {},
        onOpen: () {},
      );
    },
  );
}

/// The category that [task] has in [state], or null.
Category? categoryOfTask(AgendaState state, Task task) {
  return state.scene.categories
      .where((category) => category.id == task.categoryId)
      .firstOrNull;
}
