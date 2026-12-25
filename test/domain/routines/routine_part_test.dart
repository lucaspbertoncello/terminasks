import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/routines/sample_part.dart';

void main() {
  // From Tuesday, 15/12, to Thursday, 24/12, on Tuesdays and Thursdays.
  final part = samplePart(
    sinceDay: Day(2026, 12, 15),
    untilDay: Day(2026, 12, 24),
    weekdays: Weekdays([2, 4]),
  );

  test('covers both ends of its stretch and nothing outside it', () {
    expect(part.covers(Day(2026, 12, 14)), isFalse);
    expect(part.covers(Day(2026, 12, 15)), isTrue);
    expect(part.covers(Day(2026, 12, 24)), isTrue);
    expect(part.covers(Day(2026, 12, 25)), isFalse);
  });

  test('covers every day after its start when it has no end', () {
    final endless = part.copyWith(untilDay: () => null);

    expect(endless.covers(Day(2030, 1, 1)), isTrue);
    expect(endless.covers(Day(2026, 12, 14)), isFalse);
  });

  test('ends before a day only when its last day is an earlier one', () {
    expect(part.endsBefore(Day(2026, 12, 24)), isFalse);
    expect(part.endsBefore(Day(2026, 12, 25)), isTrue);
    expect(
      part.copyWith(untilDay: () => null).endsBefore(Day(2030, 1, 1)),
      isFalse,
    );
  });

  test('falls on its weekdays, both ends counting', () {
    expect(part.fallsOn(Day(2026, 12, 15)), isTrue);
    expect(part.fallsOn(Day(2026, 12, 24)), isTrue);
  });

  test('does not fall on another weekday inside its stretch', () {
    expect(part.fallsOn(Day(2026, 12, 16)), isFalse);
  });

  test('does not fall on its weekday outside its stretch', () {
    expect(part.fallsOn(Day(2026, 12, 10)), isFalse);
    expect(part.fallsOn(Day(2026, 12, 29)), isFalse);
  });

  test('changes only the end or the content that is given', () {
    final content = samplePart(weekdays: Weekdays([5])).content;

    final shorter = part.copyWith(untilDay: () => Day(2026, 12, 20));
    final changed = part.copyWith(content: content);

    expect(shorter.untilDay, Day(2026, 12, 20));
    expect(shorter.content, part.content);
    expect(changed.untilDay, part.untilDay);
    expect(changed.content, content);
    for (final copy in [shorter, changed]) {
      expect(copy.id, part.id);
      expect(copy.routineId, part.routineId);
      expect(copy.sinceDay, part.sinceDay);
    }
    expect(part.copyWith(), part);
    expect(part.copyWith().hashCode, part.hashCode);
  });

  test('is equal only to a part with every field the same', () {
    RoutinePart like({
      String id = 'p1',
      String routineId = 'r1',
      int since = 15,
      int until = 24,
      int weekday = 2,
    }) {
      return samplePart(
        id: id,
        routineId: routineId,
        sinceDay: Day(2026, 12, since),
        untilDay: Day(2026, 12, until),
        weekdays: Weekdays([weekday]),
      );
    }

    expect(like(), like());
    for (final other in [
      like(id: 'p2'),
      like(routineId: 'r2'),
      like(since: 16),
      like(until: 25),
      like(weekday: 3),
    ]) {
      expect(like(), isNot(other));
    }
  });
}
