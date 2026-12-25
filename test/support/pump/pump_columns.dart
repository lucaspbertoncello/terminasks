import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/today_scene.dart';
import '../pixels/capture_pixels.dart';
import 'pump_cards.dart';
import 'pump_themed.dart';

/// The column of [status].
Finder columnOf(TaskStatus status) {
  return find.byKey(ValueKey('column:${status.code}'));
}

/// The columns of the day of [todayScene] with [tasks], or else with the tasks
/// of the scene, as [filter] leaves them.
List<BoardColumn> testColumns({
  List<Task>? tasks,
  BoardFilter filter = BoardFilter.empty,
}) {
  final scene = todayScene();
  return boardColumns(
    (tasks ?? scene.tasks).where((task) => task.day == Day.of(scene.now)),
    filter,
    categoryIds: categoryIds(scene.categories),
  );
}

/// A board of [columns] with real cards, which have the categories of
/// [todayScene].
BoardColumns testBoard(
  List<BoardColumn> columns, {
  bool isFiltered = false,
  String? Function(TaskStatus status)? emptyText,
  Widget Function(Task task, {required bool isNarrow})? cardBuilder,
  Widget? above,
}) {
  final categories = todayScene().categories;
  return BoardColumns(
    columns: columns,
    emptyText:
        emptyText ??
        (status) => emptyColumnText(status, isFiltered: isFiltered),
    cardBuilder:
        cardBuilder ??
        (task, {required isNarrow}) => testCard(
          task,
          category: categories
              .where((category) => category.id == task.categoryId)
              .firstOrNull,
          isNarrow: isNarrow,
          key: ValueKey(task.id),
        ),
    above: above,
  );
}

/// Shows [board] in the corner of a screen of [physicalSize], which it fills,
/// ready to be captured.
Future<void> pumpBoardColumns(
  WidgetTester tester,
  Widget board, {
  Size physicalSize = const Size(1920, 833),
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(color: clayPalette(Tone.dark).bg, child: board),
    ),
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
  );
}
