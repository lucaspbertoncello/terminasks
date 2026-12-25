import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/tasks/quick_add/quick_add.dart';

import '../../../support/oracle/oracle_commands.dart';

final Day _day = Day(2026, 12, 26);

void main() {
  final lines = oracleQuickLines();

  test('there are 89 lines of today app to compare with', () {
    expect(lines, hasLength(89));
  });

  for (final (index, line) in lines.indexed) {
    test('line $index, "${line.text}", is read as today', () {
      expect(_answerOf(_read(line.text, line.categories)), line.answer);
    });
  }

  test('the task is of the day given, with no description', () {
    final draft = (_read('a') as QuickTask).draft;

    expect(draft.day, _day);
    expect(draft.description, isEmpty);
  });

  test('a mark takes the first category of the list that starts so', () {
    final read = _read('a +ca', [
      _category('one', 'Casa'),
      _category('two', 'Carro'),
    ]);

    expect((read as QuickTask).draft.categoryId, 'one');
  });

  test('a mark from the middle of a name finds no category', () {
    expect(_answerOf(_read('a +ient')), 'categoria não encontrada: +ient');
  });

  test('a mark finds a name whatever its accents and capitals', () {
    final read = _read('a +SAÚ', [
      _category('cli', 'Clientes'),
      _category('sau', 'Saúde'),
    ]);

    expect((read as QuickTask).draft.categoryId, 'sau');
  });

  test('a priority is only one of its names, whatever the word', () {
    expect(
      _answerOf(_read('a !constructor')),
      'prioridade inválida: !constructor',
    );
  });

  for (final (what, title) in [
    ('90 letters', 'a' * 90),
    ('45 emojis', '🔥' * 45),
  ]) {
    test('a title of $what is taken', () {
      final read = _read('$title +cli !alta');

      expect((read as QuickTask).draft.title, title);
    });
  }

  for (final (what, title) in [
    ('91 letters', 'a' * 91),
    ('46 emojis', '🔥' * 46),
  ]) {
    test('a title of $what is too long', () {
      expect(_answerOf(_read(title)), 'use até 90 letras no título');
    });
  }

  test('the spaces between the words count in the length of the title', () {
    final title = '${'a' * 45} ${'b' * 45}';

    expect(_answerOf(_read(title)), 'use até 90 letras no título');
  });

  test('a wrong mark is told before a title that is too long', () {
    final read = _read('${'a' * 91} +xyz', [_category('cli', 'Clientes')]);

    expect(_answerOf(read), 'categoria não encontrada: +xyz');
  });
}

QuickAdd _read(String text, [List<Category>? categories]) {
  return readQuickAdd(
    text,
    day: _day,
    categories: categories ?? [_category('cli', 'Clientes')],
  );
}

Category _category(String id, String name) {
  return Category(id: id, name: name, color: CategoryColor.blue);
}

// The same shape as the answer of the oracle.
Object _answerOf(QuickAdd read) {
  return switch (read) {
    QuickTask(:final draft) => (
      title: draft.title,
      start: draft.times.start,
      end: draft.times.end,
      priority: draft.priority,
      categoryId: draft.categoryId,
    ),
    QuickProblem(:final text) => text,
  };
}
