import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_chip.dart';

import '../oracle/measured_moment.dart';
import '../tasks/sample_task.dart';

/// A task of 24/12/2026 from 14:00 to 15:00, with no category: each test
/// changes what it is about.
Task bread() {
  return sampleTask().copyWith(
    title: 'Comprar pão',
    startTime: () => ClockTime(14, 0),
    endTime: ClockTime(15, 0),
  );
}

/// The category of the samples that have one.
final Category house = Category(
  id: 'c1',
  name: 'casa',
  color: CategoryColor.violet,
);

/// The block of [task], or of [bread], which writes down in [calls] what it asks
/// for: `open`, `toggle`, `grab` or `stretch`.
AgendaTaskBlock sampleBlock({
  Task? task,
  Category? category,
  bool isSelected = false,
  bool isMoving = false,
  bool isPopping = false,
  FocusNode? focusNode,
  List<String>? calls,
}) {
  final shown = task ?? bread();
  return AgendaTaskBlock(
    block: (
      task: shown,
      span: spanOf(shown),
      share: wholeDay,
      outcome: null,
      isMoving: isMoving,
    ),
    category: category,
    now: measuredMoment,
    isSelected: isSelected,
    isPopping: isPopping,
    focusNode: focusNode,
    onToggle: () => calls?.add('toggle'),
    onOpen: () => calls?.add('open'),
    onGrab: (_, {required isStretching}) {
      calls?.add(isStretching ? 'stretch' : 'grab');
    },
  );
}

/// The chip of [task], or of [bread], which writes down in [calls] what it asks
/// for: `open` or `toggle`.
AgendaTaskChip sampleChip({
  Task? task,
  Category? category,
  bool isLate = false,
  bool isSelected = false,
  bool isPopping = false,
  FocusNode? focusNode,
  List<String>? calls,
}) {
  return AgendaTaskChip(
    task: task ?? bread(),
    category: category,
    now: measuredMoment,
    isLate: isLate,
    isSelected: isSelected,
    isPopping: isPopping,
    focusNode: focusNode,
    onToggle: () => calls?.add('toggle'),
    onOpen: () => calls?.add('open'),
  );
}

/// The plate of [bread] that tells [outcome]: of the hours when [span] is given,
/// and of a strip without it.
AgendaPlate samplePlate({
  AgendaOutcome outcome = AgendaOutcome.done,
  DaySpan? span,
  bool isSelected = false,
  FocusNode? focusNode,
  List<String>? calls,
}) {
  return AgendaPlate(
    task: bread(),
    category: null,
    now: measuredMoment,
    outcome: outcome,
    span: span,
    isSelected: isSelected,
    focusNode: focusNode,
    onOpen: () => calls?.add('open'),
  );
}
