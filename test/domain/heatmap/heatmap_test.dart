import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _tomorrow = Day(2026, 12, 25);

final List<Category> _categories = [
  Category(id: 'home', name: 'Casa', color: CategoryColor.blue),
  Category(id: 'work', name: 'Trabalho', color: CategoryColor.cyan),
];

Task _done(String id, Day day, {String? category}) {
  return sampleTask(id: id)
      .copyWith(status: TaskStatus.done, day: day, categoryId: () => category);
}

Heatmap _map(
  List<Task> tasks, {
  HeatChoice choice = const HeatChoice(),
  Day? openDay,
}) {
  return Heatmap.of(
    tasks,
    categories: _categories,
    choice: choice,
    openDay: openDay ?? _today,
    today: _today,
  );
}

HeatChoice _choiceOf(List<String> categories, {HeatUnit? unit}) {
  return HeatChoice(
    unit: unit ?? HeatUnit.month,
    filter: categories.fold(
      BoardFilter.empty,
      (filter, code) => filter.toggled(FilterFacet.category, code),
    ),
  );
}

String _feitas(Heatmap map) => map.stats.first.value;

void main() {
  test('the map is of the year of the open day', () {
    final map = _map(const [], openDay: Day(2025, 3, 5));

    expect(map.year.year, 2025);
    expect(map.openDay, Day(2025, 3, 5));
    expect(map.today, _today);
  });

  test('the other years are left out', () {
    final newYear = Day(2026, 1, 1);
    final map = _map(
      [_done('t1', Day(2025, 12, 31)), _done('t2', Day(2026, 1, 2))],
      openDay: newYear,
      choice: const HeatChoice(unit: HeatUnit.week),
    );

    expect(_feitas(map), '1');
    expect(map.counts, {'none': 1});
    expect(map.levelOf(Day(2025, 12, 31)), 0);
    expect(map.textOf(Day(2025, 12, 31)), 'qua 31 dez · nada feito');
  });

  test('what comes after today is left out, and today is not', () {
    final map = _map(
      [_done('t1', _today), _done('t2', _tomorrow)],
      openDay: _tomorrow,
      choice: const HeatChoice(unit: HeatUnit.day),
    );

    expect(map.levelOf(_tomorrow), 0);
    expect(map.textOf(_tomorrow), 'sex 25 dez · nada feito');
    expect(map.textOf(_today), 'qui 24 dez · 1 feita de 1 · 1h');
    expect(map.counts, {'none': 1});
    expect(_feitas(map), '0');
    expect(map.dayTasks, isEmpty);
  });

  test('a day is in the future only after today', () {
    final map = _map(const []);

    expect(map.isFuture(_today), isFalse);
    expect(map.isFuture(_tomorrow), isTrue);
    expect(map.isFuture(Day(2026, 1, 1)), isFalse);
  });

  test('the stretch goes from its first day to its last one', () {
    final map = _map(const [], choice: const HeatChoice(unit: HeatUnit.week));

    expect(
      [
        for (var day = 20; day <= 28; day++)
          map.isInStretch(Day(2026, 12, day)),
      ],
      [false, true, true, true, true, true, true, true, false],
    );
  });

  test('only the chosen categories count, and the options keep their '
      'counts', () {
    final map = _map([
      _done('t1', _today, category: 'home'),
      _done('t2', _today, category: 'work'),
      _done('t3', _today.addDays(-1), category: 'work'),
    ], choice: _choiceOf(['home']));

    expect(_feitas(map), '1');
    expect(map.levelOf(_today.addDays(-1)), 0);
    expect(map.textOf(_today), 'qui 24 dez · 1 feita de 1 · 1h');
    expect(map.stats.last.value, '1 dia');
    expect(map.counts, {'home': 1, 'work': 2});
  });

  test('a chosen category that is gone is forgotten', () {
    final map = _map([
      _done('t1', _today, category: 'work'),
    ], choice: _choiceOf(['gone', 'none']));

    expect(map.choice, _choiceOf(['none']));
    expect(_feitas(map), '0');
  });

  test('the other facets of the filter are not used', () {
    final filter = BoardFilter.empty.toggled(FilterFacet.status, 'doing');
    final map = _map([_done('t1', _today)], choice: HeatChoice(filter: filter));

    expect(_feitas(map), '1');
  });

  test('the tasks of a day are in the order of what is to do, whatever '
      'their column', () {
    final late = sampleTask(id: 't2').copyWith(status: TaskStatus.late);
    final map = _map([
      _done('t3', _today),
      late.copyWith(title: 'Sem hora', hasNoTime: true),
      sampleTask(id: 't1'),
    ], choice: const HeatChoice(unit: HeatUnit.day));

    expect([for (final task in map.dayTasks!) task.id], ['t1', 't3', 't2']);
    expect(map.weekdayRows, isNull);
  });

  test('a stretch longer than a day lists the weekdays, not the tasks', () {
    final map = _map([_done('t1', _today)]);

    expect(map.dayTasks, isNull);
    expect(map.weekdayRows, hasLength(7));
  });

  test('what the map shows cannot be changed', () {
    final map = _map([
      _done('t1', _today),
    ], choice: const HeatChoice(unit: HeatUnit.day));

    expect(map.stats.removeLast, throwsUnsupportedError);
    expect(map.categoryRows.removeLast, throwsUnsupportedError);
    expect(map.dayTasks!.removeLast, throwsUnsupportedError);
    expect(() => map.counts['none'] = 9, throwsUnsupportedError);
  });
}
