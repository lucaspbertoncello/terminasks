import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/length_text.dart';

void main() {
  for (final (minutes, text) in [
    (0, '0min'),
    (15, '15min'),
    (59, '59min'),
    (60, '1h'),
    (65, '1h05'),
    (75, '1h15'),
    (959, '15h59'),
  ]) {
    test('$minutes minutes are $text', () {
      expect(lengthText(minutes), text);
    });
  }
}
