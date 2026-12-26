import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../support/tasks/sample_task.dart';

final Category _garden = Category(
  id: 'c1',
  name: 'Jardim',
  color: CategoryColor.green,
);

TaskFormState _blank({Category? category}) {
  return TaskFormState.blank(day: Day(2026, 12, 24), category: category);
}

void main() {
  for (final (start, end, expected) in [
    (ClockTime(9, 0), ClockTime(17, 0), DayPreset.office),
    (ClockTime(8, 0), ClockTime(23, 59), DayPreset.any),
    (ClockTime(9, 0), ClockTime(17, 30), null),
    (null, ClockTime(17, 0), null),
  ]) {
    test('the preset from $start to $end is ${expected?.name}', () {
      final state = _blank().copyWith(start: () => start, end: end);

      expect(state.preset, expected);
    });
  }

  test('the draft has what the fields say, with the hours corrected', () {
    final draft = _blank(category: _garden)
        .copyWith(
          title: ' Regar ',
          description: ' As da varanda. ',
          day: Day(2026, 12, 26),
          start: () => ClockTime(14, 0),
          end: ClockTime(13, 0),
          priority: TaskPriority.high,
        )
        .draft;

    expect(draft.title, 'Regar');
    expect(draft.description, 'As da varanda.');
    expect(draft.day, Day(2026, 12, 26));
    expect(draft.times, TaskTimes(ClockTime(14, 0), ClockTime(15, 0)));
    expect(draft.priority, TaskPriority.high);
    expect(draft.categoryId, 'c1');
  });

  test('the draft of a form with no category has none', () {
    expect(_blank().draft.categoryId, isNull);
  });

  test('is equal to another one with the same fields', () {
    expect(_blank(category: _garden), _blank(category: _garden));
    expect(
      _blank(category: _garden).hashCode,
      _blank(category: _garden).hashCode,
    );
  });

  for (final (name, other) in [
    ('task', TaskFormState.of(sampleTask(), category: _garden)),
    ('title', _blank(category: _garden).copyWith(title: 'a')),
    ('description', _blank(category: _garden).copyWith(description: 'a')),
    ('day', _blank(category: _garden).copyWith(day: Day(2026, 12, 25))),
    ('start', _blank(category: _garden).copyWith(start: () => null)),
    ('end', _blank(category: _garden).copyWith(end: ClockTime(9, 0))),
    (
      'priority',
      _blank(category: _garden).copyWith(priority: TaskPriority.low),
    ),
    ('category', _blank(category: _garden).copyWith(category: () => null)),
    (
      'repetition',
      _blank(category: _garden)
          .copyWith(repetition: Repetition.of(Weekdays.everyDay)),
    ),
    ('missing title', _blank(category: _garden).copyWith(isTitleMissing: true)),
    ('failure', _blank(category: _garden).copyWith(failure: () => 'cheio')),
  ]) {
    test('differs by its $name, and shows it when written', () {
      expect(other, isNot(_blank(category: _garden)));
      expect('$other', isNot('${_blank(category: _garden)}'));
    });
  }

  test('differs by the repetition it opened with alone', () {
    final daily = Repetition.of(Weekdays.everyDay);
    TaskFormState opened(Repetition repetition) {
      return TaskFormState.of(
        sampleTask(),
        category: null,
        repetition: repetition,
      ).copyWith(repetition: daily);
    }

    expect(opened(daily), isNot(opened(Repetition.none)));
    expect('${opened(daily)}', isNot('${opened(Repetition.none)}'));
  });

  test('is of a whole routine only when it is told so, and differs by '
      'that', () {
    TaskFormState opened({required bool isWholeRoutine}) {
      return TaskFormState.of(
        sampleTask(),
        category: null,
        isWholeRoutine: isWholeRoutine,
      );
    }

    final whole = opened(isWholeRoutine: true);
    final single = opened(isWholeRoutine: false);
    expect(whole.isWholeRoutine, isTrue);
    expect(whole.copyWith(title: 'Podar').isWholeRoutine, isTrue);
    expect(single.isWholeRoutine, isFalse);
    expect(_blank().isWholeRoutine, isFalse);
    expect(whole, isNot(single));
    expect('$whole', isNot('$single'));
  });

  test('differs by the task alone', () {
    final task = sampleTask();
    final state = TaskFormState.of(task, category: null);

    expect(
      state,
      isNot(TaskFormState.of(task.copyWith(position: 9), category: null)),
    );
  });
}
