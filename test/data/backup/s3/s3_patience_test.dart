import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/s3_patience.dart';

void main() {
  test('the app waits this long for S3', () {
    const patience = S3Patience();

    expect(patience.connection, const Duration(seconds: 10));
    expect(patience.list, const Duration(seconds: 20));
    expect(patience.silence, const Duration(seconds: 30));
    expect(patience.sending, const Duration(minutes: 5));
  });
}
