import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_moves.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _monday = Day(2026, 12, 21);
final Day _wednesday = Day(2026, 12, 23);

Task _at(String id, Day day, int hour) => sampleTask(id: id).copyWith(
  day: day,
  dueDay: day,
  startTime: () => ClockTime(hour, 0),
  endTime: ClockTime(hour + 1, 0),
);

AgendaWeek _week(List<Task> tasks, {Day? today}) =>
    agendaWeek(tasks, openDay: _today, today: today ?? _today);

/// Three blocks on Monday, none on Tuesday and two on Wednesday.
final List<Task> _tasks = [
  _at('m1', _monday, 8),
  _at('m2', _monday, 10),
  _at('m3', _monday, 15),
  _at('w1', _wednesday, 9),
  _at('w2', _wednesday, 16),
  sampleTask(id: 'chip').copyWith(hasNoTime: true),
];

void main() {
  for (final (from, move, to) in const [
    ('m1', CursorMove.down, 'm2'),
    ('m2', CursorMove.up, 'm1'),
    ('m1', CursorMove.up, null),
    ('m3', CursorMove.down, null),
    ('m2', CursorMove.first, 'm1'),
    ('m2', CursorMove.last, 'm3'),
    ('m1', CursorMove.first, null),
    ('m3', CursorMove.last, null),
    ('w2', CursorMove.first, 'w1'),
    ('m1', CursorMove.right, 'w1'),
    ('m3', CursorMove.right, 'w2'),
    ('w2', CursorMove.left, 'm3'),
    ('w1', CursorMove.left, 'm1'),
    ('m2', CursorMove.left, null),
    ('w1', CursorMove.right, null),
  ]) {
    test('from $from, ${move.name} goes to $to', () {
      expect(moveInAgenda(_week(_tasks), from, move), to);
    });
  }

  test('between two equally near, the first one is taken', () {
    final week = _week([
      _at('m', _monday, 10),
      _at('w1', _wednesday, 9),
      _at('w2', _wednesday, 11),
    ]);

    expect(moveInAgenda(week, 'm', CursorMove.right), 'w1');
  });

  test('to the side, the near one is told by the start, not by the end', () {
    final week = _week([
      _at('m', _monday, 10),
      _at('w1', _wednesday, 6).copyWith(endTime: ClockTime(10, 45)),
      _at(
        'w2',
        _wednesday,
        10,
      ).copyWith(startTime: () => ClockTime(10, 15), endTime: ClockTime(14, 0)),
    ]);

    expect(moveInAgenda(week, 'm', CursorMove.right), 'w2');
  });

  for (final selected in [null, 'chip', 'gone']) {
    test('with $selected selected, any move gives the first block', () {
      final week = _week(_tasks);

      for (final move in CursorMove.values) {
        expect(moveInAgenda(week, selected, move), 'm1');
      }
    });
  }

  test('with an empty Monday the first block is the one of Wednesday', () {
    final week = _week([_at('w1', _wednesday, 9)]);

    expect(moveInAgenda(week, null, CursorMove.down), 'w1');
  });

  test('a week without blocks has nowhere to go', () {
    for (final move in CursorMove.values) {
      expect(moveInAgenda(_week(const []), null, move), isNull);
    }
  });

  test('the badges of days that are over count as blocks', () {
    final week = _week(_tasks, today: Day(2027, 1, 4));

    expect(moveInAgenda(week, 'm1', CursorMove.down), 'm2');
    expect(moveInAgenda(week, 'm1', CursorMove.right), 'w1');
  });
}
