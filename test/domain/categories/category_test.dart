import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

Category _category({
  String id = 'c1',
  String name = 'Jardim',
  CategoryColor color = CategoryColor.green,
}) {
  return Category(id: id, name: name, color: color);
}

void main() {
  test('drops the spaces at the ends of the name', () {
    expect(_category(name: ' Jardim ').name, 'Jardim');
  });

  test('is equal to another one with the same id, name and color', () {
    expect(_category(), _category());
    expect(_category().hashCode, _category().hashCode);
  });

  test('differs by the id, by the name and by the color', () {
    expect(_category(), isNot(_category(id: 'c2')));
    expect(_category(), isNot(_category(name: 'Horta')));
    expect(_category(), isNot(_category(color: CategoryColor.red)));
  });

  test('shows its fields when written', () {
    expect('${_category()}', 'Category(c1, Jardim, green)');
  });
}
