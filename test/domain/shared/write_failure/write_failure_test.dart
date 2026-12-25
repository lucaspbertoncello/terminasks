import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

void main() {
  test('tells the reason and the cause', () {
    const failure = WriteFailure(isDiskFull: true, cause: 'no room');

    expect('$failure', 'WriteFailure(isDiskFull: true, cause: no room)');
  });
}
