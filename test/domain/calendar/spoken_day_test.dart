import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

final Day _thursday = Day(2026, 12, 24);

void main() {
  test('a tab says the day, what is open and what is late', () {
    expect(
      dayTabLabel(_thursday, (openCount: 9, lateCount: 2)),
      'quinta-feira, 24 de dezembro, 9 em aberto, 2 atrasadas',
    );
  });

  test('one late task is said in the singular', () {
    expect(
      dayTabLabel(_thursday, (openCount: 1, lateCount: 1)),
      'quinta-feira, 24 de dezembro, 1 em aberto, 1 atrasada',
    );
  });

  test('with nothing late, a tab says only what is open', () {
    expect(
      dayTabLabel(_thursday, (openCount: 3, lateCount: 0)),
      'quinta-feira, 24 de dezembro, 3 em aberto',
    );
  });

  test('with nothing open, a tab says only the day', () {
    expect(dayTabLabel(_thursday, null), 'quinta-feira, 24 de dezembro');
    expect(
      dayTabLabel(_thursday, (openCount: 0, lateCount: 0)),
      'quinta-feira, 24 de dezembro',
    );
  });

  test('the open date is said with its year, and when it is today', () {
    expect(
      openDateLabel(_thursday, isToday: true),
      'quinta-feira, 24 de dezembro de 2026, hoje',
    );
    expect(
      openDateLabel(Day(2027, 1, 3), isToday: false),
      'domingo, 3 de janeiro de 2027',
    );
  });

  test('the progress says what is done and what is under way', () {
    final tasks = [
      for (var i = 0; i < 12; i++)
        sampleTask(id: '$i').copyWith(
          status: switch (i) {
            < 3 => TaskStatus.done,
            < 5 => TaskStatus.doing,
            _ => TaskStatus.todo,
          },
        ),
    ];

    expect(
      progressLabel(DayProgress(tasks)),
      '3 feitas e 2 em progresso, de 12',
    );
  });
}
