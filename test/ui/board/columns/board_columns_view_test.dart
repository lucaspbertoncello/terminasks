import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/pump/pump_day.dart';

final Finder _note = find.byKey(const ValueKey('empty'));

final BoardFilter _onlyDoing = BoardFilter.empty.toggled(
  FilterFacet.status,
  TaskStatus.doing.code,
);

/// The columns on the screen.
List<TaskStatus> _columns() => [
  for (final status in TaskStatus.values)
    if (_column(status).evaluate().isNotEmpty) status,
];

Finder _column(TaskStatus status) {
  return find.byKey(ValueKey('column:${status.code}'));
}

/// The board of tasks that never come.
Future<void> _pumpLoading(
  WidgetTester tester, {
  BoardFilter filter = BoardFilter.empty,
}) async {
  final week = StreamController<List<Task>>();
  addTearDown(week.close);
  await pumpDay(
    tester,
    filter: filter,
    overrides: [watchedTasksRepository(answer: () => week.stream)],
  );
}

void main() {
  testWidgets('while it loads, the columns are empty and without a text, and '
      'there is no late one', (tester) async {
    await _pumpLoading(tester);

    expect(_columns(), [TaskStatus.todo, TaskStatus.doing, TaskStatus.done]);
    expect(_note, findsNothing);
  });

  testWidgets('while it loads, a column out of the filter does not show', (
    tester,
  ) async {
    await _pumpLoading(tester, filter: _onlyDoing);

    expect(_columns(), [TaskStatus.doing]);
  });

  for (final (name, filter) in [
    ('no filter', BoardFilter.empty),
    ('a single status chosen', _onlyDoing),
  ]) {
    testWidgets('a reading that failed is told in the three columns, with '
        '$name', (tester) async {
      await pumpDay(
        tester,
        filter: filter,
        overrides: [
          watchedTasksRepository(answer: () => throw Exception('locked')),
        ],
      );

      expect(_columns(), [TaskStatus.todo, TaskStatus.doing, TaskStatus.done]);
      for (final status in _columns()) {
        expect(
          find.descendant(
            of: _column(status),
            matching: find.textContaining(readFailureText),
          ),
          findsOneWidget,
        );
      }
    });
  }

  for (final (name, filter) in [
    ('for lack of tasks', BoardFilter.empty),
    ('by the filter', BoardFilter.empty.withText('xyz')),
  ]) {
    testWidgets('each column that is empty $name says so', (tester) async {
      await pumpDay(tester, filter: filter);

      for (final status in [
        TaskStatus.todo,
        TaskStatus.doing,
        TaskStatus.done,
      ]) {
        final text = emptyColumnText(status, isFiltered: filter.isActive);
        expect(
          find.descendant(
            of: _column(status),
            matching: find.textContaining(text),
          ),
          findsOneWidget,
        );
      }
    });
  }
}
