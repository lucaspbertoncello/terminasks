import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../cursor/framed_card.dart';
import '../cursor/places_of.dart';
import '../tasks/tasks_in_a_row.dart';
import 'pump_cards.dart';
import 'pump_columns.dart';
import 'pump_day.dart';

/// Shows the whole app with three cards in the column of what is under way,
/// `task0` to `task2`, and `done0` in the last one. The cursor is around
/// [selected], when it is given.
Future<ProviderContainer> pumpCursor(
  WidgetTester tester, {
  String? selected,
  List<Override> overrides = const [],
}) async {
  final container = await pumpDay(
    tester,
    overrides: overrides,
    tasks: [
      ...tasksInARow(TaskStatus.doing, 3),
      ...tasksInARow(TaskStatus.done, 1, name: 'done'),
    ],
  );
  if (selected != null) {
    container.read(selectedTaskProvider.notifier).select(selected);
    await tester.pump();
  }
  return container;
}

/// Shows only the columns, with `task0` to `task2` to do and the cursor around
/// [selected], ready to be captured. The [cardBuilder] draws other cards.
Future<void> pumpCursorAlone(
  WidgetTester tester, {
  required String selected,
  Widget Function(Task task) cardBuilder = testCard,
}) {
  final columns = testColumns(tasks: tasksInARow(TaskStatus.todo, 3));
  return pumpBoardColumns(
    tester,
    MotionPlaces(
      child: testBoard(
        columns,
        cardBuilder: (task, {required isNarrow}) => MotionPlace(
          key: ValueKey(task.id),
          name: placeOfCard(task.id),
          child: cardBuilder(task),
        ),
        above: BoardCursor(columns: columns, selected: selected),
      ),
    ),
  );
}

/// The outside of the border of a cursor that is around the place of the card
/// [id], where the card may still be going to.
Rect borderAround(WidgetTester tester, String id) {
  return placesOf(tester).slotOf(placeOfCard(id))!.inflate(cursorGap);
}
