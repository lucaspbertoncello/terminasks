import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/categories/category_ids.dart';

void main() {
  test('gives the id of each category', () {
    expect(
      categoryIds([
        Category(id: 'home', name: 'Casa', color: CategoryColor.green),
        Category(id: 'work', name: 'Trabalho', color: CategoryColor.blue),
      ]),
      {'home', 'work'},
    );
    expect(categoryIds(const []), isEmpty);
  });
}
