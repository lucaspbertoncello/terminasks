import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/typed_view.dart';

import '../../support/oracle/oracle_commands.dart';

void main() {
  final views = oracleTypedViews();

  test('there are 27 views of today app to compare with', () {
    expect(views, hasLength(27));
  });

  for (final (index, view) in views.indexed) {
    test('view $index, "${view.text}", is read as today', () {
      expect(viewNamed(view.text), view.result);
    });
  }
}
