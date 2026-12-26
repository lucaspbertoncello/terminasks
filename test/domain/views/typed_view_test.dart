import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/typed_view.dart';

import '../../support/oracle/oracle_commands.dart';

void main() {
  final views = oracleTypedViews();

  test('there are 19 views of today app to compare with', () {
    expect(views, hasLength(19));
  });

  for (final (index, view) in views.indexed) {
    test('view $index, "${view.text}", is read as today', () {
      expect(viewNamed(view.text), view.result);
    });
  }

  for (final typed in ['heatmap', 'h', 'mapa', 'ano']) {
    test('"$typed" is no view while there is no heatmap', () {
      expect(viewNamed(typed), isNull);
    });
  }
}
