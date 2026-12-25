import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/agenda_week_text.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';

import '../../support/oracle/oracle_agenda.dart';
import '../../support/oracle/oracle_file.dart';

/// What the app of today calls what a block shows.
String _kindOf(AgendaOutcome? outcome) => switch (outcome) {
  null => 'block',
  AgendaOutcome.done => 'done',
  AgendaOutcome.skipped => 'skip',
  AgendaOutcome.late => 'late',
};

Matcher _isPart(int lanes, int laneCount) =>
    closeTo(lanes / laneCount * 100, 0.001);

void _expectBlocks(List<AgendaBlock> blocks, Object? expected) {
  final entries = oracleEntries(expected);

  expect(
    [for (final block in blocks) (block.task.id, _kindOf(block.outcome))],
    [for (final entry in entries) (entry['id'], entry['kind'])],
  );
  for (final (index, block) in blocks.indexed) {
    final share = block.share;
    final entry = entries[index];
    expect(entry['left'], _isPart(share.lane, share.laneCount));
    expect(entry['width'], _isPart(share.laneSpan, share.laneCount));
    expect(block.isMoving, isFalse);
  }
}

List<List<String>> _ids(Object? days) => [
  for (final ids in days as List<Object?>) (ids as List<Object?>).cast(),
];

void main() {
  final weeks = oracleAgenda('weeks');

  test('there are 6 weeks of today app to compare with', () {
    expect(weeks, hasLength(6));
  });

  for (final (index, entry) in weeks.indexed) {
    final openDay = oracleDay(entry['openDay']);
    AgendaWeek build() => agendaWeek(
      oracleWeekTasks(entry),
      openDay: openDay,
      today: oracleDay(entry['today']),
    );

    test('week $index: the first hour and the text of $openDay', () {
      expect(build().firstHour, entry['firstHour']);
      expect(agendaWeekText(openDay), entry['weekText']);
    });

    test('week $index: the blocks of each day of $openDay', () {
      final week = build();
      final days = oracleEntries(entry['days']);

      expect(
        [for (final day in week.days) day.day],
        [for (final day in days) oracleDay(day['day'])],
      );
      for (final (number, day) in week.days.indexed) {
        _expectBlocks(day.blocks, days[number]['blocks']);
      }
    });

    // A strip that no day has is not drawn, and the gabarito leaves it empty.
    test('week $index: the two strips of $openDay', () {
      final week = build();

      expect([
        if (week.hasAnyTime)
          for (final day in week.days)
            [for (final chip in day.anyTime) chip.task.id],
      ], _ids(entry['anyTime']));
      expect([
        if (week.hasLate)
          for (final day in week.days) [for (final task in day.late) task.id],
      ], _ids(entry['late']));
    });
  }
}
