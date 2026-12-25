import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category_color.dart';

void main() {
  test('has the eight codes that are saved, in the order they are taken', () {
    expect(CategoryColor.values.map((color) => color.code), [
      'blue',
      'cyan',
      'green',
      'yellow',
      'orange',
      'red',
      'violet',
      'pink',
    ]);
  });
}
