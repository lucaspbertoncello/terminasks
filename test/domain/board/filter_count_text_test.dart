import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_count_text.dart';

void main() {
  test('says how many are shown of the ones the day has', () {
    expect(filterCountText(shown: 2, total: 12), '2 de 12');
    expect(filterCountText(shown: 0, total: 0), '0 de 0');
  });
}
