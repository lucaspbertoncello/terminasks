import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_choices.dart';
import 'package:terminasks/domain/categories/category_color.dart';

final Category _work = Category(
  id: 'work',
  name: 'Trabalho',
  color: CategoryColor.cyan,
);
final Category _health = Category(
  id: 'health',
  name: 'Saúde',
  color: CategoryColor.green,
);

CategoryChoices _choices(String typed) {
  return categoryChoices(typed, [_work, _health]);
}

void main() {
  for (final typed in ['', '   ']) {
    test('"$typed" shows all of them and nenhuma, and creates nothing', () {
      final (:matches, :hasNone, :newName) = _choices(typed);

      expect(matches, [_work, _health]);
      expect(hasNone, isTrue);
      expect(newName, isNull);
    });
  }

  test('a piece of a name finds it, whatever its accents and case, and may be '
      'a new one', () {
    final (:matches, :hasNone, :newName) = _choices('sa');

    expect(matches, [_health]);
    expect(hasNone, isFalse);
    expect(newName, 'sa');
  });

  test('a whole name finds it and is not a new one', () {
    final (:matches, :hasNone, :newName) = _choices('SAUDE');

    expect(matches, [_health]);
    expect(hasNone, isFalse);
    expect(newName, isNull);
  });

  test('a new name loses the spaces at its ends', () {
    final (:matches, :hasNone, :newName) = _choices('  Viagem  ');

    expect(matches, isEmpty);
    expect(hasNone, isFalse);
    expect(newName, 'Viagem');
  });

  test('with no category there is only nenhuma', () {
    final (:matches, :hasNone, :newName) = categoryChoices('', const []);

    expect(matches, isEmpty);
    expect(hasNone, isTrue);
    expect(newName, isNull);
  });
}
