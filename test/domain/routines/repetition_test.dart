import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

/// The weekday of the day in the form: a Thursday.
const int _thursday = 4;

Repetition _choose(Repetition repetition, RepetitionKind kind) {
  return repetition.choosing(kind, weekday: _thursday);
}

void main() {
  final chosen = _choose(Repetition.none, RepetitionKind.chosen);
  final mondayAndWednesday = Repetition.of(Weekdays([1, 3]));

  test('names each kind as the field says it', () {
    expect(
      [for (final kind in RepetitionKind.values) kind.label],
      ['não repete', 'todo dia', 'seg a sex', 'escolher dias'],
    );
  });

  test('does not repeat when it is none', () {
    expect(Repetition.none.kind, RepetitionKind.none);
    expect(Repetition.none.weekdays, isNull);
    expect(Repetition.none.chosen.isEmpty, isTrue);
    expect(Repetition.none.isMissingDays, isFalse);
  });

  for (final (kind, days) in [
    (RepetitionKind.everyDay, Weekdays.everyDay),
    (RepetitionKind.workdays, Weekdays.workdays),
  ]) {
    test('falls on the days of ${kind.label}, none of them chosen', () {
      final repetition = _choose(mondayAndWednesday, kind);

      expect(repetition.kind, kind);
      expect(repetition.weekdays, days);
      expect(repetition.chosen.isEmpty, isTrue);
      expect(repetition.isMissingDays, isFalse);
    });
  }

  test('marks the weekday of the form when the days are to be chosen', () {
    expect(chosen.kind, RepetitionKind.chosen);
    expect(chosen.chosen, Weekdays([_thursday]));
    expect(chosen.weekdays, Weekdays([_thursday]));
  });

  test('misses days when the only one is unmarked', () {
    final empty = chosen.toggled(_thursday);

    expect(empty.kind, RepetitionKind.chosen);
    expect(empty.isMissingDays, isTrue);
    expect(empty.weekdays, isNull);
  });

  test('marks the weekday again when choosing with none marked', () {
    final empty = chosen.toggled(_thursday);

    expect(_choose(empty, RepetitionKind.chosen), chosen);
  });

  test('keeps the marked days when choosing again', () {
    final again = _choose(mondayAndWednesday, RepetitionKind.chosen);

    expect(again.chosen, Weekdays([1, 3]));
  });

  test('forgets the marked days on the way through another kind', () {
    final daily = _choose(mondayAndWednesday, RepetitionKind.everyDay);

    expect(_choose(daily, RepetitionKind.chosen), chosen);
  });

  test('goes back to not repeating', () {
    expect(_choose(chosen, RepetitionKind.none), Repetition.none);
  });

  test('marks and unmarks a day', () {
    final three = mondayAndWednesday.toggled(5);

    expect(three.chosen, Weekdays([1, 3, 5]));
    expect(three.toggled(1).chosen, Weekdays([3, 5]));
  });

  test('reads seven days of a routine as every day', () {
    final repetition = Repetition.of(Weekdays.everyDay);

    expect(repetition.kind, RepetitionKind.everyDay);
    expect(repetition.weekdays, Weekdays.everyDay);
    expect(repetition.chosen.isEmpty, isTrue);
  });

  test('reads Monday to Friday of a routine as the workdays', () {
    final repetition = Repetition.of(Weekdays.workdays);

    expect(repetition.kind, RepetitionKind.workdays);
    expect(repetition.chosen.isEmpty, isTrue);
  });

  test('reads any other days of a routine as chosen ones', () {
    final weekend = Repetition.of(Weekdays([6, 7]));

    expect(weekend.kind, RepetitionKind.chosen);
    expect(weekend.chosen, Weekdays([6, 7]));
  });

  test('keeps seven days marked one by one as chosen ones', () {
    var marked = chosen.toggled(_thursday);
    for (var day = 1; day <= 7; day++) {
      marked = marked.toggled(day);
    }
    final everyDay = Repetition.of(Weekdays.everyDay);

    expect(marked.kind, RepetitionKind.chosen);
    expect(marked.weekdays, everyDay.weekdays);
    expect(marked, isNot(everyDay));
  });

  test('is equal by its kind and its chosen days', () {
    final same = chosen.toggled(_thursday).toggled(1).toggled(3);

    expect(same, mondayAndWednesday);
    expect(same.hashCode, mondayAndWednesday.hashCode);
    expect(chosen, isNot(mondayAndWednesday));
    expect(
      _choose(Repetition.none, RepetitionKind.everyDay),
      isNot(Repetition.none),
    );
  });
}
