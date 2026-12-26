import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';

void main() {
  test('a choice is said for longer than something small, 1,6 s', () {
    expect(choiceNotice, const Duration(milliseconds: 1600));
    expect(briefNotice, const Duration(milliseconds: 1400));
  });
}
