import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/drag/card_drag_layer.dart';
import 'package:terminasks/ui/board/motion/card_flights_layer.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/routine_scene.dart';
import '../look/today_scene.dart';
import '../oracle/measured_moment.dart';
import '../pixels/capture_pixels.dart';
import '../tasks/sample_task.dart';
import 'pump_themed.dart';

/// The card of [task], in a column that is not narrow, at the moment at which
/// today's app was measured. It does nothing, unless it is told what.
///
/// As on the board, it has nowhere to go when it is done or was skipped.
TaskCard testCard(
  Task task, {
  Category? category,
  bool isNarrow = false,
  bool isLifted = false,
  int boxPops = 0,
  VoidCallback onToggle = _ignore,
  VoidCallback? onMoveOn = _ignore,
  VoidCallback onSelect = _ignore,
  VoidCallback onTap = _ignore,
  VoidCallback onEdit = _ignore,
  VoidCallback onOpenNote = _ignore,
  void Function(PointerDownEvent press)? onGrab,
  FocusNode? focusNode,
  Key? key,
}) {
  final isSkipped = dueKind(task, now: measuredMoment) == DueKind.skipped;
  return TaskCard(
    task: task,
    category: category,
    now: measuredMoment,
    isNarrow: isNarrow,
    isLifted: isLifted,
    boxPops: boxPops,
    onToggle: onToggle,
    onMoveOn: isSkipped || task.status.next == null ? null : onMoveOn,
    onSelect: onSelect,
    onTap: onTap,
    onEdit: onEdit,
    onOpenNote: onOpenNote,
    onGrab: onGrab,
    focusNode: focusNode,
    key: key,
  );
}

/// A card of the task `t1` that writes down in [done] what it asks for:
/// `toggle`, `move`, `select`, `edit` or `note`.
TaskCard recordingCard(List<String> done, {FocusNode? focus}) {
  return testCard(
    sampleTask(),
    onToggle: () => done.add('toggle'),
    onMoveOn: () => done.add('move'),
    onSelect: () => done.add('select'),
    onEdit: () => done.add('edit'),
    onOpenNote: () => done.add('note'),
    focusNode: focus,
  );
}

/// The card of the task [id] of [todayScene], with its category.
TaskCard measuredCard(String id, {bool isNarrow = false}) {
  final TodayScene(:categories, :tasks, :crowd) = todayScene();
  return _cardAmong([...tasks, ...crowd], categories, id, isNarrow: isNarrow);
}

/// The card of the task [id] in the week of [routineScene], with its category:
/// a saved one, or a day of a routine that nobody touched.
TaskCard measuredRoutineCard(String id, {bool isNarrow = false}) {
  final scene = routineScene();
  final week = tasksOfScene(scene, Day.of(scene.now));
  return _cardAmong(week, scene.categories, id, isNarrow: isNarrow);
}

TaskCard _cardAmong(
  List<Task> tasks,
  List<Category> categories,
  String id, {
  required bool isNarrow,
}) {
  final task = tasks.singleWhere((task) => task.id == id);
  return testCard(
    task,
    category: categories
        .where((category) => category.id == task.categoryId)
        .firstOrNull,
    isNarrow: isNarrow,
  );
}

/// The card of the task [id], or the part of it called [part]. The copy of one
/// that flies or is dragged is not it: see `flyingCopy` and `draggedCopy`.
Finder cardPart(String id, [String? part]) {
  final key = ValueKey('card:$id');
  final card = find.byElementPredicate(
    (element) =>
        element.widget.key == key &&
        element.findAncestorWidgetOfExactType<CardFlightsLayer>() == null &&
        element.findAncestorWidgetOfExactType<CardDragLayer>() == null,
    description: 'the card of $id',
  );
  return part == null
      ? card
      : find.descendant(of: card, matching: find.byKey(ValueKey(part)));
}

/// Shows [cards] one below the other in the corner of the screen, [width] wide
/// and 10 px apart, ready to be captured.
Future<void> pumpCards(
  WidgetTester tester,
  List<Widget> cards, {
  double width = 434,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: cards,
            ),
          ),
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}

void _ignore() {}
